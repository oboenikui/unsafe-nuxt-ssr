<template>
  <main>
    <h1>Unsafe Nuxt SSR reproductions</h1>
    <p>
      Production Node SSR demo for cross-request state pollution. The last case
      is the Pinia singleton problem taken one step further: calling use*Store()
      after Nuxt context is gone binds the module-level active Pinia. Hit the
      routes under concurrent load via <code>scripts/verify.sh</code>.
    </p>

    <h2>Case A — module-scope ref pollution</h2>
    <ul>
      <li><a href="/state-pollution/ng?user=Alice">NG /state-pollution/ng?user=Alice</a></li>
      <li><a href="/state-pollution/ok?user=Alice">OK /state-pollution/ok?user=Alice</a></li>
    </ul>

    <h2>Case B — Pinia module-scope store cache</h2>
    <ul>
      <li><a href="/pinia-pollution/ng?user=Bob">NG /pinia-pollution/ng?user=Bob</a></li>
      <li><a href="/pinia-pollution/ok?user=Bob">OK /pinia-pollution/ok?user=Bob</a></li>
    </ul>

    <h2>Case C — use*Store() after Nuxt context is gone</h2>
    <ul>
      <li><a href="/pinia-context/wrong?user=Ada">Wrong /pinia-context/wrong?user=Ada</a></li>
      <li><a href="/pinia-context/setup?user=Ada">Considered (setup) /pinia-context/setup?user=Ada</a></li>
      <li><a href="/pinia-context/run-with-context?user=Ada">Considered (runWithContext) /pinia-context/run-with-context?user=Ada</a></li>
    </ul>
  </main>
</template>
