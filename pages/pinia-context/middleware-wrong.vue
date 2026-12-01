<script setup lang="ts">
definePageMeta({
  middleware: 'wrong-pinia',
})

const route = useRoute()
const requested = String(route.query.user ?? '')
const diag = useState<{ rendered: string; nuxtState: string; piniaId: number }>('mw-diag')
</script>

<template>
  <main>
    <h1>pinia-context middleware wrong</h1>
    <p>
      問題のある実装 (middleware): defineNuxtRouteMiddleware 内の await 後に use*Store() を実行します。
    </p>
    <p>requested: <span data-testid="requested">{{ requested }}</span></p>
    <p>rendered: <span data-testid="user">{{ diag?.rendered }}</span></p>
    <p>nuxt: <span data-testid="nuxt">{{ diag?.nuxtState }}</span></p>
    <p>pinia: <span data-testid="pinia">{{ diag?.piniaId }}</span></p>
  </main>
</template>
