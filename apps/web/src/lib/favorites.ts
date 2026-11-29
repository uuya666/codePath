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

export function isFavorite(slugs: string[], slug: string): boolean {
  return slugs.includes(slug)
}

/** 切换收藏；返回新数组（不可变，便于赋给 ref） */
export function toggleFavoriteSlug(slugs: string[], slug: string): string[] {
  const index = slugs.indexOf(slug)
  const next = index >= 0 ? slugs.filter((_, i) => i !== index) : [...slugs, slug]
  saveFavoriteSlugs(next)
  return next
}
