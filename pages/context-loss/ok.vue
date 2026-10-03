<script setup lang="ts">
const result = await useGoodContext()
</script>

<template>
  <main>
    <h1>context-loss OK</h1>
    <p data-testid="message">{{ result.message }}</p>
  </main>
</template>
