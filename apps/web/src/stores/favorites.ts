import { defineStore } from 'pinia'
import { ref } from 'vue'
import { http } from '../api/http'
import { loadFavoriteSlugs, saveFavoriteSlugs } from '../lib/favorites'
import { useAuthStore } from './auth'

function uniq(slugs: string[]): string[] {
  const seen = new Set<string>()
  const out: string[] = []
  for (const s of slugs) {
    const key = String(s || '').trim()
    if (!key || seen.has(key)) continue
    seen.add(key)
    out.push(key)
  }
  return out
}

export const useFavoritesStore = defineStore('favorites', () => {
  const slugs = ref<string[]>(loadFavoriteSlugs())
  const syncing = ref(false)

  function persist(next: string[]) {
    slugs.value = uniq(next)
    saveFavoriteSlugs(slugs.value)
  }

  function isFav(slug: string) {
    return slugs.value.includes(slug)
  }

  async function toggle(slug: string) {
    const auth = useAuthStore()
    const on = isFav(slug)
    const next = on ? slugs.value.filter((s) => s !== slug) : [...slugs.value, slug]
    persist(next)
    if (!auth.token) return
    try {
      if (on) await http.delete(`/favorites/courses/${encodeURIComponent(slug)}`)
      else await http.post(`/favorites/courses/${encodeURIComponent(slug)}`)
    } catch {
      /* 网络失败时本机状态已更新，下次 sync 再对齐 */
    }
  }

  /** 登录后：本机 ∪ 云端，写回两端 */
  async function syncWithCloud() {
    const auth = useAuthStore()
    if (!auth.token || syncing.value) return
    syncing.value = true
    try {
      const local = loadFavoriteSlugs()
      const { data } = await http.get<string[]>('/favorites/courses')
      const remote = Array.isArray(data) ? data : []
      const merged = uniq([...local, ...remote])
      const { data: saved } = await http.put<string[]>('/favorites/courses', { slugs: merged })
      persist(Array.isArray(saved) ? saved : merged)
    } catch {
      persist(loadFavoriteSlugs())
    } finally {
      syncing.value = false
    }
  }

  function hydrateLocal() {
    persist(loadFavoriteSlugs())
  }

  return { slugs, syncing, isFav, toggle, syncWithCloud, hydrateLocal, persist }
})
