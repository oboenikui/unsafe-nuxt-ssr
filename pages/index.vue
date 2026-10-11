<template>
  <main>
    <h1>Unsafe Nuxt SSR 再現デモ</h1>
    <p>
      Nuxt における await 後のコンテキスト喪失およびリクエスト間での状態汚染を再現する本番 Node SSR デモです。
      <code>scripts/verify.sh</code> を使用して、並行負荷環境下で NG および OK ルートを検証できます。
    </p>

    <h2>ケース A — await 後のコンテキスト喪失</h2>
    <ul>
      <li><a href="/context-loss/ng">NG /context-loss/ng</a></li>
      <li><a href="/context-loss/ok">OK /context-loss/ok</a></li>
    </ul>

    <h2>ケース B — モジュールスコープ ref による状態汚染</h2>
    <ul>
      <li><a href="/state-pollution/ng?user=Alice">NG /state-pollution/ng?user=Alice</a></li>
      <li><a href="/state-pollution/ok?user=Alice">OK /state-pollution/ok?user=Alice</a></li>
    </ul>

    <h2>ケース C — Pinia モジュールスコープによる状態汚染</h2>
    <ul>
      <li><a href="/pinia-pollution/ng?user=Bob">NG /pinia-pollution/ng?user=Bob</a></li>
      <li><a href="/pinia-pollution/ok?user=Bob">OK /pinia-pollution/ok?user=Bob</a></li>
    </ul>
  </main>
</template>
