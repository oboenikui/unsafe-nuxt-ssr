<script setup lang="ts">
const route = useRoute()
const requested = String(route.query.user ?? '')

const { store, nuxtState, piniaId } = await useConsideredPiniaExplicit(requested)
</script>

<template>
  <main>
    <h1>pinia-context considered — explicit pinia</h1>
    <p>
      検討された実装: await 前に usePinia() を退避し、use*Store(pinia) に明示的に渡します。
    </p>
    <p>requested: <span data-testid="requested">{{ requested }}</span></p>
    <p>rendered: <span data-testid="user">{{ store.userName }}</span></p>
    <p>nuxt: <span data-testid="nuxt">{{ nuxtState }}</span></p>
    <p>pinia: <span data-testid="pinia">{{ piniaId }}</span></p>
  </main>
</template>
