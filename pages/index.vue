<template>
  <main>
    <h1>Unsafe Nuxt SSR 再現デモ</h1>
    <p>
      Nuxt コンテキスト喪失後に <code>use*Store()</code> を呼び出すと、モジュールレベルの <code>activePinia</code> にフォールバックしてリクエスト間で状態汚染が起きる現象を再現する本番 Node SSR デモです。<code>scripts/verify.sh</code> を使用して、並行負荷環境下で各ルートを検証できます。
    </p>

    <h2>Nuxt コンテキスト喪失後の use*Store()</h2>
    <ul>
      <li><a href="/pinia-context/wrong?user=Taro">問題のある実装 (Wrong) /pinia-context/wrong?user=Taro</a></li>
      <li><a href="/pinia-context/setup?user=Taro">検討された実装 (setup) /pinia-context/setup?user=Taro</a></li>
      <li><a href="/pinia-context/run-with-context?user=Taro">検討された実装 (runWithContext) /pinia-context/run-with-context?user=Taro</a></li>
    </ul>
  </main>
</template>
