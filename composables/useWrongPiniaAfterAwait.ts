/**
 * 問題のある実装 (Wrong implementation)。
 *
 * await 後は Nuxt コンテキストが失われるため、tryUseNuxtApp() は null を返し、useNuxtApp() は
 * 例外をスローする。しかし use*Store() はここでは例外をスローしない。hasInjectionContext() が
 * false になるため、Pinia は inject(piniaSymbol) をスキップし、最新のリクエストのプラグインによって
 * 設定されたモジュールレベルの activePinia を使用する。その結果、並行する SSR リクエスト間で
 * 単一のストアが共有されてしまう。
 */
export async function useWrongPiniaAfterAwait(requestedUser: string) {
  await new Promise((resolve) => setTimeout(resolve, 40))

  const nuxtState = tryUseNuxtApp() ? 'present' : 'absent'
  const store = useContextUserStore()
  const piniaId = piniaDebugId(piniaOf(store))
  store.setUserName(requestedUser)

  // どちらのレスポンスもレンダリングされる前に、処理中のもう一方のリクエストが
  // 共有ストアを上書きできるよう待機時間を設ける。
  await new Promise((resolve) => setTimeout(resolve, 80))

  return { store, nuxtState, piniaId }
}
