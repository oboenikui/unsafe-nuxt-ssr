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
 * NG: SSR リクエスト間で単一のストアインスタンスをモジュールスコープに保持する。
 *
 * インポート時点では Pinia が準備できていないため、初回の呼び出しで `store` が初期化され
 * （モジュールスコープでの `const store = useUserStore()` と同等の状態）、
 * それ以降のすべてのリクエストが同一のオブジェクトを再利用するため、ユーザーデータの漏洩・取り違えが発生する。
 */
export let store: ReturnType<typeof useBadUserStore> | undefined

export function getBadStore() {
  if (!store) {
    // トップレベルの `const store = useUserStore()` と同等
    store = useBadUserStore()
  }
  return store
}
