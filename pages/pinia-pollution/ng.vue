<script setup lang="ts">
const route = useRoute()
const requested = String(route.query.user ?? '')

// Intentionally wrong: module-scoped singleton store instance
const store = getBadStore()
store.setUserName(requested)

// Widen the race window for concurrent SSR pollution
await new Promise((resolve) => setTimeout(resolve, 80))
</script>

<template>
  <main>
    <h1>pinia-pollution NG</h1>
    <p>requested: <span data-testid="requested">{{ requested }}</span></p>
    <p>rendered: <span data-testid="user">{{ store.userName }}</span></p>
  </main>
</template>
