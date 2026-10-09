<script setup lang="ts">
const route = useRoute()
const requested = String(route.query.user ?? '')

const { userName } = useSafeState(requested)

await new Promise((resolve) => setTimeout(resolve, 80))
</script>

<template>
  <main>
    <h1>state-pollution OK</h1>
    <p>requested: <span data-testid="requested">{{ requested }}</span></p>
    <p>rendered: <span data-testid="user">{{ userName }}</span></p>
  </main>
</template>
