/**
 * 検討された実装 (Considered implementation): await 前に Pinia インスタンスを退避し、use*Store(pinia) へ明示的に渡す。
 */
export async function useConsideredPiniaExplicit(requestedUser: string) {
  const pinia = usePinia()
  await new Promise((resolve) => setTimeout(resolve, 40))

  const nuxtState = tryUseNuxtApp() ? 'present' : 'absent'
  const store = useContextUserStore(pinia)
  const piniaId = piniaDebugId(piniaOf(store))
  store.setUserName(requestedUser)

  await new Promise((resolve) => setTimeout(resolve, 80))

  return { store, nuxtState, piniaId }
}
