# unsafe-nuxt-ssr

Nuxt の SSR において、`await` によるコンテキスト喪失後に `use*Store()` を呼び出した結果、Pinia のグローバルフォールバック（`activePinia`）を通じてリクエスト間の状態汚染（Cross-request state pollution）が発生する現象を再現および検証するための最小限の Nuxt SSR アプリケーションです。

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
| 問題のある実装 (Wrong) | `/pinia-context/wrong?user=Taro` | `await` 後に `useContextUserStore()` を呼ぶ |
| 回避策 (setup) | `/pinia-context/setup?user=Taro` | `await` 前の同期部分で `useContextUserStore()` を取得する |
| 回避策 (runWithContext) | `/pinia-context/run-with-context?user=Taro` | `await` 前に `useNuxtApp()` を退避し `runWithContext` 内で取得する |

## 並行負荷環境での検証

プロダクションサーバーがすでに起動している場合、またはスクリプトにサーバーのビルド／起動を任せる場合:

```bash
bash scripts/verify.sh
```

任意の環境変数:

- `BASE_URL` (デフォルト `http://127.0.0.1:3000`)
- `PORT` (スクリプトがサーバーを起動する場合のデフォルト `3000`)
- `ROUNDS` (各シナリオにおける並行 Taro + Hanako ペアの回数、デフォルト `20`)

### 出力の見方

各行は次のようになります:

```text
[01] pinia-ctx-wrong-taro     status=200 expected=Taro     rendered=Hanako   nuxt=absent  pinia=2    result=MISMATCH
```

| フィールド | 意味 |
|-------|---------|
| `status` | プロダクション SSR レスポンスの HTTP ステータス |
| `expected` | そのリクエストのクエリパラメータ `user` |
| `rendered` | SSR HTML 内の `data-testid="user"` からパースされた値 |
| `nuxt` | `data-testid="nuxt"`（`present` / `absent`） |
| `pinia` | `use*Store()` がバインドされた Pinia インスタンスのデバッグ ID |
| `result` | `match` / `MISMATCH` / `bad-status` |

**期待される挙動**

- **pinia-context wrong**: `nuxt=absent` かつ並行リクエスト時に `MISMATCH`（両方のリクエストが単一の `pinia` ID を共有）
- **pinia-context setup / run-with-context**: `nuxt=present` かつ `match` のみ（それぞれ異なる `pinia` ID を保持）

各ケースの最後にあるサマリー行に集計結果が表示されます。

## 主な実装ファイル

- `composables/useWrongPiniaAfterAwait.ts` — 誤った実装。`await` の後に `useContextUserStore()` を呼び出している。すでに Nuxt コンテキストは失われているため（`tryUseNuxtApp()` は null、`useNuxtApp()` は例外をスロー）、Pinia ではエラーにならず `hasInjectionContext()` が false となり、`inject()` をスキップしてモジュールレベルの `activePinia` を使用する。最新のリクエストの Nuxt プラグインが `setActivePinia(pinia)` を行うため、重複する SSR リクエスト間で単一のストアが共有されてしまう。
- `composables/useConsideredPiniaInSetup.ts` — 検討された実装。`await` 前の同期的な setup 部分で `useContextUserStore()` を呼び出すことで、`inject(piniaSymbol)` が該当リクエストの Pinia を返す。
- `composables/useConsideredPiniaInRunWithContext.ts` — 検討された実装。`await` 前に `useNuxtApp()` を退避・取得しておき、`nuxtApp.runWithContext()` 内で `useContextUserStore()` を呼び出す。

`nuxt.config.ts` で `experimental.asyncContext: false` を設定しているため、Node プロダクション SSR 上でネイティブの `await` により Nuxt コンテキストが失われます。

`wrong` パスは失敗例を実証するために存在するため、修正（fix）しないでください。
