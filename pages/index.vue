<template>
  <main>
    <h1>Unsafe Nuxt SSR 再現デモ</h1>
    <p>
      <code>await</code> 後に引数なしで <code>use*Store()</code> を呼び出すと、Vue のインジェクションコンテキスト喪失に伴ってモジュールレベルの <code>activePinia</code> にフォールバックし、リクエスト間で状態汚染が起きる現象を再現する本番 Node SSR デモです。<code>scripts/verify.sh</code> を使用して、並行負荷環境下で各ルートを検証できます。
    </p>

    <h2>問題のある実装（状態汚染が発生）</h2>
    <ul>
      <li><a href="/pinia-context/wrong?user=Taro">composable 内の await 後: /pinia-context/wrong?user=Taro</a></li>
      <li><a href="/pinia-context/middleware-wrong?user=Taro">ルートミドルウェア直下の await 後: /pinia-context/middleware-wrong?user=Taro</a></li>
    </ul>

    <h2>回避策（リクエストごとに分離）</h2>
    <ul>
      <li><a href="/pinia-context/setup?user=Taro">方法A (setup 同期部分で取得): /pinia-context/setup?user=Taro</a></li>
      <li><a href="/pinia-context/run-with-context?user=Taro">方法B (runWithContext で復元): /pinia-context/run-with-context?user=Taro</a></li>
      <li><a href="/pinia-context/explicit-pinia?user=Taro">方法C (useStore(pinia) 明示渡し): /pinia-context/explicit-pinia?user=Taro</a></li>
    </ul>
  </main>
</template>
