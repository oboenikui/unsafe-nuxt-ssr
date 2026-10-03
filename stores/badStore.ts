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
 * NG: keep a single store instance at module scope.
 * After the first SSR request initializes it, every later request reuses
 * the same Pinia store object — cross-request user data pollution.
 */
// eslint-disable-next-line prefer-const -- intentionally mutated once then shared
let store: ReturnType<typeof useBadUserStore> | undefined

export function getBadStore() {
  if (!store) {
    store = useBadUserStore()
  }
  return store
}

// Alias matching the "const store = useUserStore()" module-scope pattern
export { store as moduleScopedStore }
