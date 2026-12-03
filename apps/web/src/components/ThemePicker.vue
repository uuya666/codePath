<template>
  <div class="tp-embed">
          <div class="tp-body">
            <!-- 外观 -->
            <section id="sp-pane-look" v-show="tab === 'look'" class="tp-pane" role="tabpanel" aria-labelledby="sp-nav-look" aria-describedby="sp-head-desc">
              <div class="tp-label">明暗模式</div>
              <div class="mode-seg" role="group" aria-label="明暗模式">
                <button
                  type="button"
                  :class="{ on: theme.appearanceMode === 'light' }"
                  @click="theme.setAppearance('light')"
                >
                  <AppIcon name="sun" :size="14" />
                  浅色
                </button>
                <button
                  type="button"
                  :class="{ on: theme.appearanceMode === 'dark' }"
                  @click="theme.setAppearance('dark')"
                >
                  <AppIcon name="moon" :size="14" />
                  深色
                </button>
                <button
                  type="button"
                  :class="{ on: theme.appearanceMode === 'system' }"
                  @click="theme.setAppearance('system')"
                >
                  <AppIcon name="monitor" :size="14" />
                  系统
                </button>
              </div>

              <div class="tp-label tp-label--gap">官方主题</div>
              <div class="preset-grid">
                <button
                  v-for="p in OFFICIAL_PRESETS"
                  :key="p.id"
                  type="button"
                  class="preset"
                  :class="{ on: theme.preset === p.id }"
                  @click="theme.setOfficial(p.id)"
                >
                  <span class="preset-card" :style="presetCardStyle(p)" aria-hidden="true">
                    <span class="preset-card__bar" :style="{ background: p.brand }" />
                    <span class="preset-card__dots">
                      <i :style="{ background: p.brand }" />
                      <i />
                      <i />
                    </span>
                  </span>
                  <span class="preset-meta">
                    <b>{{ p.name }}</b>
                    <i>{{ p.desc }}</i>
                  </span>
                  <span v-if="theme.preset === p.id" class="preset-check" aria-hidden="true">
                    <AppIcon name="check" :size="12" />
                  </span>
                </button>
              </div>

              <div class="tp-label tp-label--gap">深色玻璃透明度</div>
              <p class="hint">
                仅深色主题生效：数值越低，星场与壁纸透得越多。默认卡片 {{ GLASS_ALPHA_DEFAULT.card }}% / 窗口
                {{ GLASS_ALPHA_DEFAULT.window }}%，下限按正文对比度 4.5:1 锁定。
              </p>
              <div class="dim-row">
                <label class="dim-field">
                  <span>卡片 <em>{{ theme.cardAlpha }}%</em></span>
                  <input
                    type="range"
                    :min="GLASS_ALPHA_RANGE.card.min"
                    :max="GLASS_ALPHA_RANGE.card.max"
                    step="1"
                    :value="theme.cardAlpha"
                    :disabled="!theme.isDark"
                    aria-label="深色主题卡片不透明度"
                    @input="onCardAlphaInput"
                  />
                </label>
                <label class="dim-field">
                  <span>窗口 <em>{{ theme.windowAlpha }}%</em></span>
                  <input
                    type="range"
                    :min="GLASS_ALPHA_RANGE.window.min"
                    :max="GLASS_ALPHA_RANGE.window.max"
                    step="1"
                    :value="theme.windowAlpha"
                    :disabled="!theme.isDark"
                    aria-label="深色主题窗口不透明度"
                    @input="onWindowAlphaInput"
                  />
                </label>
              </div>
            </section>

            <!-- 色彩 -->
            <section id="sp-pane-color" v-show="tab === 'color'" class="tp-pane" role="tabpanel" aria-labelledby="sp-nav-color" aria-describedby="sp-head-desc">
              <div class="tp-label">自定义强调色</div>
              <p class="hint">
                {{ colorLocked
                  ? '自定义强调色只作用于浅色主题；深色主题固定使用「深空靛蓝」，以保证深空底上的层次。'
                  : '仅覆盖浅色主题的品牌色；深色主题使用固定的深空靛蓝。取色后即时应用。' }}
              </p>

              <div v-if="colorLocked" class="notice notice--info tp-note">
                <div class="row">
                  <span>当前是深色主题，自定义强调色暂不可编辑。</span>
                  <button class="btn ghost sm" type="button" @click="theme.setAppearance('light')">
                    切到浅色主题
                  </button>
                </div>
              </div>

              <div class="color-hero" :style="{ '--swatch': previewBrand }">
                <div class="color-hero__swatch" :style="{ background: previewBrand }" />
                <div class="color-hero__meta">
                  <b>{{ colorLocked ? '深色主题 · 固定强调色' : theme.preset === 'custom' ? '自定义主题' : '预览中' }}</b>
                  <code>{{ previewBrand }}</code>
                  <i v-if="colorLocked" class="color-hero__saved">浅色已保存：{{ theme.customBrand }}</i>
                </div>
              </div>

              <div class="custom-row">
                <label class="color-field">
                  <span>取色</span>
                  <input
                    class="color-input"
                    type="color"
                    :value="draftBrand"
                    :disabled="colorLocked"
                    @input="onColorInput"
                  />
                </label>
                <label class="hex-field">
                  <span>色值</span>
                  <input
                    class="input"
                    v-model="draftBrand"
                    maxlength="7"
                    placeholder="#1677ff"
                    spellcheck="false"
                    :disabled="colorLocked"
                    @input="onHexInput"
                    @keyup.enter="applyCustom"
                    @blur="applyCustom"
                  />
                </label>
                <button class="btn" type="button" :disabled="colorLocked || !canApply" @click="applyCustom">
                  应用
                </button>
              </div>
              <p v-if="customError" class="notice notice--err custom-err">{{ customError }}</p>

              <div class="preview">
                <span
                  class="preview-chip"
                  :style="{ background: previewSoft, color: previewInk, borderColor: previewBrand }"
                >标签</span>
                <button class="preview-btn" type="button" :style="{ background: previewBrand }" tabindex="-1">
                  主按钮
                </button>
                <span class="preview-link" :style="{ color: previewInk }">链接文字</span>
                <span class="preview-dot" :style="{ background: previewBrand }" aria-hidden="true" />
              </div>

              <div class="quick-colors" role="group" aria-label="常用色">
                <button
                  v-for="c in QUICK_COLORS"
                  :key="c"
                  type="button"
                  class="quick"
                  :class="{ on: previewBrand === c }"
                  :style="{ background: c }"
                  :title="c"
                  :aria-label="c"
                  :disabled="colorLocked"
                  @click="pickQuick(c)"
                />
              </div>
            </section>

            <!-- 壁纸 -->
            <section id="sp-pane-wall" v-show="tab === 'wall'" class="tp-pane" role="tabpanel" aria-labelledby="sp-nav-wall" aria-describedby="sp-head-desc">
              <div class="tp-label">
                选择壁纸
                <span class="tp-label__tag">{{ wallpaperLabel }}</span>
              </div>
              <div class="wall-grid">
                <button
                  v-for="w in WALLPAPER_PRESETS"
                  :key="w.id"
                  type="button"
                  class="wall"
                  :class="{ on: theme.wallpaper === w.id }"
                  @click="pickWallpaper(w.id)"
                >
                  <span
                    class="wall-preview"
                    :style="{ backgroundImage: theme.base === 'dark' ? w.previewDark : w.preview }"
                    aria-hidden="true"
                  >
                    <span v-if="theme.wallpaper === w.id" class="wall-on">
                      <AppIcon name="check" :size="12" />
                    </span>
                  </span>
                  <span class="wall-meta">
                    <b>{{ w.name }}</b>
                    <i>{{ w.desc }}</i>
                  </span>
                </button>
                <button
                  type="button"
                  class="wall"
                  :class="{ on: theme.wallpaper === 'custom' }"
                  @click="focusCustomWallpaper"
                >
                  <span
                    class="wall-preview wall-preview--custom"
                    :style="customPreviewStyle"
                    aria-hidden="true"
                  >
                    <span v-if="theme.wallpaper === 'custom'" class="wall-on">
                      <AppIcon name="check" :size="12" />
                    </span>
                    <span v-else-if="!theme.customWallpaper" class="wall-plus">+</span>
                  </span>
                  <span class="wall-meta">
                    <b>自定义</b>
                    <i>{{ theme.customWallpaper ? '已设置图片' : '上传或粘贴链接' }}</i>
                  </span>
                </button>
              </div>

              <div class="dim-row">
                <label class="dim-field">
                  <span>遮罩强度 <em>{{ theme.wallpaperDim }}%</em></span>
                  <input
                    type="range"
                    min="20"
                    max="88"
                    step="1"
                    :value="theme.wallpaperDim"
                    :disabled="theme.wallpaper === 'none'"
                    @input="onDimInput"
                  />
                </label>
                <button
                  class="btn ghost sm"
                  type="button"
                  :disabled="theme.wallpaper === 'none' && !theme.customWallpaper"
                  @click="clearWallpaper"
                >清除</button>
              </div>

              <div class="wall-custom">
                <label class="hex-field grow">
                  <span>图片链接</span>
                  <input
                    ref="wallpaperUrlInput"
                    class="input"
                    v-model="draftWallpaperUrl"
                    placeholder="https://… 或先上传本地图片"
                    spellcheck="false"
                    @keyup.enter="applyWallpaperUrl"
                  />
                </label>
                <button class="btn ghost" type="button" :disabled="wallpaperBusy" @click="applyWallpaperUrl">
                  应用链接
                </button>
                <label class="btn ghost file-btn">
                  {{ wallpaperBusy ? '处理中…' : '上传图片' }}
                  <input
                    type="file"
                    accept="image/*"
                    hidden
                    :disabled="wallpaperBusy"
                    @change="onWallpaperFile"
                  />
                </label>
              </div>
              <p v-if="wallpaperError" class="notice notice--err custom-err">{{ wallpaperError }}</p>
              <p class="hint wall-hint">本地图片会压缩后保存在本机；过大时请改用外链。</p>
            </section>
          </div>
  </div>
</template>

<script setup lang="ts">
import { computed, nextTick, onUnmounted, ref, watch } from 'vue'
import AppIcon from './AppIcon.vue'
import {
  DARK_ACCENT,
  GLASS_ALPHA_DEFAULT,
  GLASS_ALPHA_RANGE,
  OFFICIAL_PRESETS,
  WALLPAPER_PRESETS,
  useThemeStore,
  type OfficialPreset,
  type WallpaperId,
} from '../stores/theme'

const props = withDefaults(defineProps<{ active?: boolean }>(), { active: true })

/** 分页由外层的侧边导航统一持有，这里只负责渲染对应面板 */
const tab = defineModel<'look' | 'color' | 'wall'>('tab', { default: 'look' })

const QUICK_COLORS = [
  '#1677ff',
  '#1f8a5b',
  '#c47a14',
  '#6b5fd8',
  '#e2668f',
  '#38a5b8',
  '#0d1017',
  '#c0392f',
] as const

const theme = useThemeStore()
const wallpaperUrlInput = ref<HTMLInputElement | null>(null)
const draftBrand = ref(theme.customBrand)
const draftWallpaperUrl = ref(
  theme.customWallpaper.startsWith('http') ? theme.customWallpaper : '',
)
const customError = ref('')
const wallpaperError = ref('')
const wallpaperBusy = ref(false)
let brandTimer: ReturnType<typeof setTimeout> | null = null

function syncDrafts() {
  draftBrand.value = theme.customBrand
  draftWallpaperUrl.value = theme.customWallpaper.startsWith('http') ? theme.customWallpaper : ''
  customError.value = ''
  wallpaperError.value = ''
}

const canApply = computed(() => /^#?[0-9a-fA-F]{6}$/.test(draftBrand.value.trim()))

/** 自定义强调色只允许在浅色主题下编辑（深色固定深空靛蓝） */
const colorLocked = computed(() => theme.base === 'dark')

const wallpaperLabel = computed(() => {
  if (theme.wallpaper === 'none') return '未启用'
  if (theme.wallpaper === 'custom') return '自定义'
  return WALLPAPER_PRESETS.find((w) => w.id === theme.wallpaper)?.name || '已启用'
})

const customPreviewStyle = computed(() => {
  const src = theme.customWallpaper
  // 占位缩略图也要跟主题走，深色下不能留一块白
  const empty =
    theme.base === 'dark'
      ? { backgroundImage: 'linear-gradient(135deg, #0f141c, #171e29)' }
      : { backgroundImage: 'linear-gradient(135deg, #e8eaf0, #f6f7fa)' }
  if (!src) return empty
  if (src.startsWith('data:') || /^https?:\/\//i.test(src)) {
    return { backgroundImage: `url("${src.replace(/"/g, '\\"')}")` }
  }
  return empty
})

const previewBrand = computed(() => {
  // 深色主题下自定义色不生效，预览必须展示真实生效的深空靛蓝
  if (colorLocked.value) return DARK_ACCENT
  const v = draftBrand.value.trim()
  if (/^#[0-9a-fA-F]{6}$/.test(v)) return v.toLowerCase()
  if (/^[0-9a-fA-F]{6}$/.test(v)) return `#${v.toLowerCase()}`
  return theme.customBrand
})

const previewInk = computed(() => mixToward(previewBrand.value, '#000000', 0.28))
const previewSoft = computed(() =>
  mixToward(previewBrand.value, theme.base === 'dark' ? '#0a0e16' : '#ffffff', theme.base === 'dark' ? 0.82 : 0.88),
)

function presetCardStyle(p: OfficialPreset) {
  const soft = theme.base === 'dark' ? p.brandSoftDark : p.brandSoftLight
  const tip = theme.base === 'dark' ? '#151821' : '#ffffff'
  return {
    background: `linear-gradient(145deg, ${soft} 0%, ${tip} 100%)`,
  }
}

function mixToward(hex: string, toward: string, t: number) {
  const a = parseHex(hex)
  const b = parseHex(toward)
  if (!a || !b) return hex
  const m = a.map((x, i) => Math.round(x + (b[i] - x) * t))
  return `#${m.map((x) => x.toString(16).padStart(2, '0')).join('')}`
}

function parseHex(hex: string): number[] | null {
  const m = /^#?([0-9a-f]{6})$/i.exec(hex.trim())
  if (!m) return null
  const n = parseInt(m[1], 16)
  return [(n >> 16) & 255, (n >> 8) & 255, n & 255]
}

function scheduleBrandApply() {
  if (colorLocked.value) return
  if (brandTimer) clearTimeout(brandTimer)
  brandTimer = setTimeout(() => {
    brandTimer = null
    if (!canApply.value) return
    customError.value = ''
    theme.setCustomBrand(draftBrand.value)
    draftBrand.value = theme.customBrand
  }, 180)
}

function onColorInput(e: Event) {
  draftBrand.value = (e.target as HTMLInputElement).value
  customError.value = ''
  scheduleBrandApply()
}

function onHexInput() {
  customError.value = ''
  if (canApply.value) scheduleBrandApply()
}

function applyCustom() {
  customError.value = ''
  if (colorLocked.value) return
  if (!theme.setCustomBrand(draftBrand.value)) {
    customError.value = '请输入有效的 6 位十六进制色值，如 #1677ff'
    return
  }
  draftBrand.value = theme.customBrand
}

function pickQuick(hex: string) {
  if (colorLocked.value) return
  draftBrand.value = hex
  customError.value = ''
  theme.setCustomBrand(hex)
}

function pickWallpaper(id: Exclude<WallpaperId, 'custom'>) {
  wallpaperError.value = ''
  theme.setWallpaper(id)
}

function focusCustomWallpaper() {
  wallpaperError.value = ''
  if (theme.customWallpaper) {
    theme.setWallpaper('custom')
  }
  tab.value = 'wall'
  void nextTick(() => wallpaperUrlInput.value?.focus())
}

function onDimInput(e: Event) {
  theme.setWallpaperDim(Number((e.target as HTMLInputElement).value))
}

function onCardAlphaInput(e: Event) {
  theme.setCardAlpha(Number((e.target as HTMLInputElement).value))
}

function onWindowAlphaInput(e: Event) {
  theme.setWindowAlpha(Number((e.target as HTMLInputElement).value))
}

function clearWallpaper() {
  wallpaperError.value = ''
  draftWallpaperUrl.value = ''
  theme.clearWallpaper()
}

function applyWallpaperUrl() {
  wallpaperError.value = ''
  const ok = theme.setCustomWallpaperUrl(draftWallpaperUrl.value)
  if (!ok) {
    wallpaperError.value = '请输入有效的 http(s) 图片链接'
    return
  }
}

async function onWallpaperFile(e: Event) {
  const input = e.target as HTMLInputElement
  const file = input.files?.[0]
  input.value = ''
  if (!file) return
  wallpaperBusy.value = true
  wallpaperError.value = ''
  try {
    await theme.setCustomWallpaperFile(file)
    draftWallpaperUrl.value = ''
  } catch (err: any) {
    wallpaperError.value = err?.message || '壁纸设置失败'
  } finally {
    wallpaperBusy.value = false
  }
}

function onReset() {
  theme.reset()
  draftBrand.value = theme.customBrand
  draftWallpaperUrl.value = ''
  customError.value = ''
  wallpaperError.value = ''
}

/** 外层弹窗的「恢复默认」按钮通过 ref 调用 */
defineExpose({ reset: onReset })

watch(
  () => props.active,
  (on) => {
    if (on) syncDrafts()
  },
  { immediate: true },
)

watch(
  () => theme.customBrand,
  (v) => {
    if (theme.preset === 'custom') draftBrand.value = v
  },
)

onUnmounted(() => {
  if (brandTimer) clearTimeout(brandTimer)
})
</script>

<style scoped>
/* 面板由外层设置弹窗的侧边导航切换，这里不再自带页签与滚动容器 */
.tp-embed { display: block; }

.tp-body { display: block; }
.tp-pane { min-height: 0; }
.tp-label {
  display: flex;
  align-items: center;
  justify-content: space-between;
  gap: 8px;
  margin: 0 0 10px;
  font-size: 12px;
  font-weight: 700;
  letter-spacing: 0.02em;
  color: var(--ink2);
  text-transform: none;
}
.tp-label--gap { margin-top: 18px; }
.tp-label__tag {
  font-weight: 600;
  color: var(--muted);
  font-size: 11.5px;
}
.hint {
  margin: -2px 0 12px;
  font-size: 12.5px;
  color: var(--muted);
  line-height: 1.55;
}

.mode-seg {
  display: grid;
  grid-template-columns: repeat(3, 1fr);
  gap: 2px;
  padding: 3px;
  border: 1px solid var(--line);
  border-radius: 11px;
  background: var(--surface-input);
}
.mode-seg button {
  appearance: none;
  border: 0;
  background: transparent;
  color: var(--muted);
  font-size: 12.5px;
  font-weight: 650;
  height: 34px;
  border-radius: 8px;
  cursor: pointer;
  display: inline-flex;
  align-items: center;
  justify-content: center;
  gap: 6px;
  transition: background 160ms var(--ease), color 160ms var(--ease), box-shadow 160ms var(--ease);
}
.mode-seg button.on {
  background: var(--panel);
  color: var(--ink);
  box-shadow: var(--shadow-sm);
}

.preset-grid {
  display: grid;
  grid-template-columns: repeat(2, minmax(0, 1fr));
  gap: 8px;
}
.preset {
  appearance: none;
  position: relative;
  display: grid;
  gap: 8px;
  width: 100%;
  text-align: left;
  border: 1px solid var(--line);
  border-radius: 12px;
  background: var(--surface-muted, var(--panel));
  padding: 8px;
  cursor: pointer;
  color: inherit;
  transition: border-color 160ms var(--ease), background 160ms var(--ease), transform 160ms var(--ease);
}
.preset:hover {
  border-color: var(--link-hover-border);
  background: var(--ghost-hover);
  transform: translateY(-1px);
}
.preset.on {
  border-color: color-mix(in srgb, var(--brand) 45%, var(--line));
  background: color-mix(in srgb, var(--brand) 7%, var(--panel));
}
.preset-card {
  height: 52px;
  border-radius: 9px;
  position: relative;
  overflow: hidden;
  border: 1px solid color-mix(in srgb, var(--line) 70%, transparent);
}
.preset-card__bar {
  position: absolute;
  left: 10px;
  bottom: 10px;
  width: 36%;
  height: 8px;
  border-radius: 999px;
  opacity: 0.95;
}
.preset-card__dots {
  position: absolute;
  right: 10px;
  top: 10px;
  display: flex;
  gap: 4px;
}
.preset-card__dots i {
  width: 7px;
  height: 7px;
  border-radius: 50%;
  background: color-mix(in srgb, var(--ink) 12%, transparent);
  display: block;
}
.preset-meta {
  display: grid;
  gap: 1px;
  padding: 0 2px 2px;
  min-width: 0;
}
.preset-meta b {
  font-size: 12.8px;
  font-weight: 700;
  color: var(--ink);
}
.preset-meta i {
  font-style: normal;
  font-size: 11.5px;
  color: var(--muted);
}
.preset-check {
  position: absolute;
  top: 14px;
  right: 14px;
  width: 20px;
  height: 20px;
  border-radius: 999px;
  display: grid;
  place-items: center;
  color: #fff;
  background: var(--brand);
  box-shadow: 0 2px 6px color-mix(in srgb, var(--brand) 40%, transparent);
}

.color-hero {
  display: flex;
  align-items: center;
  gap: 12px;
  padding: 12px;
  margin-bottom: 12px;
  border-radius: 12px;
  border: 1px solid color-mix(in srgb, var(--swatch) 28%, var(--line));
  background:
    radial-gradient(120px 60px at 0% 0%, color-mix(in srgb, var(--swatch) 18%, transparent), transparent 70%),
    var(--surface-soft);
}
.color-hero__swatch {
  width: 44px;
  height: 44px;
  border-radius: 12px;
  flex: none;
  box-shadow:
    inset 0 0 0 1px rgba(16, 20, 30, 0.08),
    0 8px 16px -10px color-mix(in srgb, var(--swatch) 70%, transparent);
}
.color-hero__meta {
  display: grid;
  gap: 2px;
  min-width: 0;
}
.color-hero__meta b {
  font-size: 13.5px;
  font-weight: 700;
  color: var(--ink);
}
.color-hero__meta code {
  font-family: var(--font-mono);
  font-size: 12px;
  color: var(--muted);
}

.custom-row {
  display: grid;
  grid-template-columns: auto minmax(0, 1fr) auto;
  gap: 10px;
  align-items: end;
}
.color-field,
.hex-field {
  display: grid;
  gap: 6px;
}
.color-field > span,
.hex-field > span {
  font-size: 12px;
  font-weight: 600;
  color: var(--ink2);
}
.color-input {
  width: 48px;
  height: 36px;
  padding: 0;
  border: 1px solid var(--line);
  border-radius: var(--radius-sm);
  background: var(--panel);
  cursor: pointer;
}
.custom-err { margin-top: 10px; }

.preview {
  display: flex;
  flex-wrap: wrap;
  align-items: center;
  gap: 10px;
  margin-top: 14px;
  padding: 12px;
  border: 1px dashed var(--line);
  border-radius: 12px;
  background: var(--surface-soft);
}
.preview-chip {
  display: inline-flex;
  align-items: center;
  height: 26px;
  padding: 0 10px;
  border-radius: 999px;
  border: 1px solid;
  font-size: 12px;
  font-weight: 600;
}
.preview-btn {
  appearance: none;
  border: 0;
  color: #fff;
  border-radius: var(--radius-sm);
  height: 32px;
  padding: 0 14px;
  font-size: 12.5px;
  font-weight: 650;
  cursor: default;
}
.preview-link {
  font-size: 12.5px;
  font-weight: 600;
}
.preview-dot {
  width: 10px;
  height: 10px;
  border-radius: 50%;
  margin-left: auto;
}

.quick-colors {
  display: flex;
  flex-wrap: wrap;
  gap: 8px;
  margin-top: 14px;
}
.quick {
  appearance: none;
  width: 26px;
  height: 26px;
  border-radius: 999px;
  border: 2px solid var(--panel);
  box-shadow: 0 0 0 1px var(--line);
  cursor: pointer;
  padding: 0;
  transition: transform 140ms var(--ease), box-shadow 140ms var(--ease);
}
.quick:hover { transform: scale(1.08); }
.quick.on {
  box-shadow: 0 0 0 2px var(--brand);
}
.quick:disabled {
  cursor: not-allowed;
  opacity: 0.38;
  transform: none;
}

/* 深色主题下自定义强调色被锁定，用一条说明条代替取色 */
.tp-note {
  margin: 0 0 12px;
  padding: 10px 12px;
}
.tp-note .row {
  justify-content: space-between;
}
.color-hero__saved {
  font-style: normal;
  font-size: 12px;
  color: var(--muted);
}

.wall-grid {
  display: grid;
  grid-template-columns: repeat(2, minmax(0, 1fr));
  gap: 8px;
}
.wall {
  appearance: none;
  display: grid;
  gap: 8px;
  width: 100%;
  text-align: left;
  border: 1px solid var(--line);
  border-radius: 12px;
  background: var(--surface-muted, var(--panel));
  padding: 8px;
  cursor: pointer;
  color: inherit;
  transition: border-color 160ms var(--ease), background 160ms var(--ease), transform 160ms var(--ease);
}
.wall:hover {
  border-color: var(--link-hover-border);
  background: var(--ghost-hover);
  transform: translateY(-1px);
}
.wall.on {
  border-color: color-mix(in srgb, var(--brand) 45%, var(--line));
  background: color-mix(in srgb, var(--brand) 7%, var(--panel));
}
.wall-preview {
  position: relative;
  height: 56px;
  border-radius: 9px;
  background-size: cover;
  background-position: center;
  box-shadow: inset 0 0 0 1px rgba(16, 20, 30, 0.08);
}
.wall-preview--custom {
  background-color: var(--line-soft);
  display: grid;
  place-items: center;
}
.wall-plus {
  font-size: 20px;
  font-weight: 500;
  color: var(--faint);
  line-height: 1;
}
.wall-on {
  position: absolute;
  right: 8px;
  top: 8px;
  width: 20px;
  height: 20px;
  border-radius: 999px;
  display: grid;
  place-items: center;
  color: #fff;
  background: var(--brand);
  box-shadow: 0 2px 6px color-mix(in srgb, var(--brand) 40%, transparent);
}
.wall-meta {
  display: grid;
  gap: 1px;
  padding: 0 2px 2px;
  min-width: 0;
}
.wall-meta b {
  font-size: 12.8px;
  font-weight: 700;
  color: var(--ink);
}
.wall-meta i {
  font-style: normal;
  font-size: 11.5px;
  color: var(--muted);
  overflow: hidden;
  text-overflow: ellipsis;
  white-space: nowrap;
}

.dim-row {
  display: flex;
  align-items: end;
  justify-content: space-between;
  gap: 12px;
  flex-wrap: wrap;
  margin-top: 14px;
}
.dim-field {
  flex: 1;
  min-width: 180px;
  display: grid;
  gap: 6px;
}
.dim-field > span {
  font-size: 12px;
  font-weight: 600;
  color: var(--ink2);
}
.dim-field em {
  font-style: normal;
  font-family: var(--font-mono);
  color: var(--muted);
  font-weight: 500;
}
.dim-field input[type="range"] {
  width: 100%;
  accent-color: var(--brand);
}

.wall-custom {
  display: grid;
  grid-template-columns: minmax(0, 1fr) auto auto;
  gap: 8px;
  align-items: end;
  margin-top: 12px;
}
.wall-custom .grow { min-width: 0; }
.file-btn {
  display: inline-flex;
  align-items: center;
  justify-content: center;
  cursor: pointer;
}
.wall-hint { margin-top: 10px; margin-bottom: 4px; }

@media (max-width: 520px) {
  .preset-grid,
  .wall-grid { grid-template-columns: minmax(0, 1fr); }
  .custom-row {
    grid-template-columns: auto 1fr;
  }
  .custom-row .btn {
    grid-column: 1 / -1;
  }
  .wall-custom {
    grid-template-columns: minmax(0, 1fr);
  }
  .mode-seg button { font-size: 12px; gap: 4px; }
}
</style>
