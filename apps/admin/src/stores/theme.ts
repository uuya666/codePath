import { defineStore } from 'pinia'
import { computed, ref } from 'vue'

export type ThemeMode = 'light' | 'dark'

/** 与 Web 共用，便于同浏览器偏好一致 */
const STORAGE_KEY = 'cp_theme'

function readStored(): ThemeMode {
  const raw = localStorage.getItem(STORAGE_KEY)
  if (raw === 'dark' || raw === 'light') return raw
  if (window.matchMedia?.('(prefers-color-scheme: dark)').matches) return 'dark'
  return 'light'
}

function applyDom(mode: ThemeMode) {
  document.documentElement.dataset.theme = mode
  document.documentElement.style.colorScheme = mode
}

export const useThemeStore = defineStore('theme', () => {
  const mode = ref<ThemeMode>(readStored())
  applyDom(mode.value)

  const isDark = computed(() => mode.value === 'dark')
  const label = computed(() => (isDark.value ? '切换到浅色' : '切换到深色'))

  function setTheme(next: ThemeMode) {
    mode.value = next
    localStorage.setItem(STORAGE_KEY, next)
    applyDom(next)
  }

  function toggle() {
    setTheme(isDark.value ? 'light' : 'dark')
  }

  return { mode, isDark, label, setTheme, toggle }
})
