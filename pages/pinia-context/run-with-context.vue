<script setup lang="ts">
const route = useRoute()
const requested = String(route.query.user ?? '')

const { store, nuxtState, piniaId } = await useConsideredPiniaInRunWithContext(requested)
</script>

<template>
  <main>
    <h1>pinia-context considered — runWithContext</h1>
    <p>
      検討された実装: await 前に useNuxtApp() を退避・取得し、runWithContext 内で use*Store() を実行します。
    </p>
    <p>requested: <span data-testid="requested">{{ requested }}</span></p>
    <p>rendered: <span data-testid="user">{{ store.userName }}</span></p>
    <p>nuxt: <span data-testid="nuxt">{{ nuxtState }}</span></p>
    <p>pinia: <span data-testid="pinia">{{ piniaId }}</span></p>
  </main>
</template>
