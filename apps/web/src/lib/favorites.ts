const FAV_KEY = 'cp.home.favs'

export function loadFavoriteSlugs(): string[] {
  try {
    const raw = localStorage.getItem(FAV_KEY)
    const parsed = raw ? JSON.parse(raw) : []
    return Array.isArray(parsed) ? parsed.filter((item) => typeof item === 'string') : []
  } catch {
    return []
  }
}

export function saveFavoriteSlugs(slugs: string[]) {
  try {
    localStorage.setItem(FAV_KEY, JSON.stringify(slugs))
  } catch {
    /* 存储不可用时仅本次会话生效 */
  }
}
