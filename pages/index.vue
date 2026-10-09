<template>
  <main>
    <h1>Unsafe Nuxt SSR reproductions</h1>
    <p>
      Production Node SSR demo for Nuxt context loss after await and
      cross-request state pollution. Hit NG and OK routes under concurrent load
      via <code>scripts/verify.sh</code>.
    </p>

    <h2>Case A — context lost after await</h2>
    <ul>
      <li><a href="/context-loss/ng">NG /context-loss/ng</a></li>
      <li><a href="/context-loss/ok">OK /context-loss/ok</a></li>
    </ul>

    <h2>Case B — module-scope ref pollution</h2>
    <ul>
      <li><a href="/state-pollution/ng?user=Alice">NG /state-pollution/ng?user=Alice</a></li>
      <li><a href="/state-pollution/ok?user=Alice">OK /state-pollution/ok?user=Alice</a></li>
    </ul>

    <h2>Case C — Pinia module-scope pollution</h2>
    <ul>
      <li><a href="/pinia-pollution/ng?user=Bob">NG /pinia-pollution/ng?user=Bob</a></li>
      <li><a href="/pinia-pollution/ok?user=Bob">OK /pinia-pollution/ok?user=Bob</a></li>
    </ul>
  </main>
</template>
