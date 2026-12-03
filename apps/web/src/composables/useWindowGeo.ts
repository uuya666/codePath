import { computed, reactive, ref } from 'vue'

/**
 * 浮窗几何：拖动 + 八向缩放 + 边界收敛 + 位置记忆。
 * 两处课时浮窗（目录问答 / 阅读笔记）共用，各自一份 localStorage 键。
 */
export type ResizeEdge = 'n' | 's' | 'e' | 'w' | 'ne' | 'nw' | 'se' | 'sw'
export const RESIZE_EDGES: ResizeEdge[] = ['n', 's', 'e', 'w', 'ne', 'nw', 'se', 'sw']

type Options = {
  /** localStorage 键，各窗口独立 */
  storageKey: string
  width: number
  height: number
  minWidth?: number
  minHeight?: number
  /** 默认位置距视口右侧 / 底部的间距 */
  gutter?: number
}

export function useWindowGeo(opts: Options) {
  const MIN_W = opts.minWidth ?? 320
  const MIN_H = opts.minHeight ?? 260
  const GUTTER = opts.gutter ?? 24
  /** 窗口与视口边缘至少留出的距离 */
  const EDGE = 8

  const x = ref(0)
  const y = ref(0)
  const w = ref(opts.width)
  const h = ref(opts.height)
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
    const maxW = Math.max(MIN_W, window.innerWidth - EDGE * 2)
    const maxH = Math.max(MIN_H, window.innerHeight - EDGE * 2)
    w.value = Math.min(Math.max(w.value, MIN_W), maxW)
    h.value = Math.min(Math.max(h.value, MIN_H), maxH)
    x.value = Math.min(Math.max(EDGE, x.value), Math.max(EDGE, window.innerWidth - w.value - EDGE))
    y.value = Math.min(Math.max(EDGE, y.value), Math.max(EDGE, window.innerHeight - h.value - EDGE))
  }

  function load(): boolean {
    try {
      const raw = localStorage.getItem(opts.storageKey)
      if (!raw) return false
      const g = JSON.parse(raw)
      if (!g || typeof g !== 'object') return false
      if (![g.x, g.y, g.w, g.h].every((n: unknown) => typeof n === 'number' && Number.isFinite(n))) return false
      x.value = g.x
      y.value = g.y
      w.value = g.w
      h.value = g.h
      return true
    } catch {
      return false
    }
  }

  function save() {
    try {
      localStorage.setItem(opts.storageKey, JSON.stringify({ x: x.value, y: y.value, w: w.value, h: h.value }))
    } catch {
      /* 隐私模式写不进去就算了，不影响使用 */
    }
  }

  /** 首次打开：恢复记忆位置；没有记录则落在右下角 */
  function place() {
    if (!load()) {
      const width = Math.min(opts.width, window.innerWidth - GUTTER * 2)
      const height = Math.min(opts.height, window.innerHeight - GUTTER * 2)
      w.value = width
      h.value = height
      x.value = Math.max(EDGE, Math.round(window.innerWidth - width - GUTTER))
      y.value = Math.max(EDGE, Math.round(window.innerHeight - height - GUTTER))
    }
    placed.value = true
    clamp()
  }

  function startDrag(e: PointerEvent) {
    if (e.button !== 0) return
    const target = e.target as HTMLElement | null
    if (target?.closest('button, a, input, textarea')) return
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
      save()
      window.removeEventListener('pointermove', onMove)
      window.removeEventListener('pointerup', onUp)
    }
    window.addEventListener('pointermove', onMove)
    window.addEventListener('pointerup', onUp)
  }

  function startResize(edge: ResizeEdge, e: PointerEvent) {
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
        if (edge.includes('e')) {
          nextW = originW + dx
        } else {
          nextW = originW - dx
          nextX = originX + dx
        }
      }
      if (moveY) {
        if (edge.includes('s')) {
          nextH = originH + dy
        } else {
          nextH = originH - dy
          nextY = originY + dy
        }
      }
      if (nextW < MIN_W) {
        if (edge.includes('w')) nextX = originX + originW - MIN_W
        nextW = MIN_W
      }
      if (nextH < MIN_H) {
        if (edge.includes('n')) nextY = originY + originH - MIN_H
        nextH = MIN_H
      }
      x.value = nextX
      y.value = nextY
      w.value = nextW
      h.value = nextH
      clamp()
    }
    const onUp = () => {
      resizing.value = false
      save()
      window.removeEventListener('pointermove', onMove)
      window.removeEventListener('pointerup', onUp)
    }
    window.addEventListener('pointermove', onMove)
    window.addEventListener('pointerup', onUp)
  }

  return reactive({
    x,
    y,
    w,
    h,
    dragging,
    resizing,
    placed,
    style,
    clamp,
    place,
    startDrag,
    startResize,
    edges: RESIZE_EDGES,
  })
}

export type WindowGeo = ReturnType<typeof useWindowGeo>
