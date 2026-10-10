/**
 * Considered implementation: resolve the store inside the captured Nuxt app.
 *
 * useNuxtApp() is taken before await. After the context is gone,
 * nuxtApp.runWithContext() sets Vue's currentApp for the synchronous
 * use*Store() call, so inject(piniaSymbol) returns this request's Pinia
 * instead of the module-level activePinia.
 */
export async function useConsideredPiniaInRunWithContext(requestedUser: string) {
  const nuxtApp = useNuxtApp()
  await new Promise((resolve) => setTimeout(resolve, 40))

  let nuxtState = 'absent'
  // Server runWithContext goes through unctx callAsync and returns a Promise.
  const store = await nuxtApp.runWithContext(() => {
    nuxtState = tryUseNuxtApp() ? 'present' : 'absent'
    return useContextUserStore()
  })
  const piniaId = piniaDebugId(piniaOf(store))
  store.setUserName(requestedUser)

  await new Promise((resolve) => setTimeout(resolve, 80))

  return { store, nuxtState, piniaId }
}
