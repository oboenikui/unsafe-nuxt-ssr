<script setup lang="ts">
const route = useRoute()
const requested = String(route.query.user ?? '')

// Considered implementation: take the store while setup is still synchronous.
const { store, nuxtState, piniaId } = useConsideredPiniaInSetup(requested)

await new Promise((resolve) => setTimeout(resolve, 80))
</script>

<template>
  <main>
    <h1>pinia-context considered — setup</h1>
    <p>
      Considered implementation: use*Store() runs in setup, before await, so
      it injects this request's Pinia.
    </p>
    <p>requested: <span data-testid="requested">{{ requested }}</span></p>
    <p>rendered: <span data-testid="user">{{ store.userName }}</span></p>
    <p>nuxt: <span data-testid="nuxt">{{ nuxtState }}</span></p>
    <p>pinia: <span data-testid="pinia">{{ piniaId }}</span></p>
  </main>
</template>
