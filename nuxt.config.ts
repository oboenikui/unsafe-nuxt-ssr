// https://nuxt.com/docs/api/configuration/nuxt-config
export default defineNuxtConfig({
  ssr: true,
  modules: ['@pinia/nuxt'],
  compatibilityDate: '2024-11-01',
  devtools: { enabled: false },
  // ケース A（await 後のコンテキスト喪失）を再現させるため、デフォルト無効の挙動を明示的に維持。
  experimental: {
    asyncContext: false
  }
})
