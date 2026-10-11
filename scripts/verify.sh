#!/usr/bin/env bash
# Concurrent SSR verification for Pinia global-fallback and state-pollution bugs.
# Assumes a production Node server from `nuxt build` + `node .output/server/index.mjs`
# is listening on BASE_URL (default http://127.0.0.1:3000), or starts one.

set -u

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
BASE_URL="${BASE_URL:-http://127.0.0.1:3000}"
PORT="${PORT:-3000}"
ROUNDS="${ROUNDS:-20}"
STARTED_SERVER=0
SERVER_PID=""
TMPDIR_VERIFY="$(mktemp -d)"

cleanup() {
  if [[ "$STARTED_SERVER" -eq 1 && -n "$SERVER_PID" ]]; then
    kill "$SERVER_PID" 2>/dev/null || true
    wait "$SERVER_PID" 2>/dev/null || true
  fi
  rm -rf "$TMPDIR_VERIFY"
}
trap cleanup EXIT

extract_testid() {
  # Text content of the first data-testid="$2" element in SSR HTML
  local body="$1"
  local testid="$2"
  if echo "$body" | grep -qoE "data-testid=\"${testid}\"[^>]*>[^<]+"; then
    echo "$body" | grep -oE "data-testid=\"${testid}\"[^>]*>[^<]+" | head -1 | sed -E 's/.*>//'
    return 0
  fi
  echo ""
}

request_one() {
  local label="$1"
  local path="$2"
  local expected="$3"
  local out="$4"
  local code body rendered nuxt pinia match

  body="$(curl -sS -m 10 -w '\n%{http_code}' "$BASE_URL$path" 2>"$out.err" || true)"
  code="$(echo "$body" | tail -n1)"
  body="$(echo "$body" | sed '$d')"
  rendered="$(extract_testid "$body" user)"
  nuxt="$(extract_testid "$body" nuxt)"
  pinia="$(extract_testid "$body" pinia)"

  if [[ "$code" == "200" && "$rendered" == "$expected" ]]; then
    match="match"
  elif [[ "$code" == "200" ]]; then
    match="MISMATCH"
  else
    match="bad-status"
  fi

  # Use '|' so empty expected/rendered fields still parse reliably.
  # nuxt/pinia are empty on routes that do not render those test ids.
  printf '%s|%s|%s|%s|%s|%s|%s\n' "$label" "$code" "$expected" "$rendered" "$match" "$nuxt" "$pinia" >"$out"
}

fire_pair() {
  local label_a="$1" path_a="$2" user_a="$3"
  local label_b="$4" path_b="$5" user_b="$6"
  local out_a="$TMPDIR_VERIFY/${label_a}.out"
  local out_b="$TMPDIR_VERIFY/${label_b}.out"

  request_one "$label_a" "$path_a" "$user_a" "$out_a" &
  local pid_a=$!
  request_one "$label_b" "$path_b" "$user_b" "$out_b" &
  local pid_b=$!
  wait "$pid_a" "$pid_b" || true
  cat "$out_a" "$out_b"
}

wait_for_server() {
  local i
  for i in $(seq 1 60); do
    if curl -sS -m 2 -o /dev/null -w '%{http_code}' "$BASE_URL/" 2>/dev/null | grep -qE '200|500'; then
      return 0
    fi
    sleep 0.5
  done
  return 1
}

ensure_server() {
  if curl -sS -m 2 -o /dev/null "$BASE_URL/" 2>/dev/null; then
    echo "Using existing server at $BASE_URL"
    return 0
  fi

  if [[ ! -f "$ROOT/.output/server/index.mjs" ]]; then
    echo "Building production output (nuxt build)..."
    (cd "$ROOT" && npm run build) || {
      echo "ERROR: nuxt build failed"
      exit 1
    }
  fi

  echo "Starting production Node SSR server on port $PORT..."
  (cd "$ROOT" && PORT="$PORT" HOST=127.0.0.1 node .output/server/index.mjs) >"$TMPDIR_VERIFY/server.log" 2>&1 &
  SERVER_PID=$!
  STARTED_SERVER=1

  if ! wait_for_server; then
    echo "ERROR: server did not become ready"
    echo "--- server log ---"
    cat "$TMPDIR_VERIFY/server.log" || true
    exit 1
  fi
  echo "Server ready (pid=$SERVER_PID)"
}

echo "=== Unsafe Nuxt SSR verify ==="
echo "BASE_URL=$BASE_URL  ROUNDS=$ROUNDS"
echo "Columns: label  http_status  expected_user  rendered_user  result"
echo

# Case C: one pattern (wrong, or one of the two considered implementations).
verify_pinia_context() {
  local title="$1"
  local path="$2"
  local label="$3"
  local mismatch=0 match_count=0 absent=0 present=0 shared=0
  local i pair_file human_pinia bot_pinia
  local row_label code expected rendered result nuxt pinia

  for i in $(seq 1 "$ROUNDS"); do
    pair_file="$TMPDIR_VERIFY/${label}-$i.txt"
    fire_pair \
      "${label}-human" "${path}?user=Ada" "Ada" \
      "${label}-bot" "${path}?user=BotUser" "BotUser" >"$pair_file"
    human_pinia=""
    bot_pinia=""
    while IFS='|' read -r row_label code expected rendered result nuxt pinia; do
      printf '  [%02d] %-32s status=%-3s expected=%-8s rendered=%-8s nuxt=%-7s pinia=%-4s result=%s\n' \
        "$i" "$row_label" "$code" "$expected" "$rendered" "${nuxt:-"-"}" "${pinia:-"-"}" "$result"
      if [[ "$result" == "MISMATCH" ]]; then
        mismatch=$((mismatch + 1))
      elif [[ "$result" == "match" ]]; then
        match_count=$((match_count + 1))
      fi
      if [[ "$nuxt" == "absent" ]]; then
        absent=$((absent + 1))
      elif [[ "$nuxt" == "present" ]]; then
        present=$((present + 1))
      fi
      if [[ "$row_label" == "${label}-human" ]]; then
        human_pinia="$pinia"
      elif [[ "$row_label" == "${label}-bot" ]]; then
        bot_pinia="$pinia"
      fi
    done <"$pair_file"
    if [[ -n "$human_pinia" && "$human_pinia" == "$bot_pinia" ]]; then
      shared=$((shared + 1))
    fi
  done
  echo "  SUMMARY $title: match=$match_count MISMATCH=$mismatch nuxt_absent=$absent nuxt_present=$present shared_pinia_pairs=$shared"
}

ensure_server

# ---- Case A: state pollution ----
echo "--- Case A: state-pollution (expect NG mismatches / OK clean) ---"
b_ng_mismatch=0
b_ng_match=0
b_ok_mismatch=0
b_ok_match=0
for i in $(seq 1 "$ROUNDS"); do
  while IFS='|' read -r label code expected rendered match nuxt pinia; do
    printf '  [%02d] %-22s status=%-3s expected=%-8s rendered=%-8s result=%s\n' \
      "$i" "$label" "$code" "$expected" "$rendered" "$match"
    if [[ "$match" == "MISMATCH" ]]; then
      b_ng_mismatch=$((b_ng_mismatch + 1))
    elif [[ "$match" == "match" ]]; then
      b_ng_match=$((b_ng_match + 1))
    fi
  done < <(fire_pair \
    "state-ng-human" "/state-pollution/ng?user=Alice" "Alice" \
    "state-ng-bot" "/state-pollution/ng?user=BotUser" "BotUser")
done

for i in $(seq 1 "$ROUNDS"); do
  while IFS='|' read -r label code expected rendered match nuxt pinia; do
    printf '  [%02d] %-22s status=%-3s expected=%-8s rendered=%-8s result=%s\n' \
      "$i" "$label" "$code" "$expected" "$rendered" "$match"
    if [[ "$match" == "MISMATCH" ]]; then
      b_ok_mismatch=$((b_ok_mismatch + 1))
    elif [[ "$match" == "match" ]]; then
      b_ok_match=$((b_ok_match + 1))
    fi
  done < <(fire_pair \
    "state-ok-human" "/state-pollution/ok?user=Alice" "Alice" \
    "state-ok-bot" "/state-pollution/ok?user=BotUser" "BotUser")
done
echo "  SUMMARY state-pollution NG: match=$b_ng_match MISMATCH=$b_ng_mismatch | OK: match=$b_ok_match MISMATCH=$b_ok_mismatch"
echo

# ---- Case B: pinia pollution ----
echo "--- Case B: pinia-pollution (expect NG mismatches / OK clean) ---"
c_ng_mismatch=0
c_ng_match=0
c_ok_mismatch=0
c_ok_match=0
for i in $(seq 1 "$ROUNDS"); do
  while IFS='|' read -r label code expected rendered match nuxt pinia; do
    printf '  [%02d] %-22s status=%-3s expected=%-8s rendered=%-8s result=%s\n' \
      "$i" "$label" "$code" "$expected" "$rendered" "$match"
    if [[ "$match" == "MISMATCH" ]]; then
      c_ng_mismatch=$((c_ng_mismatch + 1))
    elif [[ "$match" == "match" ]]; then
      c_ng_match=$((c_ng_match + 1))
    fi
  done < <(fire_pair \
    "pinia-ng-human" "/pinia-pollution/ng?user=Bob" "Bob" \
    "pinia-ng-bot" "/pinia-pollution/ng?user=BotUser" "BotUser")
done

for i in $(seq 1 "$ROUNDS"); do
  while IFS='|' read -r label code expected rendered match nuxt pinia; do
    printf '  [%02d] %-22s status=%-3s expected=%-8s rendered=%-8s result=%s\n' \
      "$i" "$label" "$code" "$expected" "$rendered" "$match"
    if [[ "$match" == "MISMATCH" ]]; then
      c_ok_mismatch=$((c_ok_mismatch + 1))
    elif [[ "$match" == "match" ]]; then
      c_ok_match=$((c_ok_match + 1))
    fi
  done < <(fire_pair \
    "pinia-ok-human" "/pinia-pollution/ok?user=Bob" "Bob" \
    "pinia-ok-bot" "/pinia-pollution/ok?user=BotUser" "BotUser")
done
echo "  SUMMARY pinia-pollution NG: match=$c_ng_match MISMATCH=$c_ng_mismatch | OK: match=$c_ok_match MISMATCH=$c_ok_mismatch"
echo

# ---- Case C: use*Store after Nuxt context is gone ----
echo "--- Case C: pinia-context wrong (expect nuxt=absent, shared pinia, MISMATCH) ---"
verify_pinia_context "pinia-context wrong" "/pinia-context/wrong" "pinia-ctx-wrong"
echo
echo "--- Case C: pinia-context setup (expect nuxt=present, distinct pinia, match) ---"
verify_pinia_context "pinia-context setup" "/pinia-context/setup" "pinia-ctx-setup"
echo
echo "--- Case C: pinia-context runWithContext (expect nuxt=present, distinct pinia, match) ---"
verify_pinia_context "pinia-context run-with-context" "/pinia-context/run-with-context" "pinia-ctx-runctx"
echo

echo "=== Done ==="
echo "Reading guide:"
echo "  - state-pollution / pinia-pollution NG should show MISMATCH (swapped user names)."
echo "  - corresponding OK routes should stay match."
echo "  - pinia-context wrong should show nuxt=absent and MISMATCH (shared global activePinia)."
echo "  - pinia-context setup and run-with-context should show nuxt=present and match."
