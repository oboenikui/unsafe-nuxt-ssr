/**
 * NG: awaits, then calls Nuxt composables.
 * On SSR the async context is lost after await, so useNuxtApp()/useRuntimeConfig()
 * throw "nuxt instance unavailable" and the request returns 500.
 */
export async function useBadContext() {
  await new Promise((resolve) => setTimeout(resolve, 30))
  const nuxtApp = useNuxtApp()
  const config = useRuntimeConfig()
  return {
    message: 'context-ok',
    ssr: import.meta.server,
    hasApp: Boolean(nuxtApp),
    hasConfig: Boolean(config)
  }
}
