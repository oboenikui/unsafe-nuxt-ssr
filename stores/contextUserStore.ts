import { defineStore } from 'pinia'

/**
 * コンテキスト喪失時の Pinia 再現用の共通ストア ID。
 * ストア定義自体には問題はなく、Nuxt コンテキスト喪失後に
 * useContextUserStore() がどの Pinia インスタンスにバインドされるかが不具合の原因となる。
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

/** 並行 SSR レスポンスで同一の Pinia インスタンスが共有されていることを示すための固定ラベル */
export function piniaDebugId(pinia: object | null | undefined) {
  if (pinia == null || typeof pinia !== 'object') return 0
  const existing = piniaIds.get(pinia)
  if (existing !== undefined) return existing
  const id = nextPiniaId++
  piniaIds.set(pinia, id)
  return id
}

/** Pinia 2 のストアはインスタンスを `_p` に保持する（プロダクションビルドでは `$pinia` は省略される）。 */
export function piniaOf(store: object) {
  return (store as { _p?: object })._p
}
