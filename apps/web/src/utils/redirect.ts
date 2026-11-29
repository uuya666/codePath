/** 仅允许站内相对路径，避免开放重定向。 */
export function safeRedirect(raw: unknown, fallback = '/learn'): string {
  if (typeof raw !== 'string') return fallback
  const path = raw.trim()
  if (!path.startsWith('/') || path.startsWith('//') || path.includes('://')) {
    return fallback
  }
  return path
}
