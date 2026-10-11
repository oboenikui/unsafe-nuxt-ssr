#!/usr/bin/env bash
# Nuxt のコンテキスト喪失および状態汚染バグに対する並行 SSR 検証スクリプト。
# `nuxt build` + `node .output/server/index.mjs` によるプロダクション Node サーバーが
# BASE_URL (デフォルト http://127.0.0.1:3000) でリッスンしていることを前提とし、起動していない場合は起動します。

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

extract_user() {
  # SSR HTML 内の data-testid="user" span の内容を優先して取得
  local body="$1"
  if echo "$body" | grep -qoE 'data-testid="user"[^>]*>[^<]+'; then
    echo "$body" | grep -oE 'data-testid="user"[^>]*>[^<]+' | head -1 | sed -E 's/.*>//'
    return 0
  fi
  echo ""
}

request_one() {
  local label="$1"
  local path="$2"
  local expected="$3"
  local out="$4"
  local code body rendered match

  body="$(curl -sS -m 10 -w '\n%{http_code}' "$BASE_URL$path" 2>"$out.err" || true)"
  code="$(echo "$body" | tail -n1)"
  body="$(echo "$body" | sed '$d')"
  rendered="$(extract_user "$body")"

  if [[ -z "$expected" ]]; then
    # コンテキスト喪失ルート: HTTP ステータスのみが対象
    if [[ "$code" == "200" ]]; then
      match="ok-status"
    else
      match="bad-status"
    fi
  else
    if [[ "$code" == "200" && "$rendered" == "$expected" ]]; then
      match="match"
    elif [[ "$code" == "200" ]]; then
      match="MISMATCH"
    else
      match="bad-status"
    fi
  fi

  # expected / rendered が空の場合でも確実にパースできるよう '|' を区切り文字として使用
  printf '%s|%s|%s|%s|%s\n' "$label" "$code" "$expected" "$rendered" "$match" >"$out"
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

ensure_server

# ---- ケース A: コンテキスト喪失 ----
echo "--- Case A: context-loss (expect NG 500 / OK 200) ---"
a_ng_500=0
a_ok_200=0
a_ng_other=0
a_ok_other=0
for i in $(seq 1 "$ROUNDS"); do
  while IFS='|' read -r label code expected rendered match; do
    printf '  [%02d] %-18s status=%-3s result=%s\n' "$i" "$label" "$code" "$match"
    if [[ "$label" == "context-ng-human" || "$label" == "context-ng-bot" ]]; then
      if [[ "$code" == "500" ]]; then
        a_ng_500=$((a_ng_500 + 1))
      else
        a_ng_other=$((a_ng_other + 1))
      fi
    else
      if [[ "$code" == "200" ]]; then
        a_ok_200=$((a_ok_200 + 1))
      else
        a_ok_other=$((a_ok_other + 1))
      fi
    fi
  done < <(fire_pair \
    "context-ng-human" "/context-loss/ng" "" \
    "context-ng-bot" "/context-loss/ng" "")
done

for i in $(seq 1 "$ROUNDS"); do
  while IFS='|' read -r label code expected rendered match; do
    printf '  [%02d] %-18s status=%-3s result=%s\n' "$i" "$label" "$code" "$match"
    if [[ "$code" == "200" ]]; then
      a_ok_200=$((a_ok_200 + 1))
    else
      a_ok_other=$((a_ok_other + 1))
    fi
  done < <(fire_pair \
    "context-ok-human" "/context-loss/ok" "" \
    "context-ok-bot" "/context-loss/ok" "")
done
echo "  SUMMARY context-loss NG: 500=$a_ng_500 other=$a_ng_other | OK: 200=$a_ok_200 other=$a_ok_other"
echo

# ---- ケース B: 状態汚染 ----
echo "--- Case B: state-pollution (expect NG mismatches / OK clean) ---"
b_ng_mismatch=0
b_ng_match=0
b_ok_mismatch=0
b_ok_match=0
for i in $(seq 1 "$ROUNDS"); do
  while IFS='|' read -r label code expected rendered match; do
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
  while IFS='|' read -r label code expected rendered match; do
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

# ---- ケース C: Pinia 汚染 ----
echo "--- Case C: pinia-pollution (expect NG mismatches / OK clean) ---"
c_ng_mismatch=0
c_ng_match=0
c_ok_mismatch=0
c_ok_match=0
for i in $(seq 1 "$ROUNDS"); do
  while IFS='|' read -r label code expected rendered match; do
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
  while IFS='|' read -r label code expected rendered match; do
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

echo "=== Done ==="
echo "結果の読み方:"
echo "  - context-loss NG では多数の HTTP 500 (nuxt instance unavailable) が発生するはずです。"
echo "  - context-loss OK は HTTP 200 を維持するはずです。"
echo "  - state-pollution / pinia-pollution NG では MISMATCH (ユーザー名の取り違え) が発生するはずです。"
echo "  - 対応する OK ルートはすべて match を維持するはずです。"
