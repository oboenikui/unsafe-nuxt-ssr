# unsafe-nuxt-ssr

リクエスト間での状態汚染（Cross-request state pollution）を再現および検証するための最小限の Nuxt 3 SSR アプリケーションです:

1. **モジュールスコープ `ref` による状態汚染**
2. **明示的な Pinia ストアシングルトン** (`use*Store()` のモジュールレベルキャッシュ)
3. **Nuxt コンテキスト喪失後の Pinia グローバルフォールバック** — シングルトン問題のさらなる発展形。リクエストコンテキスト外で `use*Store()` が呼び出されると、モジュールレベルの `activePinia` にバインドされます。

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

| ケース | NG / 問題のある実装 (Wrong) | OK / 検討された実装 (Considered) |
|------|-----------------------------|---------------------------------|
| A モジュールスコープの `ref` | `/state-pollution/ng?user=Alice` | `/state-pollution/ok?user=Alice` |
| B Pinia シングルトン | `/pinia-pollution/ng?user=Bob` | `/pinia-pollution/ok?user=Bob` |
| C コンテキスト喪失後のストア | `/pinia-context/wrong?user=Ada` | `/pinia-context/setup?user=Ada` および `/pinia-context/run-with-context?user=Ada` |

ケース C には 2 つの検討された実装があります: `await` 前に setup 内でストアを取得するか、`await` 前に `useNuxtApp()` を退避・取得しておき `runWithContext` 内で `use*Store()` を呼び出します。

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
[01] pinia-ctx-wrong-human   status=200 expected=Ada      rendered=BotUser  nuxt=absent pinia=2 result=MISMATCH
```

| フィールド | 意味 |
|-------|---------|
| `status` | プロダクション SSR レスポンスの HTTP ステータス |
| `expected` | そのリクエストのクエリパラメータ `user` |
| `rendered` | SSR HTML 内の `data-testid="user"` からパースされた値 |
| `nuxt` | ページで報告される場合（ケース C）の `data-testid="nuxt"`（`present` / `absent`） |
| `pinia` | `use*Store()` がバインドされた Pinia インスタンスのデバッグ ID（ケース C） |
| `result` | `match` / `MISMATCH` / `bad-status` |

**期待される挙動**

- **ケース A/B NG**: 並行リクエスト時の `MISMATCH`（人間側のリクエストに bot 名が表示される、またはその逆）
- **ケース A/B OK**: `match` のみ
- **ケース C wrong**: `nuxt=absent` かつ並行リクエスト時に `MISMATCH`（両方のリクエストが単一の `pinia` ID を共有）
- **ケース C setup / run-with-context**: `nuxt=present` かつ `match` のみ（それぞれ異なる `pinia` ID を保持）

各ケースの最後にあるサマリー行に集計結果が表示されます。

## 意図的に問題がある箇所

- `composables/usePollutedState.ts` — リクエスト間で共有されるモジュールスコープの `ref`
- `stores/badStore.ts` — モジュールレベルの `store` に `useBadUserStore()` をキャッシュしている（リクエスト間でシングルトン）
- `composables/useWrongPiniaAfterAwait.ts` — 誤った実装。`await` の後に `useContextUserStore()` を呼び出している。すでに Nuxt コンテキストは失われているため（`tryUseNuxtApp()` は null、`useNuxtApp()` は例外をスロー）、Pinia ではエラーにならず `hasInjectionContext()` が false となり、`inject()` をスキップしてモジュールレベルの `activePinia` を使用する。最新のリクエストの Nuxt プラグインが `setActivePinia(pinia)` を行うため、重複する SSR リクエスト間で単一のストアが共有されてしまう。
- `composables/useConsideredPiniaInSetup.ts` — 検討された実装。`await` 前の同期的な setup 部分で `useContextUserStore()` を呼び出すことで、`inject(piniaSymbol)` が該当リクエストの Pinia を返す。
- `composables/useConsideredPiniaInRunWithContext.ts` — 検討された実装。`await` 前に `useNuxtApp()` を退避・取得しておき、`nuxtApp.runWithContext()` 内で `useContextUserStore()` を呼び出す。

`nuxt.config.ts` で `experimental.asyncContext: false` を設定しているため、Node プロダクション SSR 上でネイティブの `await` により Nuxt コンテキストが失われます。

これらの NG / wrong パスは失敗例を実証するために存在するため、修正（fix）しないでください。
