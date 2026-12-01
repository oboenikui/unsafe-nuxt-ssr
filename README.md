# unsafe-nuxt-ssr

Nuxt の SSR において、`await` の後に引数なしで `use*Store()` を呼び出した結果、Vue インジェクションコンテキストの喪失と Pinia のグローバルフォールバック（`activePinia`）が噛み合ってリクエスト間の状態汚染（Cross-request state pollution）が発生する現象を再現・検証する最小限の Nuxt SSR アプリケーションです。

## インストール

```bash
npm install
```

## プロダクション Node SSR のビルド & 実行

```bash
npm run build
node .output/server/index.mjs
```

サーバーはデフォルトで `http://127.0.0.1:3000` で起動します（`PORT` / `HOST` 環境変数が適用されます）。

## ルート一覧

| パターン | パス | 説明 |
|------|------|------|
| 問題のある実装 (composable) | `/pinia-context/wrong?user=Taro` | composable 内の `await` 後に `useContextUserStore()` を呼ぶ（`nuxt=absent`） |
| 問題のある実装 (middleware) | `/pinia-context/middleware-wrong?user=Taro` | `defineNuxtRouteMiddleware` 直下の `await` 後に `useContextUserStore()` を呼ぶ（`nuxt=present` だが汚染） |
| 回避策A (setup) | `/pinia-context/setup?user=Taro` | `await` 前の同期部分で `useContextUserStore()` を取得する |
| 回避策B (runWithContext) | `/pinia-context/run-with-context?user=Taro` | `await` 前に `useNuxtApp()` を退避し `runWithContext` 内で取得する |
| 回避策C (explicit pinia) | `/pinia-context/explicit-pinia?user=Taro` | `await` 前に `usePinia()` を退避し `useContextUserStore(pinia)` に明示渡しする |

## 並行負荷環境での検証

```bash
npm run verify
```

任意の環境変数:

- `BASE_URL` (デフォルト `http://127.0.0.1:3000`)
- `PORT` (スクリプトがサーバーを起動する場合のデフォルト `3000`)
- `ROUNDS` (各シナリオにおける並行 Taro + Hanako ペアの回数、デフォルト `20`)

## ESLint による静的検知の確認

```bash
npm run lint
```

`eslint.config.mjs` の `no-restricted-syntax` ルールにより、問題のある `composables/useWrongPiniaAfterAwait.ts` と `middleware/wrongPinia.ts` の 2 件がエラーとして検出され、回避策 A〜C のファイルは通過します。
