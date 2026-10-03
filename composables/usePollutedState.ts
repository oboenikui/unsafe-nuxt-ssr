/**
 * NG: module-scope ref is shared across concurrent SSR requests.
 * Two overlapping requests can overwrite each other's userName.
 */
const userName = ref('')

export function usePollutedState(requestedUser: string) {
  userName.value = requestedUser
  return { userName }
}
