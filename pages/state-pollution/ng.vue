<script setup lang="ts">
const route = useRoute()
const requested = String(route.query.user ?? '')

// 意図的な問題: 共有されたモジュールスコープの ref
const { userName } = usePollutedState(requested)

// 並行 SSR リクエストが衝突しやすいよう、レースコンディションの発生猶予時間を広げる
await new Promise((resolve) => setTimeout(resolve, 80))
</script>

<template>
  <main>
    <h1>state-pollution NG</h1>
    <p>requested: <span data-testid="requested">{{ requested }}</span></p>
    <p>rendered: <span data-testid="user">{{ userName }}</span></p>
  </main>
</template>
