<template>
  <div ref="rootEl" class="iri" :data-variant="variant">
    <canvas ref="canvasEl" class="iri-canvas" aria-hidden="true" />
  </div>
</template>

<script setup lang="ts">
import { onBeforeUnmount, onMounted, ref } from 'vue'
import type { IridescenceDispose, IridescenceOptions } from './iridescence'

const props = defineProps<{ variant: 'hero' | 'cta' }>()

/* 两套参数沿用参考页：hero 亮而活跃，cta 慢而暗，只留光泽 */
const PRESETS: Record<'hero' | 'cta', IridescenceOptions> = {
  hero: {
    color: [1, 1, 1],
    speed: 0.5,
    amplitude: 0.04,
    scale: 1.5,
    detail: 7,
    rotation: -8,
    warp: 1.15,
    hueShift: -32,
    saturation: 0.95,
    brightness: 0.93,
    contrast: 1.12,
    stir: 0.55,
    sheen: 0.22,
    grain: 0.13,
    opacity: 1,
    resolution: 1,
  },
  cta: {
    color: [1, 1, 1],
    speed: 0.3,
    amplitude: 0.03,
    scale: 1.35,
    detail: 6,
    rotation: 6,
    warp: 1.15,
    hueShift: -34,
    saturation: 0.8,
    brightness: 0.68,
    contrast: 1.06,
    stir: 0.4,
    sheen: 0.1,
    grain: 0.08,
    opacity: 1,
    resolution: 1,
  },
}

const rootEl = ref<HTMLDivElement | null>(null)
const canvasEl = ref<HTMLCanvasElement | null>(null)

let dispose: IridescenceDispose | null = null
let observer: IntersectionObserver | null = null
let disposed = false

/* 着色器模块用动态 import 引入：首屏主 bundle 不含 GLSL，进入视口后才创建 WebGL context */
async function start() {
  const root = rootEl.value
  const canvas = canvasEl.value
  if (!root || !canvas || disposed || dispose) return
  const { createIridescence } = await import('./iridescence')
  if (disposed) return
  dispose = createIridescence(root, canvas, PRESETS[props.variant])
}

onMounted(() => {
  const root = rootEl.value
  if (!root) return
  if (typeof IntersectionObserver === 'undefined') {
    void start()
    return
  }
  observer = new IntersectionObserver(
    (entries) => {
      if (!entries.some((entry) => entry.isIntersecting)) return
      observer?.disconnect()
      observer = null
      void start()
    },
    { rootMargin: '160px 0px' },
  )
  observer.observe(root)
})

onBeforeUnmount(() => {
  disposed = true
  observer?.disconnect()
  observer = null
  dispose?.()
  dispose = null
})
</script>

<style scoped>
.iri {
  position: absolute;
  inset: 0;
  z-index: 0;
  pointer-events: none;
  overflow: hidden;
  border-radius: inherit;
}
.iri-canvas {
  position: absolute;
  inset: 0;
  width: 100%;
  height: 100%;
  display: block;
}
.iri[data-variant='hero'] .iri-canvas {
  filter: saturate(0.86) contrast(0.96);
}
.iri[data-variant='cta'] .iri-canvas {
  filter: saturate(0.8) contrast(0.95);
  -webkit-mask-image: linear-gradient(100deg, transparent 30%, #000 78%);
  mask-image: linear-gradient(100deg, transparent 30%, #000 78%);
}
</style>
