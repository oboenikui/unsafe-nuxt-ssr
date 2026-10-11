/**
 * NG: await の後に Nuxt コンポーザブルを呼び出す。
 * SSR では await の後に非同期コンテキストが失われるため、useNuxtApp() や useRuntimeConfig() が
 * "nuxt instance unavailable" をスローし、リクエストは 500 エラーとなる。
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
