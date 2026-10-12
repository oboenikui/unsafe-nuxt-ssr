/**
 * NG: モジュールスコープの ref は並行する SSR リクエスト間で共有される。
 * 重複する2つのリクエストが互いの userName を上書きしてしまう可能性がある。
 */
const userName = ref('')

export function usePollutedState(requestedUser: string) {
  userName.value = requestedUser
  return { userName }
}
