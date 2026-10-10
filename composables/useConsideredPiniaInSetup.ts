/**
 * Considered implementation: call use*Store() in the synchronous part of setup.
 *
 * inject(piniaSymbol) still sees this request's Pinia. Keep that store instance
 * and use it after later awaits. Call this before any await in setup.
 */
export function useConsideredPiniaInSetup(requestedUser: string) {
  const nuxtState = tryUseNuxtApp() ? 'present' : 'absent'
  const store = useContextUserStore()
  const piniaId = piniaDebugId(piniaOf(store))
  store.setUserName(requestedUser)
  return { store, nuxtState, piniaId }
}
