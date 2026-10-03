<script setup lang="ts">
const result = await useBadContext()
</script>

<template>
  <main>
    <h1>context-loss NG</h1>
    <p data-testid="message">{{ result.message }}</p>
  </main>
</template>
