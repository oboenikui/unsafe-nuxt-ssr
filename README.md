# unsafe-nuxt-ssr

Minimal Nuxt 3 SSR app that reproduces and verifies:

1. **Nuxt context loss after `await`** (`nuxt instance unavailable` → HTTP 500)
2. **Cross-request state pollution** (module-scope `ref` / Pinia singleton → swapped user data)

## Install

```bash
npm install
```

## Build & run production Node SSR

```bash
npm run build
node .output/server/index.mjs
```

Server listens on `http://127.0.0.1:3000` by default (`PORT` / `HOST` env vars apply).

## Routes

| Case | NG | OK |
|------|----|----|
| A context loss | `/context-loss/ng` | `/context-loss/ok` |
| B module `ref` | `/state-pollution/ng?user=Alice` | `/state-pollution/ok?user=Alice` |
| C Pinia singleton | `/pinia-pollution/ng?user=Bob` | `/pinia-pollution/ok?user=Bob` |

## Verify under concurrent load

With the production server already running:

```bash
bash scripts/verify.sh
```

Or let the script build/start the server itself:

```bash
bash scripts/verify.sh
```

Optional env:

- `BASE_URL` (default `http://127.0.0.1:3000`)
- `PORT` (default `3000`) when the script starts the server
- `ROUNDS` (default `20`) concurrent human+bot pairs per scenario

### How to read the output

Each line looks like:

```text
[01] state-ng-human         status=200 expected=Alice    rendered=BotUser  result=MISMATCH
```

| Field | Meaning |
|-------|---------|
| `status` | HTTP status from the production SSR response |
| `expected` | Query `user` for that request (empty for context-loss) |
| `rendered` | Value parsed from `data-testid="user"` in SSR HTML |
| `result` | `match` / `MISMATCH` / `ok-status` / `bad-status` |

**Expected pattern**

- **Case A NG**: many `status=500` (`nuxt instance unavailable` after await)
- **Case A OK**: `status=200`
- **Case B/C NG**: `MISMATCH` under concurrency (human sees bot name or vice versa)
- **Case B/C OK**: `match` only

Summary lines at the end of each case aggregate counts.

## What is intentionally wrong

- `composables/useBadContext.ts` — calls `useNuxtApp()` / `useRuntimeConfig()` **after** `await`
- `composables/useGoodContext.ts` — captures those composables **before** `await` (safe)
- `composables/usePollutedState.ts` — module-scope `ref` shared across requests
- `stores/badStore.ts` — caches `useBadUserStore()` in a module-level `store` (singleton across requests)

`nuxt.config.ts` sets `experimental.asyncContext: false` so Case A reproduces on Node production SSR.

Do not “fix” these NG paths; they exist to demonstrate the failure modes.
