<script setup lang="ts">
const route = useRoute()
const requested = String(route.query.user ?? '')

// Intentionally wrong: shared module-scope ref
const { userName } = usePollutedState(requested)

// Widen the race window so concurrent SSR requests can collide
await new Promise((resolve) => setTimeout(resolve, 80))
</script>

<template>
  <main>
    <h1>state-pollution NG</h1>
    <p>requested: <span data-testid="requested">{{ requested }}</span></p>
    <p>rendered: <span data-testid="user">{{ userName }}</span></p>
  </main>
</template>
