<script setup lang="ts">
const route = useRoute()
const requested = String(route.query.user ?? '')

const { store, nuxtState, piniaId } = await useRequestPinia(requested)
</script>

<template>
  <main>
    <h1>pinia-context OK</h1>
    <p>
      useNuxtApp() is captured before await. use*Store() runs inside
      runWithContext, so it injects this request's Pinia.
    </p>
    <p>requested: <span data-testid="requested">{{ requested }}</span></p>
    <p>rendered: <span data-testid="user">{{ store.userName }}</span></p>
    <p>nuxt: <span data-testid="nuxt">{{ nuxtState }}</span></p>
    <p>pinia: <span data-testid="pinia">{{ piniaId }}</span></p>
  </main>
</template>
