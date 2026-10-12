/**
 * OK: useState は SSR 時にリクエスト単位でスコープされるため、並行ユーザー同士で競合しない。
 */
export function useSafeState(requestedUser: string) {
  const userName = useState('safe-user-name', () => '')
  userName.value = requestedUser
  return { userName }
}
