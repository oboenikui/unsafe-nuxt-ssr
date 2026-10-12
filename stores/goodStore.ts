import { defineStore } from 'pinia'

/**
 * OK: ストアの定義のみを行う。各 SSR リクエストが自身の Pinia インスタンスを取得できるよう、
 * ページやコンポーザブルの setup 内で useGoodUserStore() を呼び出す。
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
