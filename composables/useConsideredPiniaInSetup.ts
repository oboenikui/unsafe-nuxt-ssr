/**
 * 検討された実装 (Considered implementation): setup の同期処理部分で use*Store() を呼び出す。
 *
 * inject(piniaSymbol) が該当リクエストの Pinia を参照できる状態を維持する。取得したストアインスタンスを
 * 保持し、後続の await 後にもそれを使用する。setup 内のあらゆる await より前に呼び出す必要がある。
 */
export function useConsideredPiniaInSetup(requestedUser: string) {
  const nuxtState = tryUseNuxtApp() ? 'present' : 'absent'
  const store = useContextUserStore()
  const piniaId = piniaDebugId(piniaOf(store))
  store.setUserName(requestedUser)
  return { store, nuxtState, piniaId }
}
