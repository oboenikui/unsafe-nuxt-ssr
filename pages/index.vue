<template>
  <main>
    <h1>Unsafe Nuxt SSR reproductions</h1>
    <p>
      Production Node SSR demo for cross-request state pollution, including
      Pinia falling back to the module-level active instance when Nuxt context
      is gone. Hit NG and OK routes under concurrent load via
      <code>scripts/verify.sh</code>.
    </p>

    <h2>Case A — use*Store() after Nuxt context is gone</h2>
    <ul>
      <li><a href="/pinia-context/ng?user=Ada">NG /pinia-context/ng?user=Ada</a></li>
      <li><a href="/pinia-context/ok?user=Ada">OK /pinia-context/ok?user=Ada</a></li>
    </ul>

    <h2>Case B — module-scope ref pollution</h2>
    <ul>
      <li><a href="/state-pollution/ng?user=Alice">NG /state-pollution/ng?user=Alice</a></li>
      <li><a href="/state-pollution/ok?user=Alice">OK /state-pollution/ok?user=Alice</a></li>
    </ul>

    <h2>Case C — Pinia module-scope store cache</h2>
    <ul>
      <li><a href="/pinia-pollution/ng?user=Bob">NG /pinia-pollution/ng?user=Bob</a></li>
      <li><a href="/pinia-pollution/ok?user=Bob">OK /pinia-pollution/ok?user=Bob</a></li>
    </ul>
  </main>
</template>
