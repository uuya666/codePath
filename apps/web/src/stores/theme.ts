import { defineStore } from 'pinia'
import { computed, ref } from 'vue'

export type ThemeBase = 'light' | 'dark'
export type ThemePresetId = 'default' | 'forest' | 'sunset' | 'violet' | 'custom'
export type WallpaperId = 'none' | 'mist' | 'paper' | 'dusk' | 'aurora' | 'custom'

export type OfficialPreset = {
  id: Exclude<ThemePresetId, 'custom'>
  name: string
  desc: string
  brand: string
  brandInk: string
  brandSoftLight: string
  brandSoftDark: string
}

export type WallpaperPreset = {
  id: Exclude<WallpaperId, 'custom'>
  name: string
  desc: string
  /** 浅色主题使用的 CSS background-image；none 为空 */
  image: string
  /** 深色主题使用的版本。浅色壁纸直接套深色面板会变成一片灰雾，必须换深色底 */
  imageDark: string
  preview: string
  previewDark: string
}

const STORAGE_KEY = 'cp_theme_v2'
const LEGACY_KEY = 'cp_theme'
const WALLPAPER_DATA_KEY = 'cp_wallpaper_data'
const MAX_WALLPAPER_CHARS = 450_000

export const OFFICIAL_PRESETS: OfficialPreset[] = [
  {
    id: 'default',
    name: '码路蓝',
    desc: '默认官方主题',
    brand: '#1677ff',
    brandInk: '#0958d9',
    brandSoftLight: '#eef2fe',
    brandSoftDark: '#1a2740',
  },
  {
    id: 'forest',
    name: '青松',
    desc: '沉稳青绿',
    brand: '#1f8a5b',
    brandInk: '#146b45',
    brandSoftLight: '#e8f6ef',
    brandSoftDark: '#163028',
  },
  {
    id: 'sunset',
    name: '琥珀',
    desc: '暖色点缀',
    brand: '#c47a14',
    brandInk: '#9a5c0c',
    brandSoftLight: '#fdf4e7',
    brandSoftDark: '#2a2114',
  },
  {
    id: 'violet',
    name: '青莲',
    desc: '冷静紫调',
    brand: '#6b5fd8',
    brandInk: '#5246b8',
    brandSoftLight: '#f0eefc',
    brandSoftDark: '#221e38',
  },
]

/** 深色主题固定的强调色，与 main.css 里 html[data-theme="dark"] 的 --brand 保持一致 */
export const DARK_ACCENT = '#6b86f5'

export const WALLPAPER_PRESETS: WallpaperPreset[] = [
  {
    id: 'none',
    name: '无壁纸',
    desc: '纯色背景',
    image: '',
    imageDark: '',
    preview: 'linear-gradient(135deg, #fbfbfd, #eef1f6)',
    previewDark: 'linear-gradient(135deg, #0d1119, #05070d)',
  },
  {
    id: 'mist',
    name: '薄雾',
    desc: '冷色柔光',
    image:
      'radial-gradient(1200px 600px at 12% -10%, rgba(22,119,255,.18), transparent 55%), radial-gradient(900px 500px at 88% 0%, rgba(114,104,216,.14), transparent 50%), linear-gradient(165deg, #f7f9fc 0%, #eef3f9 48%, #f5f7fb 100%)',
    imageDark:
      'radial-gradient(1200px 600px at 12% -10%, rgba(96,120,220,.22), transparent 55%), radial-gradient(900px 500px at 88% 0%, rgba(120,104,200,.16), transparent 50%), linear-gradient(165deg, #070a12 0%, #080b14 48%, #05070d 100%)',
    preview:
      'radial-gradient(circle at 20% 20%, #c9dbff, transparent 45%), radial-gradient(circle at 80% 0%, #d9d4f5, #eef3f9 70%)',
    previewDark:
      'radial-gradient(circle at 20% 20%, #2b3a66, transparent 45%), radial-gradient(circle at 80% 0%, #2a2750, #080b14 70%)',
  },
  {
    id: 'paper',
    name: '宣纸',
    desc: '暖灰纸感',
    image:
      'radial-gradient(800px 480px at 80% 10%, rgba(196,122,20,.10), transparent 55%), linear-gradient(160deg, #fbf8f2 0%, #f3eee6 45%, #f7f4ee 100%)',
    imageDark:
      'radial-gradient(800px 480px at 80% 10%, rgba(196,122,20,.16), transparent 55%), linear-gradient(160deg, #0b0906 0%, #0a0805 45%, #070605 100%)',
    preview: 'linear-gradient(135deg, #fbf8f2, #efe6d8)',
    previewDark: 'linear-gradient(135deg, #191308, #0a0805)',
  },
  {
    id: 'dusk',
    name: '暮色',
    desc: '霞光渐层',
    image:
      'radial-gradient(1000px 560px at 15% 0%, rgba(210,140,120,.18), transparent 55%), radial-gradient(800px 480px at 90% 20%, rgba(160,170,220,.16), transparent 50%), linear-gradient(165deg, #fbf8f7 0%, #f4f0f3 50%, #f9f6f5 100%)',
    imageDark:
      'radial-gradient(1000px 560px at 15% 0%, rgba(59,139,255,.20), transparent 55%), radial-gradient(800px 480px at 90% 20%, rgba(232,142,171,.10), transparent 50%), linear-gradient(165deg, #0b0e15 0%, #0c1019 50%, #07090f 100%)',
    preview: 'linear-gradient(135deg, #f8ece7, #ece7f2)',
    previewDark: 'linear-gradient(135deg, #1a2233, #0a0d14)',
  },
  {
    id: 'aurora',
    name: '极光',
    desc: '青绿流光',
    image:
      'radial-gradient(900px 520px at 10% 0%, rgba(31,138,91,.20), transparent 55%), radial-gradient(780px 460px at 90% 10%, rgba(56,165,184,.16), transparent 50%), linear-gradient(160deg, #f4faf7 0%, #eaf5f2 42%, #f6f8fb 100%)',
    imageDark:
      'radial-gradient(900px 520px at 10% 0%, rgba(31,138,91,.24), transparent 55%), radial-gradient(780px 460px at 90% 10%, rgba(56,165,184,.18), transparent 50%), linear-gradient(160deg, #050c0b 0%, #060d0d 42%, #05070d 100%)',
    preview:
      'radial-gradient(circle at 20% 30%, #b7e4cf, transparent 40%), radial-gradient(circle at 80% 10%, #b6e3ea, #eaf5f2 70%)',
    previewDark:
      'radial-gradient(circle at 20% 30%, #17402f, transparent 40%), radial-gradient(circle at 80% 10%, #123a40, #060d0d 70%)',
  },
]

type StoredTheme = {
  base: ThemeBase
  followSystem: boolean
  preset: ThemePresetId
  customBrand: string
  wallpaper: WallpaperId
  wallpaperDim: number
  /** 深色主题卡片玻璃的不透明度（百分比整数，越大越实） */
  cardAlpha: number
  /** 深色主题窗口玻璃的不透明度（设置弹窗 / 认证卡） */
  windowAlpha: number
}

/** 卡片 / 窗口玻璃的默认不透明度，与 main.css 里 --glass-*-bg 的回落值一致 */
export const GLASS_ALPHA_DEFAULT = { card: 76, window: 88 } as const
export const GLASS_ALPHA_RANGE = {
  card: { min: 55, max: 95 },
  window: { min: 70, max: 100 },
} as const

function clampAlpha(n: unknown, fallback: number, min: number, max: number) {
  const v = typeof n === 'number' ? n : Number(n)
  if (!Number.isFinite(v)) return fallback
  return Math.max(min, Math.min(max, Math.round(v)))
}

function clampByte(n: number) {
  return Math.max(0, Math.min(255, Math.round(n)))
}

function hexToRgb(hex: string): [number, number, number] | null {
  const m = /^#?([0-9a-f]{6})$/i.exec(hex.trim())
  if (!m) return null
  const n = parseInt(m[1], 16)
  return [(n >> 16) & 255, (n >> 8) & 255, n & 255]
}

function rgbToHex(r: number, g: number, b: number) {
  return `#${[r, g, b].map((x) => clampByte(x).toString(16).padStart(2, '0')).join('')}`
}

function mix(a: [number, number, number], b: [number, number, number], t: number): [number, number, number] {
  return [
    a[0] + (b[0] - a[0]) * t,
    a[1] + (b[1] - a[1]) * t,
    a[2] + (b[2] - a[2]) * t,
  ]
}

function deriveBrandInk(hex: string) {
  const rgb = hexToRgb(hex)
  if (!rgb) return '#0958d9'
  return rgbToHex(...mix(rgb, [0, 0, 0], 0.28))
}

function deriveBrandSoft(hex: string, base: ThemeBase) {
  const rgb = hexToRgb(hex)
  if (!rgb) return base === 'dark' ? '#1a2740' : '#eef2fe'
  if (base === 'dark') return rgbToHex(...mix(rgb, [18, 20, 26], 0.82))
  return rgbToHex(...mix(rgb, [255, 255, 255], 0.88))
}

function normalizeHex(raw: string): string | null {
  const v = raw.trim()
  if (/^#[0-9a-fA-F]{6}$/.test(v)) return v.toLowerCase()
  if (/^[0-9a-fA-F]{6}$/.test(v)) return `#${v.toLowerCase()}`
  return null
}

function clampDim(n: unknown) {
  const v = typeof n === 'number' ? n : Number(n)
  if (!Number.isFinite(v)) return 58
  return Math.max(20, Math.min(88, Math.round(v)))
}

function isWallpaperId(v: unknown): v is WallpaperId {
  return v === 'none' || v === 'mist' || v === 'paper' || v === 'dusk' || v === 'aurora' || v === 'custom'
}

function readLegacyBase(): ThemeBase {
  const raw = localStorage.getItem(LEGACY_KEY)
  if (raw === 'dark' || raw === 'light') return raw
  if (window.matchMedia?.('(prefers-color-scheme: dark)').matches) return 'dark'
  return 'light'
}

function readCustomWallpaper(): string {
  try {
    return localStorage.getItem(WALLPAPER_DATA_KEY) || ''
  } catch {
    return ''
  }
}

function writeCustomWallpaper(dataUrl: string) {
  if (!dataUrl) {
    localStorage.removeItem(WALLPAPER_DATA_KEY)
    return
  }
  localStorage.setItem(WALLPAPER_DATA_KEY, dataUrl)
}

function systemBase(): ThemeBase {
  return window.matchMedia?.('(prefers-color-scheme: dark)').matches ? 'dark' : 'light'
}

function readStored(): StoredTheme & { customWallpaper: string } {
  const customWallpaper = readCustomWallpaper()
  try {
    const raw = localStorage.getItem(STORAGE_KEY)
    if (raw) {
      const parsed = JSON.parse(raw) as Partial<StoredTheme>
      const followSystem = Boolean(parsed.followSystem)
      const base = followSystem
        ? systemBase()
        : parsed.base === 'dark'
          ? 'dark'
          : 'light'
      const preset =
        parsed.preset === 'forest' ||
        parsed.preset === 'sunset' ||
        parsed.preset === 'violet' ||
        parsed.preset === 'custom' ||
        parsed.preset === 'default'
          ? parsed.preset
          : 'default'
      const customBrand = normalizeHex(parsed.customBrand || '') || '#1677ff'
      let wallpaper: WallpaperId = isWallpaperId(parsed.wallpaper) ? parsed.wallpaper : 'none'
      if (wallpaper === 'custom' && !customWallpaper) wallpaper = 'none'
      return {
        base,
        followSystem,
        preset,
        customBrand,
        wallpaper,
        wallpaperDim: clampDim(parsed.wallpaperDim),
        cardAlpha: clampAlpha(
          parsed.cardAlpha,
          GLASS_ALPHA_DEFAULT.card,
          GLASS_ALPHA_RANGE.card.min,
          GLASS_ALPHA_RANGE.card.max,
        ),
        windowAlpha: clampAlpha(
          parsed.windowAlpha,
          GLASS_ALPHA_DEFAULT.window,
          GLASS_ALPHA_RANGE.window.min,
          GLASS_ALPHA_RANGE.window.max,
        ),
        customWallpaper,
      }
    }
  } catch {
    /* ignore */
  }
  return {
    base: readLegacyBase(),
    followSystem: false,
    preset: 'default',
    customBrand: '#1677ff',
    wallpaper: 'none',
    wallpaperDim: 58,
    cardAlpha: GLASS_ALPHA_DEFAULT.card,
    windowAlpha: GLASS_ALPHA_DEFAULT.window,
    customWallpaper,
  }
}

function resolveWallpaperImage(wallpaper: WallpaperId, customWallpaper: string, base: ThemeBase) {
  if (wallpaper === 'custom') {
    if (!customWallpaper) return ''
    if (customWallpaper.startsWith('data:') || /^https?:\/\//i.test(customWallpaper)) {
      return `url("${customWallpaper.replace(/\\/g, '\\\\').replace(/"/g, '\\"')}")`
    }
    return ''
  }
  const preset = WALLPAPER_PRESETS.find((p) => p.id === wallpaper)
  if (!preset) return ''
  return base === 'dark' ? preset.imageDark : preset.image
}

function applyDom(state: StoredTheme & { customWallpaper: string }) {
  const root = document.documentElement
  root.dataset.theme = state.base
  root.style.colorScheme = state.base

  // 自定义强调色只作用于浅色主题：深色主题保持「深空靛蓝」官方配色，
  // 否则用户随手取的高饱和色会破坏深空底上的整套层次（见 README 壁纸/主题规范）。
  const customLightOnly = state.preset === 'custom' && state.base === 'dark'

  if (customLightOnly) {
    for (const token of ['--brand', '--brand-ink', '--brand-deep', '--brand-soft', '--focus-border', '--focus-ring']) {
      root.style.removeProperty(token)
    }
  } else {
    let brand = '#1677ff'
    let brandInk = '#0958d9'
    let brandSoft = state.base === 'dark' ? '#1a2740' : '#eef2fe'

    if (state.preset === 'custom') {
      brand = state.customBrand
      brandInk = deriveBrandInk(brand)
      brandSoft = deriveBrandSoft(brand, state.base)
    } else {
      const preset = OFFICIAL_PRESETS.find((p) => p.id === state.preset) || OFFICIAL_PRESETS[0]
      brand = preset.brand
      brandInk = preset.brandInk
      brandSoft = state.base === 'dark' ? preset.brandSoftDark : preset.brandSoftLight
    }

    const rgb = hexToRgb(brand) || [22, 119, 255]
    root.style.setProperty('--brand', brand)
    root.style.setProperty('--brand-ink', brandInk)
    root.style.setProperty('--brand-deep', brandInk)
    root.style.setProperty('--brand-soft', brandSoft)
    root.style.setProperty('--focus-border', state.base === 'dark' ? mixHex(brand, '#2c313c', 0.45) : mixHex(brand, '#ffffff', 0.55))
    root.style.setProperty(
      '--focus-ring',
      `rgba(${rgb[0]}, ${rgb[1]}, ${rgb[2]}, ${state.base === 'dark' ? 0.22 : 0.12})`,
    )
  }

  // 深色玻璃透明度：卡片 / 窗口两档可调。CSS 侧把这两个值当 rgba() 的 alpha 用，
  // 壁纸档沿用原有的「比无壁纸高 8 个百分点」补偿，避免照片高频明暗把字吃掉。
  root.style.setProperty('--glass-card-alpha', String(state.cardAlpha / 100))
  root.style.setProperty('--glass-card-alpha-wall', String(Math.min(1, (state.cardAlpha + 8) / 100)))
  root.style.setProperty('--glass-window-alpha', String(state.windowAlpha / 100))

  const image = resolveWallpaperImage(state.wallpaper, state.customWallpaper, state.base)
  const enabled = Boolean(image) && state.wallpaper !== 'none'
  root.dataset.wallpaper = enabled ? '1' : '0'
  root.style.setProperty('--wallpaper-image', image || 'none')
  // 自定义图片明度不可控，深色主题下把遮罩抬到至少 78%，避免整页被照成灰底
  const dim =
    state.base === 'dark' && state.wallpaper === 'custom'
      ? Math.max(state.wallpaperDim, 78)
      : state.wallpaperDim
  root.style.setProperty('--wallpaper-dim', `${dim}%`)
}

function mixHex(a: string, b: string, t: number) {
  const ra = hexToRgb(a)
  const rb = hexToRgb(b)
  if (!ra || !rb) return a
  return rgbToHex(...mix(ra, rb, t))
}

/** 压缩图片为 JPEG data URL，控制体积以免撑爆 localStorage */
export function compressImageFile(file: File, maxEdge = 1600, quality = 0.72): Promise<string> {
  return new Promise((resolve, reject) => {
    if (!file.type.startsWith('image/')) {
      reject(new Error('请选择图片文件'))
      return
    }
    const url = URL.createObjectURL(file)
    const img = new Image()
    img.onload = () => {
      URL.revokeObjectURL(url)
      const scale = Math.min(1, maxEdge / Math.max(img.width, img.height))
      const w = Math.max(1, Math.round(img.width * scale))
      const h = Math.max(1, Math.round(img.height * scale))
      const canvas = document.createElement('canvas')
      canvas.width = w
      canvas.height = h
      const ctx = canvas.getContext('2d')
      if (!ctx) {
        reject(new Error('无法处理图片'))
        return
      }
      ctx.drawImage(img, 0, 0, w, h)
      const dataUrl = canvas.toDataURL('image/jpeg', quality)
      if (dataUrl.length > MAX_WALLPAPER_CHARS) {
        reject(new Error('图片过大，请换一张更小的图或使用图片链接'))
        return
      }
      resolve(dataUrl)
    }
    img.onerror = () => {
      URL.revokeObjectURL(url)
      reject(new Error('图片读取失败'))
    }
    img.src = url
  })
}

export const useThemeStore = defineStore('theme', () => {
  const stored = readStored()
  const base = ref<ThemeBase>(stored.base)
  const followSystem = ref(stored.followSystem)
  const preset = ref<ThemePresetId>(stored.preset)
  const customBrand = ref(stored.customBrand)
  const wallpaper = ref<WallpaperId>(stored.wallpaper)
  const wallpaperDim = ref(stored.wallpaperDim)
  const cardAlpha = ref(stored.cardAlpha)
  const windowAlpha = ref(stored.windowAlpha)
  const customWallpaper = ref(stored.customWallpaper)
  const pickerOpen = ref(false)

  let mediaQuery: MediaQueryList | null = null
  let mediaHandler: ((e: MediaQueryListEvent) => void) | null = null

  applyDom({
    base: base.value,
    followSystem: followSystem.value,
    preset: preset.value,
    customBrand: customBrand.value,
    wallpaper: wallpaper.value,
    wallpaperDim: wallpaperDim.value,
    cardAlpha: cardAlpha.value,
    windowAlpha: windowAlpha.value,
    customWallpaper: customWallpaper.value,
  })

  const isDark = computed(() => base.value === 'dark')
  const label = computed(() => '主题设置')
  const activeOfficial = computed(() =>
    preset.value === 'custom' ? null : OFFICIAL_PRESETS.find((p) => p.id === preset.value) || OFFICIAL_PRESETS[0],
  )
  const hasWallpaper = computed(() => wallpaper.value !== 'none')
  const appearanceMode = computed<'light' | 'dark' | 'system'>(() =>
    followSystem.value ? 'system' : base.value,
  )

  function snapshot() {
    return {
      base: base.value,
      followSystem: followSystem.value,
      preset: preset.value,
      customBrand: customBrand.value,
      wallpaper: wallpaper.value,
      wallpaperDim: wallpaperDim.value,
      cardAlpha: cardAlpha.value,
      windowAlpha: windowAlpha.value,
      customWallpaper: customWallpaper.value,
    }
  }

  function persist() {
    const payload: StoredTheme = {
      base: base.value,
      followSystem: followSystem.value,
      preset: preset.value,
      customBrand: customBrand.value,
      wallpaper: wallpaper.value,
      wallpaperDim: wallpaperDim.value,
      cardAlpha: cardAlpha.value,
      windowAlpha: windowAlpha.value,
    }
    localStorage.setItem(STORAGE_KEY, JSON.stringify(payload))
    localStorage.setItem(LEGACY_KEY, base.value)
    applyDom(snapshot())
  }

  function detachSystemListener() {
    if (mediaQuery && mediaHandler) {
      mediaQuery.removeEventListener('change', mediaHandler)
    }
    mediaQuery = null
    mediaHandler = null
  }

  function attachSystemListener() {
    detachSystemListener()
    if (!followSystem.value || !window.matchMedia) return
    mediaQuery = window.matchMedia('(prefers-color-scheme: dark)')
    mediaHandler = (e: MediaQueryListEvent) => {
      base.value = e.matches ? 'dark' : 'light'
      persist()
    }
    mediaQuery.addEventListener('change', mediaHandler)
  }

  function setBase(next: ThemeBase) {
    followSystem.value = false
    base.value = next
    detachSystemListener()
    persist()
  }

  function setFollowSystem(on: boolean) {
    followSystem.value = on
    if (on) {
      base.value = systemBase()
      attachSystemListener()
    } else {
      detachSystemListener()
    }
    persist()
  }

  function setAppearance(mode: 'light' | 'dark' | 'system') {
    if (mode === 'system') {
      setFollowSystem(true)
      return
    }
    setBase(mode)
  }

  function setOfficial(id: Exclude<ThemePresetId, 'custom'>) {
    preset.value = id
    persist()
  }

  function setCustomBrand(hex: string) {
    const normalized = normalizeHex(hex)
    if (!normalized) return false
    customBrand.value = normalized
    preset.value = 'custom'
    persist()
    return true
  }

  function useCustomMode() {
    preset.value = 'custom'
    persist()
  }

  function setWallpaper(id: WallpaperId) {
    if (id === 'custom' && !customWallpaper.value) return false
    wallpaper.value = id
    persist()
    return true
  }

  function setWallpaperDim(dim: number) {
    wallpaperDim.value = clampDim(dim)
    persist()
  }

  function setCardAlpha(v: number) {
    const { min, max } = GLASS_ALPHA_RANGE.card
    cardAlpha.value = clampAlpha(v, GLASS_ALPHA_DEFAULT.card, min, max)
    persist()
  }

  function setWindowAlpha(v: number) {
    const { min, max } = GLASS_ALPHA_RANGE.window
    windowAlpha.value = clampAlpha(v, GLASS_ALPHA_DEFAULT.window, min, max)
    persist()
  }

  function resetGlassAlpha() {
    cardAlpha.value = GLASS_ALPHA_DEFAULT.card
    windowAlpha.value = GLASS_ALPHA_DEFAULT.window
    persist()
  }

  function setCustomWallpaperUrl(url: string) {
    const v = url.trim()
    if (!v) return false
    if (!/^https?:\/\//i.test(v) && !v.startsWith('data:image/')) return false
    if (v.length > MAX_WALLPAPER_CHARS) return false
    try {
      writeCustomWallpaper(v)
    } catch {
      return false
    }
    customWallpaper.value = v
    wallpaper.value = 'custom'
    persist()
    return true
  }

  async function setCustomWallpaperFile(file: File) {
    const dataUrl = await compressImageFile(file)
    try {
      writeCustomWallpaper(dataUrl)
    } catch {
      throw new Error('本地存储空间不足，请改用更小的图片或图片链接')
    }
    customWallpaper.value = dataUrl
    wallpaper.value = 'custom'
    persist()
  }

  function clearWallpaper() {
    wallpaper.value = 'none'
    customWallpaper.value = ''
    try {
      writeCustomWallpaper('')
    } catch {
      /* ignore */
    }
    persist()
  }

  function reset() {
    followSystem.value = false
    detachSystemListener()
    base.value = 'light'
    preset.value = 'default'
    customBrand.value = '#1677ff'
    wallpaper.value = 'none'
    wallpaperDim.value = 58
    cardAlpha.value = GLASS_ALPHA_DEFAULT.card
    windowAlpha.value = GLASS_ALPHA_DEFAULT.window
    customWallpaper.value = ''
    try {
      writeCustomWallpaper('')
    } catch {
      /* ignore */
    }
    persist()
  }

  function openPicker() {
    // 主题已并入设置弹窗
    void import('./settings').then(({ useSettingsStore }) => {
      useSettingsStore().openPicker('theme')
    })
  }

  function closePicker() {
    pickerOpen.value = false
  }

  function toggle() {
    setBase(isDark.value ? 'light' : 'dark')
  }

  function setTheme(next: ThemeBase) {
    setBase(next)
  }

  if (followSystem.value) attachSystemListener()

  return {
    base,
    followSystem,
    preset,
    customBrand,
    wallpaper,
    wallpaperDim,
    cardAlpha,
    windowAlpha,
    customWallpaper,
    pickerOpen,
    isDark,
    label,
    activeOfficial,
    hasWallpaper,
    appearanceMode,
    setBase,
    setFollowSystem,
    setAppearance,
    setOfficial,
    setCustomBrand,
    useCustomMode,
    setWallpaper,
    setWallpaperDim,
    setCardAlpha,
    setWindowAlpha,
    resetGlassAlpha,
    setCustomWallpaperUrl,
    setCustomWallpaperFile,
    clearWallpaper,
    reset,
    openPicker,
    closePicker,
    toggle,
    setTheme,
  }
})
