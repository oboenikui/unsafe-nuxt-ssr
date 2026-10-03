/**
 * OK: keep Nuxt context across await via nuxtApp.runWithContext
 * (alternatively: call useNuxtApp/useRuntimeConfig before the await).
 */
export async function useGoodContext() {
  const nuxtApp = useNuxtApp()
  return await nuxtApp.runWithContext(async () => {
    await new Promise((resolve) => setTimeout(resolve, 30))
    const app = useNuxtApp()
    const config = useRuntimeConfig()
    return {
      message: 'context-ok',
      ssr: import.meta.server,
      hasApp: Boolean(app),
      hasConfig: Boolean(config)
    }
  })
}
