/**
 * OK: capture Nuxt composables before await.
 * (With experimental.asyncContext=false, native setTimeout still drops context
 * even inside runWithContext — so capture-before-await is the reliable fix.)
 */
export async function useGoodContext() {
  const nuxtApp = useNuxtApp()
  const config = useRuntimeConfig()
  await new Promise((resolve) => setTimeout(resolve, 30))
  return {
    message: 'context-ok',
    ssr: import.meta.server,
    hasApp: Boolean(nuxtApp),
    hasConfig: Boolean(config)
  }
}
