/**
 * 検討された実装 (Considered implementation): 退避した Nuxt アプリインスタンス内でストアを解決する。
 *
 * await 前に useNuxtApp() を取得しておく。コンテキストが失われた後でも、
 * nuxtApp.runWithContext() が同期的な use*Store() 呼び出しに対して Vue の currentApp を設定するため、
 * inject(piniaSymbol) はモジュールレベルの activePinia ではなく該当リクエストの Pinia を返す。
 */
export async function useConsideredPiniaInRunWithContext(requestedUser: string) {
  const nuxtApp = useNuxtApp()
  await new Promise((resolve) => setTimeout(resolve, 40))

  let nuxtState = 'absent'
  // サーバー側の runWithContext は unctx の callAsync を経由し、Promise を返す。
  const store = await nuxtApp.runWithContext(() => {
    nuxtState = tryUseNuxtApp() ? 'present' : 'absent'
    return useContextUserStore()
  })
  const piniaId = piniaDebugId(piniaOf(store))
  store.setUserName(requestedUser)

  await new Promise((resolve) => setTimeout(resolve, 80))

  return { store, nuxtState, piniaId }
}
