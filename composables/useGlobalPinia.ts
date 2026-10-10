/**
 * NG: call use*Store() after Nuxt context is gone.
 *
 * This is not a check for whether useNuxtApp() returns null. After await,
 * tryUseNuxtApp() is null and useNuxtApp() would throw. Pinia's use*Store()
 * does not throw in that same spot:
 *
 *   hasInjectionContext() is false, so it skips inject(piniaSymbol)
 *   and uses the module-level `activePinia`.
 *
 * @pinia/nuxt's plugin calls setActivePinia(pinia) on every request, so that
 * module slot holds whichever request ran last. Concurrent SSR requests
 * therefore read and write one shared store.
 */
export async function useGlobalPinia(requestedUser: string) {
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
