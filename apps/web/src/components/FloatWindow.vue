<script setup lang="ts">
import { computed, nextTick, onBeforeUnmount, onMounted, ref, watch } from 'vue'
import AppIcon from './AppIcon.vue'

/**
 * 通用浮窗：可拖动、八向缩放、Esc 关闭，视觉与课时页「目录问答 / 阅读笔记」浮窗一致。
 * 只负责窗口本身（位置、尺寸、标题栏、关闭按钮），内容全部走插槽：
 *   - 默认插槽：窗口正文（可滚动）
 *   - #meta：标题右侧的补充信息（如状态标签）
 *   - #footer：固定在底部的操作条
 */
type Edge = 'n' | 's' | 'e' | 'w' | 'ne' | 'nw' | 'se' | 'sw'
const EDGES: Edge[] = ['n', 's', 'e', 'w', 'ne', 'nw', 'se', 'sw']

const props = withDefaults(
  defineProps<{
    modelValue: boolean
    title: string
    ariaLabel?: string
    width?: number
    height?: number
    minWidth?: number
    minHeight?: number
  }>(),
  {
    ariaLabel: '',
    width: 720,
    height: 720,
    minWidth: 380,
    minHeight: 320,
  },
)

const emit = defineEmits<{ 'update:modelValue': [boolean] }>()

const root = ref<HTMLElement | null>(null)
const x = ref(0)
const y = ref(0)
const w = ref(props.width)
const h = ref(props.height)
const dragging = ref(false)
const resizing = ref(false)
const placed = ref(false)

const style = computed(() => ({
  left: `${x.value}px`,
  top: `${y.value}px`,
  width: `${w.value}px`,
  height: `${h.value}px`,
}))

function clamp() {
  const maxW = Math.max(props.minWidth, window.innerWidth - 16)
  const maxH = Math.max(props.minHeight, window.innerHeight - 16)
  w.value = Math.min(Math.max(w.value, props.minWidth), maxW)
  h.value = Math.min(Math.max(h.value, props.minHeight), maxH)
  x.value = Math.min(Math.max(8, x.value), Math.max(8, window.innerWidth - w.value - 8))
  y.value = Math.min(Math.max(8, y.value), Math.max(8, window.innerHeight - h.value - 8))
}

/* 首次打开时居中偏上摆放：表单类窗口居中比贴右下角更好找 */
function placeDefault() {
  const vw = window.innerWidth
  const vh = window.innerHeight
  w.value = Math.min(props.width, vw - 24)
  h.value = Math.min(props.height, vh - 96)
  x.value = Math.max(8, Math.round((vw - w.value) / 2))
  y.value = Math.max(8, Math.round(Math.min(96, vh - h.value - 16)))
  placed.value = true
  clamp()
}

function close() {
  emit('update:modelValue', false)
  dragging.value = false
  resizing.value = false
}

function onDragStart(e: PointerEvent) {
  if (e.button !== 0) return
  const target = e.target as HTMLElement | null
  if (target?.closest('button, a, input, textarea, select')) return
  e.preventDefault()
  const startX = e.clientX
  const startY = e.clientY
  const originX = x.value
  const originY = y.value
  dragging.value = true
  const onMove = (ev: PointerEvent) => {
    x.value = originX + (ev.clientX - startX)
    y.value = originY + (ev.clientY - startY)
    clamp()
  }
  const onUp = () => {
    dragging.value = false
    window.removeEventListener('pointermove', onMove)
    window.removeEventListener('pointerup', onUp)
  }
  window.addEventListener('pointermove', onMove)
  window.addEventListener('pointerup', onUp)
}

function onResizeStart(edge: Edge, e: PointerEvent) {
  if (e.button !== 0) return
  e.preventDefault()
  e.stopPropagation()
  const startX = e.clientX
  const startY = e.clientY
  const originX = x.value
  const originY = y.value
  const originW = w.value
  const originH = h.value
  const moveX = edge.includes('e') || edge.includes('w')
  const moveY = edge.includes('n') || edge.includes('s')
  resizing.value = true
  const onMove = (ev: PointerEvent) => {
    const dx = ev.clientX - startX
    const dy = ev.clientY - startY
    let nextX = originX
    let nextY = originY
    let nextW = originW
    let nextH = originH
    if (moveX) {
      if (edge.includes('e')) nextW = originW + dx
      else {
        nextW = originW - dx
        nextX = originX + dx
      }
    }
    if (moveY) {
      if (edge.includes('s')) nextH = originH + dy
      else {
        nextH = originH - dy
        nextY = originY + dy
      }
    }
    if (nextW < props.minWidth) {
      if (edge.includes('w')) nextX = originX + originW - props.minWidth
      nextW = props.minWidth
    }
    if (nextH < props.minHeight) {
      if (edge.includes('n')) nextY = originY + originH - props.minHeight
      nextH = props.minHeight
    }
    x.value = nextX
    y.value = nextY
    w.value = nextW
    h.value = nextH
    clamp()
  }
  const onUp = () => {
    resizing.value = false
    window.removeEventListener('pointermove', onMove)
    window.removeEventListener('pointerup', onUp)
  }
  window.addEventListener('pointermove', onMove)
  window.addEventListener('pointerup', onUp)
}

function onKeydown(e: KeyboardEvent) {
  if (e.key === 'Escape' && props.modelValue) {
    e.stopPropagation()
    close()
  }
}

function onViewportResize() {
  if (props.modelValue) clamp()
}

/* 外部按内容改高度时（如切换页签）跟着走；用户手动拖过也不影响，下一次变化以属性为准 */
watch(
  () => props.height,
  (next) => {
    if (!props.modelValue) return
    h.value = next
    clamp()
  },
)

watch(
  () => props.modelValue,
  async (open) => {
    if (!open) {
      dragging.value = false
      resizing.value = false
      return
    }
    if (!placed.value) placeDefault()
    await nextTick()
    clamp()
    /* 优先聚焦正文里的第一个输入控件；没有输入时才退到按钮。
       不要把焦点给关闭按钮——那样一打开就顶着一个蓝色焦点环 */
    const el =
      root.value?.querySelector<HTMLElement>(
        '.fw__body input:not([type="hidden"]), .fw__body textarea, .fw__body select',
      ) ?? root.value?.querySelector<HTMLElement>('.fw__body button')
    el?.focus({ preventScroll: true })
  },
)

onMounted(() => {
  window.addEventListener('keydown', onKeydown)
  window.addEventListener('resize', onViewportResize)
})
onBeforeUnmount(() => {
  window.removeEventListener('keydown', onKeydown)
  window.removeEventListener('resize', onViewportResize)
})
</script>

<template>
  <Teleport to="body">
    <Transition name="fw">
      <section
        v-if="modelValue"
        ref="root"
        class="fw"
        :class="{ 'is-dragging': dragging, 'is-resizing': resizing }"
        :style="style"
        role="dialog"
        aria-modal="false"
        :aria-label="ariaLabel || title"
        tabindex="-1"
      >
        <header class="fw__head" @pointerdown="onDragStart">
          <div class="fw__title">
            <span v-if="$slots.icon" class="fw__icon"><slot name="icon" /></span>
            <span class="fw__name">{{ title }}</span>
            <slot name="meta" />
          </div>
          <div class="fw__actions" @pointerdown.stop>
            <slot name="actions" />
            <button class="fw-btn" type="button" aria-label="关闭窗口" title="关闭" @click="close">
              <AppIcon name="close" :size="15" />
            </button>
          </div>
        </header>

        <div class="fw__body">
          <slot />
        </div>

        <footer v-if="$slots.footer" class="fw__foot">
          <slot name="footer" />
        </footer>

        <div
          v-for="edge in EDGES"
          :key="edge"
          class="fw-edge"
          :class="`fw-edge--${edge}`"
          aria-hidden="true"
          @pointerdown="onResizeStart(edge, $event)"
        />
      </section>
    </Transition>
  </Teleport>
</template>

<style scoped>
/* 窗口档玻璃（与设置弹窗、课时页浮窗同一族）：浅色下 --glass-window-bg 就是 --panel、
   --glass-blur-window 是 none，所以可以无条件写；深色才真的磨砂。 */
.fw {
  position: fixed;
  z-index: 210;
  display: flex;
  flex-direction: column;
  overflow: hidden;
  border: 1px solid var(--glass-hairline);
  border-radius: 16px;
  background: var(--glass-window-bg);
  -webkit-backdrop-filter: var(--glass-blur-window);
  backdrop-filter: var(--glass-blur-window);
  color: var(--ink);
  box-shadow: var(--glass-elev-3);
  outline: none;
  touch-action: none;
}
.fw.is-dragging,
.fw.is-resizing {
  user-select: none;
}
.fw.is-dragging {
  box-shadow:
    var(--shadow-lg),
    0 36px 80px -36px rgba(10, 12, 20, 0.55);
}

.fw__head {
  flex: none;
  display: flex;
  align-items: center;
  justify-content: space-between;
  gap: 12px;
  padding: 10px 10px 10px 16px;
  border-bottom: 1px solid var(--glass-hairline);
  cursor: grab;
  user-select: none;
}
.fw.is-dragging .fw__head {
  cursor: grabbing;
}
.fw__title {
  display: inline-flex;
  align-items: center;
  gap: 8px;
  min-width: 0;
  font-size: 14px;
  font-weight: 650;
  color: var(--ink);
}
.fw__icon {
  display: inline-flex;
  align-items: center;
  color: var(--muted);
}
.fw__name {
  white-space: nowrap;
  overflow: hidden;
  text-overflow: ellipsis;
}
.fw__actions {
  display: inline-flex;
  align-items: center;
  gap: 4px;
  flex: none;
}
.fw-btn {
  flex: none;
  display: inline-flex;
  align-items: center;
  justify-content: center;
  width: 30px;
  height: 30px;
  padding: 0;
  border: 1px solid transparent;
  border-radius: 8px;
  background: transparent;
  color: var(--muted);
  cursor: pointer;
  transition: background 140ms var(--ease, ease), color 140ms var(--ease, ease), border-color 140ms var(--ease, ease);
}
.fw-btn:hover {
  background: var(--surface-chip);
  color: var(--ink);
  border-color: var(--line);
}
.fw-btn:focus-visible {
  outline: 2px solid var(--focus-border);
  outline-offset: 2px;
}

.fw__body {
  flex: 1 1 auto;
  min-height: 0;
  overflow-y: auto;
  overscroll-behavior: contain;
  padding: 16px 18px 18px;
  /* 供内容做容器查询：窗口被拖窄时，内部多列表单自动降为单列 */
  container-type: inline-size;
}

.fw__foot {
  flex: none;
  display: flex;
  align-items: center;
  gap: 10px;
  flex-wrap: wrap;
  padding: 12px 18px;
  border-top: 1px solid var(--glass-hairline);
  /* 不铺实底：实底会把窗口玻璃从底部整块挡住 */
  background: transparent;
}

.fw-edge {
  position: absolute;
  z-index: 3;
  touch-action: none;
}
.fw-edge--n,
.fw-edge--s {
  left: 10px;
  right: 10px;
  height: 8px;
}
.fw-edge--e,
.fw-edge--w {
  top: 10px;
  bottom: 10px;
  width: 8px;
}
.fw-edge--n { top: -3px; cursor: ns-resize; }
.fw-edge--s { bottom: -3px; cursor: ns-resize; }
.fw-edge--e { right: -3px; cursor: ew-resize; }
.fw-edge--w { left: -3px; cursor: ew-resize; }
.fw-edge--ne,
.fw-edge--nw,
.fw-edge--se,
.fw-edge--sw {
  width: 14px;
  height: 14px;
}
.fw-edge--ne { top: -4px; right: -4px; cursor: nesw-resize; }
.fw-edge--nw { top: -4px; left: -4px; cursor: nwse-resize; }
.fw-edge--se { bottom: -4px; right: -4px; cursor: nwse-resize; }
.fw-edge--sw { bottom: -4px; left: -4px; cursor: nesw-resize; }

.fw-enter-active,
.fw-leave-active {
  transition: opacity 150ms var(--ease, ease), transform 170ms var(--ease, ease);
}
.fw-enter-from,
.fw-leave-to {
  opacity: 0;
  transform: translateY(8px) scale(0.985);
}

/* 深色：窗口内部不再铺实底，正文与底栏都直接压在玻璃上（详见 LessonView 的同类注释） */
/* 深色：与课时页「阅读笔记 / 目录问答」完全同一档玻璃 —— 掺 5% 白把底色抬半档，
   α 再乘 0.74（叠乘而不是写死，设置里的「窗口」滑块继续线性生效）。
   窗口内部不再铺实底，正文与底栏都直接压在玻璃上（详见 LessonView 的同类注释）。 */
html[data-theme="dark"] .fw {
  background-color: color-mix(in srgb, #fff 5%, color-mix(in srgb, var(--glass-window-bg) 74%, transparent));
  background-image: linear-gradient(180deg, rgba(255, 255, 255, 0.05), rgba(255, 255, 255, 0) 42%);
  border-color: rgba(255, 255, 255, 0.14);
}

/* 降级优先于透明：令牌层已回落实底，别被上面那条 color-mix 又稀释一遍 */
@media (prefers-reduced-transparency: reduce) {
  html[data-theme="dark"] .fw {
    background-color: var(--surface-muted);
    background-image: none;
    border-color: var(--line);
  }
}

/* 窄屏：窗口铺满可用宽度，禁掉缩放手柄（触屏上不好点） */
@media (max-width: 640px) {
  .fw {
    left: 8px !important;
    right: 8px;
    width: auto !important;
    top: 56px !important;
    bottom: 8px;
    height: auto !important;
  }
  .fw-edge { display: none; }
}
</style>
