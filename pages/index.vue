<template>
  <main>
    <h1>Unsafe Nuxt SSR 再現デモ</h1>
    <p>
      リクエスト間での状態汚染を再現する本番 Node SSR デモです。最後のケースは Pinia シングルトン問題のさらなる発展形で、Nuxt コンテキスト喪失後に use*Store() を呼び出すとモジュールレベルのアクティブな Pinia にバインドされてしまいます。<code>scripts/verify.sh</code> を使用して、並行負荷環境下で各ルートを検証できます。
    </p>

    <h2>ケース A — モジュールスコープ ref による状態汚染</h2>
    <ul>
      <li><a href="/state-pollution/ng?user=Alice">NG /state-pollution/ng?user=Alice</a></li>
      <li><a href="/state-pollution/ok?user=Alice">OK /state-pollution/ok?user=Alice</a></li>
    </ul>

    <h2>ケース B — Pinia モジュールスコープのストアキャッシュ</h2>
    <ul>
      <li><a href="/pinia-pollution/ng?user=Bob">NG /pinia-pollution/ng?user=Bob</a></li>
      <li><a href="/pinia-pollution/ok?user=Bob">OK /pinia-pollution/ok?user=Bob</a></li>
    </ul>

    <h2>ケース C — Nuxt コンテキスト喪失後の use*Store()</h2>
    <ul>
      <li><a href="/pinia-context/wrong?user=Ada">問題のある実装 (Wrong) /pinia-context/wrong?user=Ada</a></li>
      <li><a href="/pinia-context/setup?user=Ada">検討された実装 (setup) /pinia-context/setup?user=Ada</a></li>
      <li><a href="/pinia-context/run-with-context?user=Ada">検討された実装 (runWithContext) /pinia-context/run-with-context?user=Ada</a></li>
    </ul>
  </main>
</template>
