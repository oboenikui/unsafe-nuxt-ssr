/**
 * OK: useState is request-scoped on SSR, so concurrent users do not collide.
 */
export function useSafeState(requestedUser: string) {
  const userName = useState('safe-user-name', () => '')
  userName.value = requestedUser
  return { userName }
}
