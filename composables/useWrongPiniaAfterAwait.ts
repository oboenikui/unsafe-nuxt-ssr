/**
 * Wrong implementation.
 *
 * After await, Nuxt context is gone: tryUseNuxtApp() is null and useNuxtApp()
 * would throw. use*Store() does not throw there. hasInjectionContext() is
 * false, so Pinia skips inject(piniaSymbol) and uses the module-level
 * activePinia written by the latest request's plugin. Concurrent SSR requests
 * then share one store.
 */
export async function useWrongPiniaAfterAwait(requestedUser: string) {
  await new Promise((resolve) => setTimeout(resolve, 40))

  const nuxtState = tryUseNuxtApp() ? 'present' : 'absent'
  const store = useContextUserStore()
  const piniaId = piniaDebugId(piniaOf(store))
  store.setUserName(requestedUser)

  // Keep the shared store alive so the other in-flight request can overwrite it
  // before either response is rendered.
  await new Promise((resolve) => setTimeout(resolve, 80))

  return { store, nuxtState, piniaId }
}
