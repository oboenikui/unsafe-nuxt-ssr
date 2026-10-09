import { defineStore } from 'pinia'

export const useBadUserStore = defineStore('bad-user', {
  state: () => ({
    userName: '' as string
  }),
  actions: {
    setUserName(name: string) {
      this.userName = name
    }
  }
})

/**
 * NG: hold one store instance at module scope across SSR requests.
 *
 * Pinia is not ready at import time, so the first call initializes
 * `store` (same idea as `const store = useUserStore()` at module scope)
 * and every later request reuses that same object → user data leaks.
 */
export let store: ReturnType<typeof useBadUserStore> | undefined

export function getBadStore() {
  if (!store) {
    // Equivalent to top-level: const store = useUserStore()
    store = useBadUserStore()
  }
  return store
}
