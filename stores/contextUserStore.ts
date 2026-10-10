import { defineStore } from 'pinia'

/**
 * Shared store id for the lost-context Pinia repro.
 * The store definition is fine. The bug is which Pinia instance
 * useContextUserStore() binds to after Nuxt context is gone.
 */
export const useContextUserStore = defineStore('context-user', {
  state: () => ({
    userName: '' as string
  }),
  actions: {
    setUserName(name: string) {
      this.userName = name
    }
  }
})

const piniaIds = new WeakMap<object, number>()
let nextPiniaId = 1

/** Stable label so concurrent SSR responses can show a shared Pinia instance. */
export function piniaDebugId(pinia: object) {
  const existing = piniaIds.get(pinia)
  if (existing !== undefined) return existing
  const id = nextPiniaId++
  piniaIds.set(pinia, id)
  return id
}
