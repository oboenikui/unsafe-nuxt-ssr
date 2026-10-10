# unsafe-nuxt-ssr

Minimal Nuxt 3 SSR app that reproduces and verifies cross-request state pollution:

1. **Pinia global fallback after Nuxt context is lost** (`use*Store()` binds to module-level `activePinia`)
2. **Module-scope `ref` pollution**
3. **Explicit Pinia store singleton** (module-level cache of `use*Store()`)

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
| A Pinia after lost context | `/pinia-context/ng?user=Ada` | `/pinia-context/ok?user=Ada` |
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
[01] pinia-ctx-ng-human     status=200 expected=Ada      rendered=BotUser  nuxt=absent pinia=2 result=MISMATCH
```

| Field | Meaning |
|-------|---------|
| `status` | HTTP status from the production SSR response |
| `expected` | Query `user` for that request |
| `rendered` | Value parsed from `data-testid="user"` in SSR HTML |
| `nuxt` | `present` / `absent` from `data-testid="nuxt"` when the page reports it (Case A) |
| `pinia` | Debug id of the Pinia instance `use*Store()` bound (Case A) |
| `result` | `match` / `MISMATCH` / `bad-status` |

**Expected pattern**

- **Case A NG**: `nuxt=absent`, and `MISMATCH` under concurrency (both requests share one `pinia` id)
- **Case A OK**: `nuxt=present`, `match` only (distinct `pinia` ids)
- **Case B/C NG**: `MISMATCH` under concurrency (human sees bot name or vice versa)
- **Case B/C OK**: `match` only

Summary lines at the end of each case aggregate counts.

## What is intentionally wrong

- `composables/useGlobalPinia.ts` — after `await`, calls `useContextUserStore()`. Nuxt context is already gone (`tryUseNuxtApp()` is null; `useNuxtApp()` would throw). Pinia does not throw: `hasInjectionContext()` is false, so `useStore()` skips `inject()` and uses the module-level `activePinia`. The Nuxt plugin's `setActivePinia(pinia)` makes that slot the latest request's instance, so overlapping SSR requests share one store.
- `composables/useRequestPinia.ts` — captures `useNuxtApp()` before `await`, then calls `useContextUserStore()` inside `nuxtApp.runWithContext()` so `inject(piniaSymbol)` returns this request's Pinia.
- `composables/usePollutedState.ts` — module-scope `ref` shared across requests
- `stores/badStore.ts` — caches `useBadUserStore()` in a module-level `store` (singleton across requests)

`nuxt.config.ts` sets `experimental.asyncContext: false` so a native `await` drops the Nuxt context on Node production SSR.

Do not “fix” these NG paths; they exist to demonstrate the failure modes.
