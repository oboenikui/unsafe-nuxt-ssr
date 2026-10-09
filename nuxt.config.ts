// https://nuxt.com/docs/api/configuration/nuxt-config
export default defineNuxtConfig({
  ssr: true,
  modules: ['@pinia/nuxt'],
  compatibilityDate: '2024-11-01',
  devtools: { enabled: false },
  // Keep default-off behavior explicit so Case A (context loss after await) reproduces.
  experimental: {
    asyncContext: false
  }
})
