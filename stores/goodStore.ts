import { defineStore } from 'pinia'

/**
 * OK: define the store only. Call useGoodUserStore() inside page/composable
 * setup so each SSR request gets its own Pinia-backed instance.
 */
export const useGoodUserStore = defineStore('good-user', {
  state: () => ({
    userName: '' as string
  }),
  actions: {
    setUserName(name: string) {
      this.userName = name
    }
  }
})
