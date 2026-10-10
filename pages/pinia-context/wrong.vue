<script setup lang="ts">
const route = useRoute()
const requested = String(route.query.user ?? '')

const { store, nuxtState, piniaId } = await useWrongPiniaAfterAwait(requested)
</script>

<template>
  <main>
    <h1>pinia-context wrong</h1>
    <p>
      Wrong implementation: use*Store() runs after await, so it binds the
      module-level active Pinia.
    </p>
    <p>requested: <span data-testid="requested">{{ requested }}</span></p>
    <p>rendered: <span data-testid="user">{{ store.userName }}</span></p>
    <p>nuxt: <span data-testid="nuxt">{{ nuxtState }}</span></p>
    <p>pinia: <span data-testid="pinia">{{ piniaId }}</span></p>
  </main>
</template>
