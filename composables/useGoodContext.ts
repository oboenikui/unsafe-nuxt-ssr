/**
 * OK: await の前に Nuxt コンポーザブルを退避・保持する。
 * （experimental.asyncContext=false の場合、runWithContext 内であっても
 * ネイティブの setTimeout によりコンテキストが失われるため、await 前の保持が確実な解決策となる。）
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
