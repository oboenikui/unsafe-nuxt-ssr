# unsafe-nuxt-ssr

以下を再現および検証するための最小限の Nuxt 3 SSR アプリケーションです:

1. **`await` 後の Nuxt コンテキスト喪失** (`nuxt instance unavailable` → HTTP 500)
2. **リクエスト間での状態汚染（Cross-request state pollution）** (モジュールスコープの `ref` / Pinia のシングルトン → ユーザーデータの取り違え)

## インストール

```bash
npm install
```

## プロダクション Node SSR のビルド & 実行

```bash
npm run build
node .output/server/index.mjs
```

サーバーはデフォルトで `http://127.0.0.1:3000` でリッスンします（`PORT` / `HOST` 環境変数が適用されます）。

## ルート一覧

| ケース | NG | OK |
|------|----|----|
| A コンテキスト喪失 | `/context-loss/ng` | `/context-loss/ok` |
| B モジュールスコープの `ref` | `/state-pollution/ng?user=Alice` | `/state-pollution/ok?user=Alice` |
| C Pinia シングルトン | `/pinia-pollution/ng?user=Bob` | `/pinia-pollution/ok?user=Bob` |

## 並行負荷環境での検証

プロダクションサーバーがすでに起動している場合:

```bash
bash scripts/verify.sh
```

またはスクリプトにサーバーのビルド／起動を任せる場合:

```bash
bash scripts/verify.sh
```

任意の環境変数:

- `BASE_URL` (デフォルト `http://127.0.0.1:3000`)
- `PORT` (スクリプトがサーバーを起動する場合のデフォルト `3000`)
- `ROUNDS` (各シナリオにおける並行 human+bot ペアの回数、デフォルト `20`)

### 出力の見方

各行は次のようになります:

```text
[01] state-ng-human         status=200 expected=Alice    rendered=BotUser  result=MISMATCH
```

| フィールド | 意味 |
|-------|---------|
| `status` | プロダクション SSR レスポンスの HTTP ステータス |
| `expected` | そのリクエストのクエリパラメータ `user`（context-loss の場合は空） |
| `rendered` | SSR HTML 内の `data-testid="user"` からパースされた値 |
| `result` | `match` / `MISMATCH` / `ok-status` / `bad-status` |

**期待される挙動**

- **ケース A NG**: 多数の `status=500`（await 後の `nuxt instance unavailable`）
- **ケース A OK**: `status=200`
- **ケース B/C NG**: 並行リクエスト時の `MISMATCH`（人間側のリクエストに bot 名が表示される、またはその逆）
- **ケース B/C OK**: `match` のみ

各ケースの最後にあるサマリー行に集計結果が表示されます。

## 意図的に問題がある箇所

- `composables/useBadContext.ts` — `await` の**後**に `useNuxtApp()` / `useRuntimeConfig()` を呼び出している
- `composables/useGoodContext.ts` — `await` の**前**にそれらのコンポーザブルを退避・保持している（安全）
- `composables/usePollutedState.ts` — リクエスト間で共有されるモジュールスコープの `ref`
- `stores/badStore.ts` — モジュールレベルの `store` に `useBadUserStore()` をキャッシュしている（リクエスト間でシングルトン）

`nuxt.config.ts` で `experimental.asyncContext: false` を設定しているため、Node プロダクション SSR 上でケース A が再現します。

これらの NG パスは失敗例を実証するために存在するため、修正（fix）しないでください。
