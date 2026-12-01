import { piniaDebugId, piniaOf, useContextUserStore } from '~/stores/contextUserStore'

export default defineNuxtRouteMiddleware(async (to) => {
  const requested = String(to.query.user ?? '')

  await new Promise((resolve) => setTimeout(resolve, 40))

  // defineNuxtRouteMiddleware 直下の await 後は unctx 変換により tryUseNuxtApp() は残るが、
  // Vue の hasInjectionContext() は false になるため activePinia にフォールバックする。
  const nuxtState = tryUseNuxtApp() ? 'present' : 'absent'
  const store = useContextUserStore()
  const piniaId = piniaDebugId(piniaOf(store))
  store.setUserName(requested)

  await new Promise((resolve) => setTimeout(resolve, 80))

  // ミドルウェア内で掴んだ store の値と診断情報をリクエスト固有の useState でページへ渡す
  useState('mw-diag', () => ({
    rendered: store.userName,
    nuxtState,
    piniaId,
  }))
})
