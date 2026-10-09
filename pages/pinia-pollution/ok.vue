<script setup lang="ts">
const route = useRoute()
const requested = String(route.query.user ?? '')

// OK: call the store composable inside setup (per-request)
const store = useGoodUserStore()
store.setUserName(requested)

await new Promise((resolve) => setTimeout(resolve, 80))
</script>

<template>
  <main>
    <h1>pinia-pollution OK</h1>
    <p>requested: <span data-testid="requested">{{ requested }}</span></p>
    <p>rendered: <span data-testid="user">{{ store.userName }}</span></p>
  </main>
</template>
