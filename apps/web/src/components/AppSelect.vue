<script setup lang="ts">
/**
 * 下拉选择：自绘触发器 + 弹层。
 *
 * 为什么不用原生 <select>：它的展开列表由系统渲染，圆角、间距、悬停高亮、
 * 选中样式全部不可控（Windows 上是一条灰色选中条 + 直角白底），和站点视觉语言对不上。
 * 这里用 button + listbox 复刻原生行为：v-model、change、禁用、键盘（↑↓/Home/End/Enter/Esc/Tab）、
 * 点击外部关闭、滚动与缩放时跟随触发器等。
 *
 * 弹层 teleport 到 body 并用 fixed 定位，避免被 .editor-card / .table-wrap 这类
 * overflow: hidden 的容器裁掉；宽度至少 168px，右侧越界会自动回夹。
 */
import { computed, nextTick, onBeforeUnmount, ref, useId, watch } from 'vue'
import AppIcon from './AppIcon.vue'

interface SelectOption {
  value: string | number
  label: string
  disabled?: boolean
}

const props = withDefaults(
  defineProps<{
    modelValue?: string | number | null
    options: SelectOption[]
    disabled?: boolean
    placeholder?: string
    ariaLabel?: string
  }>(),
  { modelValue: null, disabled: false, placeholder: '请选择', ariaLabel: undefined },
)

const emit = defineEmits<{
  (e: 'update:modelValue', value: string | number): void
  (e: 'change', value: string | number): void
}>()

const uid = useId()
const listId = `sel-${uid}`

const open = ref(false)
const active = ref(0)
const trigger = ref<HTMLButtonElement | null>(null)
const panel = ref<HTMLElement | null>(null)
const panelStyle = ref<Record<string, string>>({})

const selectedIndex = computed(() => props.options.findIndex((o) => o.value === props.modelValue))
const selected = computed(() => (selectedIndex.value >= 0 ? props.options[selectedIndex.value] : null))
const label = computed(() => selected.value?.label ?? props.placeholder)

/* —— 定位：跟随触发器，下方不够就翻到上方 —— */
let raf = 0
function measure() {
  const el = trigger.value
  if (!el) return
  const r = el.getBoundingClientRect()
  const gap = 6
  const edge = 8
  const width = Math.min(Math.max(r.width, 168), window.innerWidth - edge * 2)
  const left = Math.min(Math.max(edge, r.left), window.innerWidth - width - edge)
  const below = window.innerHeight - r.bottom - gap - edge
  const above = r.top - gap - edge
  const flip = below < 196 && above > below
  const maxHeight = Math.round(Math.max(140, Math.min(320, flip ? above : below)))
  panelStyle.value = {
    left: `${Math.round(left)}px`,
    width: `${Math.round(width)}px`,
    ...(flip
      ? { bottom: `${Math.round(window.innerHeight - r.top + gap)}px`, maxHeight: `${maxHeight}px` }
      : { top: `${Math.round(r.bottom + gap)}px`, maxHeight: `${maxHeight}px` }),
  }
}

function onScroll() {
  if (raf) return
  raf = requestAnimationFrame(() => {
    raf = 0
    measure()
  })
}

function onPointerDown(e: PointerEvent) {
  const t = e.target as Node | null
  if (!t) return
  if (trigger.value?.contains(t) || panel.value?.contains(t)) return
  // 外面包着 <label> 时，点标签文字会由浏览器转发一次 click 到按钮：
  // 这里不能提前关掉，否则会出现「关了又立刻开」的闪烁，直接交给 click 去 toggle。
  if (trigger.value?.closest('label')?.contains(t)) return
  close()
}

function bind() {
  window.addEventListener('scroll', onScroll, true)
  window.addEventListener('resize', measure)
  document.addEventListener('pointerdown', onPointerDown, true)
}
function unbind() {
  window.removeEventListener('scroll', onScroll, true)
  window.removeEventListener('resize', measure)
  document.removeEventListener('pointerdown', onPointerDown, true)
}

async function openPanel() {
  if (props.disabled || open.value) return
  open.value = true
  const first = selectedIndex.value >= 0 ? selectedIndex.value : firstEnabled(0, 1)
  active.value = first
  measure()
  bind()
  await nextTick()
  scrollActiveIntoView()
}

function close(focusTrigger = false) {
  if (!open.value) return
  open.value = false
  unbind()
  if (focusTrigger) trigger.value?.focus()
}

function choose(opt: SelectOption) {
  if (opt.disabled) return
  if (opt.value !== props.modelValue) {
    emit('update:modelValue', opt.value)
    emit('change', opt.value)
  }
  close(true)
}

function firstEnabled(from: number, step: number) {
  const len = props.options.length
  if (!len) return 0
  for (let n = 0; n < len; n++) {
    const i = (((from + n * step) % len) + len) % len
    if (!props.options[i]?.disabled) return i
  }
  return Math.max(0, Math.min(from, len - 1))
}

function move(step: number) {
  const len = props.options.length
  if (!len) return
  let i = active.value
  for (let n = 0; n < len; n++) {
    i = (i + step + len) % len
    if (!props.options[i]?.disabled) {
      active.value = i
      break
    }
  }
}

function scrollActiveIntoView() {
  const node = panel.value?.querySelector<HTMLElement>(`[data-idx="${active.value}"]`)
  node?.scrollIntoView({ block: 'nearest' })
}

watch(active, () => {
  if (open.value) void nextTick(scrollActiveIntoView)
})
watch(
  () => props.disabled,
  (v) => {
    if (v) close()
  },
)
watch(
  () => props.options,
  () => {
    if (open.value) measure()
  },
)

function onKeydown(e: KeyboardEvent) {
  if (!open.value) {
    if (e.key === 'ArrowDown' || e.key === 'ArrowUp' || e.key === 'Enter' || e.key === ' ') {
      e.preventDefault()
      void openPanel()
    }
    return
  }
  switch (e.key) {
    case 'ArrowDown':
      e.preventDefault()
      move(1)
      break
    case 'ArrowUp':
      e.preventDefault()
      move(-1)
      break
    case 'Home':
      e.preventDefault()
      active.value = firstEnabled(0, 1)
      break
    case 'End':
      e.preventDefault()
      active.value = firstEnabled(props.options.length - 1, -1)
      break
    case 'Enter':
    case ' ': {
      e.preventDefault()
      const opt = props.options[active.value]
      if (opt) choose(opt)
      break
    }
    case 'Escape':
      e.preventDefault()
      e.stopPropagation()
      close(true)
      break
    case 'Tab':
      close()
      break
  }
}

onBeforeUnmount(() => {
  unbind()
  if (raf) cancelAnimationFrame(raf)
})
</script>

<template>
  <!-- 单根节点：父级的 class（如 lang / diff-select）与 scoped 标记要能落到这里，
       否则页面里 `.runbar .lang` 这类宽度规则会失效（fragment 根节点不继承 attrs）。 -->
  <span class="sel-field">
    <button
      ref="trigger"
      type="button"
      class="sel"
      :class="{ 'is-open': open }"
      :disabled="disabled"
      role="combobox"
      aria-haspopup="listbox"
      :aria-expanded="open"
      :aria-controls="listId"
      :aria-activedescendant="open ? `${listId}-opt-${active}` : undefined"
      :aria-label="ariaLabel"
      @click="open ? close(true) : openPanel()"
      @keydown="onKeydown"
    >
      <span class="sel__label" :class="{ 'is-ph': !selected }">{{ label }}</span>
      <AppIcon class="sel__chev" name="chevron-down" :size="14" :stroke="2" />
    </button>

    <Teleport to="body">
      <div
        v-if="open"
        :id="listId"
        ref="panel"
        class="sel-panel"
        :style="panelStyle"
        role="listbox"
        :aria-label="ariaLabel"
      >
        <div
          v-for="(opt, i) in options"
          :key="String(opt.value)"
          :id="`${listId}-opt-${i}`"
          :data-idx="i"
          class="sel-opt"
          :class="{ 'is-active': i === active, 'is-selected': opt.value === modelValue, 'is-disabled': opt.disabled }"
          role="option"
          :aria-selected="opt.value === modelValue"
          :aria-disabled="opt.disabled || undefined"
          @mouseenter="!opt.disabled && (active = i)"
          @click="choose(opt)"
        >
          <span class="sel-opt__label">{{ opt.label }}</span>
          <AppIcon v-if="opt.value === modelValue" class="sel-opt__check" name="check" :size="14" :stroke="2.2" />
        </div>
      </div>
    </Teleport>
  </span>
</template>

<style scoped>
/* 外壳只负责占位：工具栏里按内容取宽，表单列（grid）里自动铺满 */
.sel-field {
  display: grid;
  min-width: 0;
}

/* 触发器：与 .input 同高同圆角同底色，状态语言沿用全局令牌 */
.sel {
  position: relative;
  display: inline-flex;
  align-items: center;
  gap: 8px;
  width: 100%;
  height: 36px;
  padding: 0 10px 0 12px;
  border: 1px solid var(--line);
  border-radius: var(--radius-sm);
  background: var(--surface-input);
  color: var(--ink);
  font-family: inherit;
  font-size: 13.5px;
  line-height: 1;
  text-align: left;
  cursor: pointer;
  transition:
    border-color 160ms var(--ease),
    box-shadow 160ms var(--ease),
    background-color 160ms var(--ease);
}
.sel:hover:not(:disabled) {
  border-color: var(--ghost-border-hover);
  background-color: var(--surface-chip);
}
.sel:focus-visible {
  outline: none;
  border-color: var(--focus-border);
  box-shadow: 0 0 0 4px var(--focus-ring);
}
/* 展开态：焦点环 + 箭头翻转，作为「已展开」提示（和原生 select 聚焦时的视觉衔接） */
.sel.is-open {
  border-color: var(--focus-border);
  box-shadow: 0 0 0 4px var(--focus-ring);
}
.sel:disabled {
  background-color: var(--surface-soft);
  border-color: var(--line-soft);
  color: var(--faint);
  box-shadow: none;
  cursor: not-allowed;
}
.sel__label {
  flex: 1;
  min-width: 0;
  overflow: hidden;
  text-overflow: ellipsis;
  white-space: nowrap;
}
.sel__label.is-ph {
  color: var(--faint);
}
.sel__chev {
  flex: 0 0 auto;
  color: var(--muted);
  transition: transform 180ms var(--ease), color 160ms var(--ease);
}
.sel:hover:not(:disabled) .sel__chev {
  color: var(--ink2);
}
.sel.is-open .sel__chev {
  color: var(--brand-ink);
  transform: rotate(180deg);
}
.sel:disabled .sel__chev {
  color: var(--faint);
}

/* 弹层：面板底色 + 细边 + 浮起阴影，选项 32px 高、6px 圆角 */
.sel-panel {
  position: fixed;
  z-index: 90;
  padding: 4px;
  overflow-y: auto;
  overscroll-behavior: contain;
  border: 1px solid var(--line);
  border-radius: 10px;
  background: var(--panel);
  box-shadow: 0 18px 40px -22px rgba(10, 12, 20, 0.45), 0 2px 6px rgba(10, 12, 20, 0.06);
  animation: sel-in 120ms var(--ease);
}
html[data-theme="dark"] .sel-panel {
  box-shadow: 0 22px 48px -20px rgba(0, 0, 0, 0.85), 0 0 0 1px rgba(255, 255, 255, 0.04);
}
@keyframes sel-in {
  from {
    opacity: 0;
    transform: translateY(-4px);
  }
  to {
    opacity: 1;
    transform: none;
  }
}
.sel-opt {
  display: flex;
  align-items: center;
  gap: 8px;
  height: 32px;
  padding: 0 8px;
  border-radius: 6px;
  color: var(--ink2);
  font-size: 13.5px;
  cursor: pointer;
  transition: background-color 120ms var(--ease), color 120ms var(--ease);
}
.sel-opt.is-active {
  background: var(--surface-chip);
  color: var(--ink);
}
.sel-opt.is-selected {
  color: var(--brand-ink);
  font-weight: 600;
}
.sel-opt.is-selected.is-active {
  background: var(--brand-soft);
}
.sel-opt.is-disabled {
  color: var(--faint);
  cursor: not-allowed;
}
.sel-opt.is-disabled.is-active {
  background: transparent;
}
.sel-opt__label {
  flex: 1;
  min-width: 0;
  overflow: hidden;
  text-overflow: ellipsis;
  white-space: nowrap;
}
.sel-opt__check {
  flex: 0 0 auto;
  color: var(--brand);
}

@media (max-width: 680px) {
  /* 与窄屏 .btn / .input 的 38px、16px 对齐（同时避免 iOS 聚焦缩放） */
  .sel {
    height: 38px;
    font-size: 16px;
  }
  .sel-opt {
    height: 40px;
    font-size: 16px;
  }
}
@media (prefers-reduced-motion: reduce) {
  .sel-panel {
    animation: none;
  }
  .sel__chev {
    transition: none;
  }
}
</style>
