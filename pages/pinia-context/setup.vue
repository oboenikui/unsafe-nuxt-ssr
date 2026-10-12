<script setup lang="ts">
const route = useRoute()
const requested = String(route.query.user ?? '')

// 検討された実装: setup がまだ同期的な段階でストアを取得する。
const { store, nuxtState, piniaId } = useConsideredPiniaInSetup(requested)

await new Promise((resolve) => setTimeout(resolve, 80))
</script>

<template>
  <main>
    <h1>pinia-context considered — setup</h1>
    <p>
      検討された実装: await 前の setup 内で use*Store() が実行されるため、該当リクエストの Pinia が注入されます。
    </p>
    <p>requested: <span data-testid="requested">{{ requested }}</span></p>
    <p>rendered: <span data-testid="user">{{ store.userName }}</span></p>
    <p>nuxt: <span data-testid="nuxt">{{ nuxtState }}</span></p>
    <p>pinia: <span data-testid="pinia">{{ piniaId }}</span></p>
  </main>
</template>
