<template>
  <canvas ref="el" class="galaxy-layer" aria-hidden="true" />
</template>

<script setup lang="ts">
/**
 * 星系背景（深色主题专属）
 * 移植自 Stellar 落地页的 WebGL2 星场：透视星层推进 / 指针排斥 / 点击跃迁 / 开场 reveal。
 * 这里固定开启 PALETTE + REPEL + WARP 三个 define：静止时 uWarp=0、push=0，
 * 数学上等价于未开启，省掉参考实现里的多程序切换。
 */
import { onBeforeUnmount, onMounted, ref } from 'vue'

type Pointer = { x: number; y: number; inside: boolean }
type Uniforms = Record<string, WebGLUniformLocation | null>

const MAX_LAYERS = 8
const MAX_COLORS = 4
const INTRO_SECONDS = 2.2
const MIN_FRAME_MS = 1000 / 36

/** 站内用一套更克制的参数：星点更小、星星更慢、整体压暗，避免和正文抢注意力 */
const OPTIONS = {
  focal: [0.5, 0.42] as [number, number],
  starSpeed: 0.55,
  density: 0.82,
  layers: 4,
  glowIntensity: 0.34,
  starSize: 0.9,
  flareIntensity: 0.7,
  opacity: 0.52,
  twinkleIntensity: 0.4,
  rotationSpeed: 0.045,
  repulsionStrength: 2.2,
  dpr: 1.5,
  starColors: ['#e9efff', '#ffffff', '#bcc8ff', '#8fd4ff'],
}

const el = ref<HTMLCanvasElement | null>(null)

let cleanup: (() => void) | null = null

onMounted(() => {
  const canvas = el.value
  if (!canvas) return
  cleanup = init(canvas)
})

onBeforeUnmount(() => {
  cleanup?.()
  cleanup = null
})

const VERTEX = `#version 300 es
in vec2 aPosition;
void main() {
  gl_Position = vec4(aPosition, 0.0, 1.0);
}`

const FRAGMENT = `#version 300 es
#define PALETTE
#define REPEL
#define WARP
precision highp float;
precision highp int;
uniform float uTime;
uniform vec2 uResolution;
uniform vec2 uFocal;
uniform vec2 uRotation;
uniform float uGloss;
uniform float uDepth;
uniform float uDensity;
uniform float uHueShift;
uniform float uSpeed;
uniform vec2 uMouse;
uniform float uStarGlow;
uniform float uFlareGain;
uniform float uSquash;
uniform float uSaturation;
uniform float uMouseRepulsion;
uniform float uTwinkleIntensity;
uniform float uRotationAngle;
uniform float uRepulsionStrength;
uniform float uMouseActiveFactor;
uniform float uAutoCenterRepulsion;
uniform int uLayers;
uniform vec3 uColors[4];
uniform int uColorCount;
uniform float uWarp;
uniform float uReveal;
uniform float uMode;
uniform vec3 uBackground;
uniform float uOpacity;
out vec4 outColor;

#define MAT45 mat2(0.7071, -0.7071, 0.7071, 0.7071)
#define PERIOD 3.0

float Hash21(vec2 p) {
  p = fract(p * vec2(123.34, 456.21));
  p += dot(p, p + 45.32);
  return fract(p.x * p.y);
}

float tri(float x) {
  return abs(fract(x) * 2.0 - 1.0);
}

float tris(float x) {
  float t = fract(x);
  return 1.0 - smoothstep(0.0, 1.0, abs(2.0 * t - 1.0));
}

float trisn(float x) {
  float t = fract(x);
  return 2.0 * (1.0 - smoothstep(0.0, 1.0, abs(2.0 * t - 1.0))) - 1.0;
}

float Star(vec2 uv, float flare, vec2 radial, float invReach) {
  float along = dot(uv, radial);
  float d = sqrt(max(dot(uv, uv) - uSquash * along * along, 0.0));
  float m = uStarGlow / d;
  float rays = smoothstep(0.0, 1.0, 1.0 - abs(uv.x * uv.y * 1000.0));
  m += rays * flare * uFlareGain;
  uv *= MAT45;
  rays = smoothstep(0.0, 1.0, 1.0 - abs(uv.x * uv.y * 1000.0));
  m += rays * 0.3 * flare * uFlareGain;
  m *= smoothstep(1.0, 0.2, d * invReach);
  m *= mix(1.0, smoothstep(1.0, 0.55, length(uv) * invReach), min(uWarp * 4.0, 1.0));
  return m;
}

vec3 StarLayer(vec2 uv, vec2 radial, vec2 repelAt, float pushCells, float spread) {
  vec3 col = vec3(0.0);
  vec2 gv = fract(uv) - 0.5;
  vec2 id = floor(uv);
  for (int y = -1; y <= 1; y++) {
    for (int x = -1; x <= 1; x++) {
      vec2 offset = vec2(float(x), float(y));
      vec2 si = id + offset;
      float seed = Hash21(si);
      float size = fract(seed * 345.32);
      float glossLocal = tri(uGloss / (PERIOD * seed + 1.0));
      float flareSize = smoothstep(0.9, 1.0, size) * glossLocal;

      float pick = Hash21(si + 7.0) * float(uColorCount);
      vec3 base = uColors[int(min(floor(pick), float(uColorCount - 1)))];

      vec2 pad = vec2(tris(seed * 34.0 + uTime * uSpeed / 10.0), tris(seed * 38.0 + uTime * uSpeed / 30.0)) - 0.5;
      vec2 shift = vec2(0.0);
      float invReach = 1.0;
      vec2 away = si + 0.5 + pad - repelAt;
      float dist = length(away);
      float q = dist * spread;
      float cells = pushCells * exp(-q * q);
      float moved = cells * inversesqrt(1.0 + cells * cells * 2.78);
      shift = away * (moved / max(dist, 0.0001));
      invReach = 1.0 / (1.0 - moved);

      float star = Star(gv - offset - pad - shift, flareSize, radial, invReach);
      float twinkle = trisn(uTime * uSpeed + seed * 6.2831) * 0.5 + 1.0;
      twinkle = mix(1.0, twinkle, uTwinkleIntensity);
      col += star * twinkle * size * base;
    }
  }
  return col;
}

void main() {
  vec2 focalPx = uFocal * uResolution;
  vec2 uv = (gl_FragCoord.xy - focalPx) / uResolution.y;
  vec2 mouseNorm = uMouse - vec2(0.5);

  vec2 repelAt = vec2(0.0);
  float strength = 0.0;
  float push = 0.0;
  if (uAutoCenterRepulsion > 0.0) {
    strength = uAutoCenterRepulsion;
    push = strength * 0.05;
  } else if (uMouseRepulsion > 0.5) {
    repelAt = (uMouse * uResolution - focalPx) / uResolution.y;
    strength = max(uRepulsionStrength, 0.0);
    push = strength * 0.05 * uMouseActiveFactor;
  } else {
    uv += mouseNorm * 0.1 * uMouseActiveFactor;
  }
  float radius = 0.16 + 0.04 * strength;

  vec2 radial = length(uv) > 0.0001 ? normalize(uv) : vec2(1.0, 0.0);
  float angle = uRotationAngle;
  uv = mat2(cos(angle), -sin(angle), sin(angle), cos(angle)) * uv;
  uv = mat2(uRotation.x, -uRotation.y, uRotation.y, uRotation.x) * uv;
  radial = mat2(cos(angle), -sin(angle), sin(angle), cos(angle)) * radial;
  radial = mat2(uRotation.x, -uRotation.y, uRotation.y, uRotation.x) * radial;
  repelAt = mat2(cos(angle), -sin(angle), sin(angle), cos(angle)) * repelAt;
  repelAt = mat2(uRotation.x, -uRotation.y, uRotation.y, uRotation.x) * repelAt;

  vec3 col = vec3(0.0);
  float layers = float(uLayers);
  for (int k = 0; k < ${MAX_LAYERS}; k++) {
    if (k >= uLayers) break;
    float i = float(k) / layers;
    float depth = fract(i + uDepth);
    float scale = mix(20.0 * uDensity, 0.5 * uDensity, depth);
    float fade = depth * smoothstep(1.0, 0.9, depth);
    vec2 offset = vec2(i * 453.32);
    col += StarLayer(uv * scale + offset, radial, repelAt * scale + offset, push * scale, 1.0 / (scale * radius)) * fade;
  }
  col *= uReveal;

  float alpha = min(smoothstep(0.0, 0.3, length(col)), 1.0) * uOpacity;
  outColor = vec4(col * alpha, alpha);
}`

function init(canvas: HTMLCanvasElement): (() => void) | null {
  const maybe = canvas.getContext('webgl2', {
    alpha: true,
    premultipliedAlpha: true,
    antialias: false,
    depth: false,
    stencil: false,
  })
  if (!maybe) {
    canvas.dataset.webgl = 'off'
    return null
  }
  // 收窄成非空 const，闭包里才能一直用
  const gl: WebGL2RenderingContext = maybe

  const compiled = compile(gl)
  if (!compiled) {
    canvas.dataset.webgl = 'off'
    return null
  }
  const { program, uniforms } = compiled

  const buffer = gl.createBuffer()
  const vao = gl.createVertexArray()
  gl.bindVertexArray(vao)
  gl.bindBuffer(gl.ARRAY_BUFFER, buffer)
  gl.bufferData(gl.ARRAY_BUFFER, new Float32Array([-1, -1, 3, -1, -1, 3]), gl.STATIC_DRAW)
  gl.enableVertexAttribArray(0)
  gl.vertexAttribPointer(0, 2, gl.FLOAT, false, 0, 0)

  const probe = document.createElement('canvas').getContext('2d', { willReadFrequently: true })
  const cache = new Map<string, [number, number, number]>()

  const parseColor = (value: string): [number, number, number] => {
    const hit = cache.get(value)
    if (hit) return hit
    let rgb: [number, number, number] = [1, 1, 1]
    if (probe) {
      probe.clearRect(0, 0, 1, 1)
      probe.fillStyle = '#000000'
      probe.fillStyle = value
      probe.fillRect(0, 0, 1, 1)
      const d = probe.getImageData(0, 0, 1, 1).data
      rgb = [d[0] / 255, d[1] / 255, d[2] / 255]
    }
    cache.set(value, rgb)
    return rgb
  }

  const colors = new Float32Array(MAX_COLORS * 3)
  OPTIONS.starColors.slice(0, MAX_COLORS).forEach((c, i) => colors.set(parseColor(c), i * 3))

  const reduce = window.matchMedia?.('(prefers-reduced-motion: reduce)').matches ?? false
  const pointer: Pointer = { x: 0.5, y: 0.5, inside: false }
  const state = { time: 0, gloss: 0, depth: 0, angle: 0, mx: 0.5, my: 0.5, active: 0, boost: 0, reveal: 0 }
  state.reveal = reduce ? 1 : 0

  let raf = 0
  let last = 0
  let lastDraw = 0
  let visible = !document.hidden

  function render() {
    gl.viewport(0, 0, canvas.width, canvas.height)
    gl.useProgram(program)
    gl.bindVertexArray(vao)
    gl.uniform1f(uniforms.uTime, state.time)
    gl.uniform2f(uniforms.uResolution, canvas.width, canvas.height)
    gl.uniform2f(uniforms.uFocal, OPTIONS.focal[0], OPTIONS.focal[1])
    gl.uniform2f(uniforms.uRotation, 1, 0)
    gl.uniform1f(uniforms.uGloss, state.gloss)
    gl.uniform1f(uniforms.uDepth, state.depth)
    gl.uniform1f(uniforms.uDensity, OPTIONS.density)
    gl.uniform1f(uniforms.uHueShift, 0)
    gl.uniform1f(uniforms.uSpeed, 1)
    gl.uniform2f(uniforms.uMouse, state.mx, state.my)
    const stretch = 1 + state.boost * 5
    gl.uniform1f(uniforms.uStarGlow, (0.05 * OPTIONS.glowIntensity * OPTIONS.starSize) / Math.pow(stretch, 0.6))
    gl.uniform1f(uniforms.uFlareGain, OPTIONS.glowIntensity * OPTIONS.flareIntensity)
    gl.uniform1f(uniforms.uSquash, 1 - 1 / (stretch * stretch))
    gl.uniform1f(uniforms.uSaturation, 0)
    gl.uniform1f(uniforms.uMouseRepulsion, 1)
    gl.uniform1f(uniforms.uTwinkleIntensity, OPTIONS.twinkleIntensity)
    gl.uniform1f(uniforms.uRotationAngle, state.angle)
    gl.uniform1f(uniforms.uRepulsionStrength, OPTIONS.repulsionStrength)
    gl.uniform1f(uniforms.uMouseActiveFactor, state.active)
    gl.uniform1f(uniforms.uAutoCenterRepulsion, 0)
    gl.uniform1i(uniforms.uLayers, OPTIONS.layers)
    gl.uniform3fv(uniforms.uColors, colors)
    gl.uniform1i(uniforms.uColorCount, OPTIONS.starColors.length)
    gl.uniform1f(uniforms.uWarp, state.boost)
    const fade = Math.min(1, state.reveal / 0.35)
    gl.uniform1f(uniforms.uReveal, fade * fade * (3 - 2 * fade))
    gl.uniform1f(uniforms.uMode, 1)
    gl.uniform3f(uniforms.uBackground, 0, 0, 0)
    gl.uniform1f(uniforms.uOpacity, OPTIONS.opacity)
    gl.drawArrays(gl.TRIANGLES, 0, 3)
  }

  function frame(now: number) {
    raf = 0
    if (!visible || document.hidden) return
    // 星点移动很慢，限到 ~36fps 足够顺，能省不少电
    if (now - lastDraw < MIN_FRAME_MS) {
      raf = requestAnimationFrame(frame)
      return
    }
    lastDraw = now
    const dt = last ? Math.min(Math.max((now - last) / 1000, 0.0005), 0.05) : 1 / 60
    last = now
    const motion = reduce ? 0 : 1

    if (!reduce && state.reveal < 1) {
      state.reveal = Math.min(1, state.reveal + dt / INTRO_SECONDS)
      state.boost = Math.max(state.boost, Math.pow(1 - state.reveal, 2) * 1.4)
    } else if (reduce) {
      state.reveal = 1
    }

    const flight = OPTIONS.starSpeed / 10
    state.time += dt * motion
    state.gloss += dt * flight * motion
    state.depth += dt * flight * motion * (1 + state.boost * 14)
    state.angle += dt * OPTIONS.rotationSpeed * motion
    state.boost *= Math.exp(-dt * 1.3)
    if (state.boost < 0.001) state.boost = 0

    const follow = 1 - Math.exp(-dt / 0.325)
    const engaged = pointer.inside && !reduce
    if (engaged) {
      state.mx += (pointer.x - state.mx) * follow
      state.my += (pointer.y - state.my) * follow
    }
    const target = engaged ? 1 : 0
    state.active += (target - state.active) * follow
    if (Math.abs(target - state.active) < 0.001) state.active = target

    render()
    const busy = motion > 0 || state.boost > 0 || state.active !== target || state.reveal < 1
    if (busy) raf = requestAnimationFrame(frame)
    else last = 0
  }

  function wake() {
    if (!raf && visible && !document.hidden) raf = requestAnimationFrame(frame)
  }

  function resize() {
    const w = Math.max(1, window.innerWidth)
    const h = Math.max(1, window.innerHeight)
    // 窄屏像素本来就密，DPR 再压一档，省移动端的填充率
    const cap = w < 700 ? 1.25 : (OPTIONS.dpr || 1.5)
    const ratio = Math.min(window.devicePixelRatio || 1, cap)
    canvas.width = Math.max(1, Math.round(w * ratio))
    canvas.height = Math.max(1, Math.round(h * ratio))
    render()
    wake()
  }

  function locate(e: PointerEvent) {
    pointer.inside = true
    pointer.x = e.clientX / Math.max(1, window.innerWidth)
    pointer.y = 1 - e.clientY / Math.max(1, window.innerHeight)
  }

  const onMove = (e: PointerEvent) => {
    locate(e)
    wake()
  }
  const onDown = (e: PointerEvent) => {
    if (reduce) return
    locate(e)
    state.boost = Math.min(1.6, state.boost + 1)
    wake()
  }
  const onLeave = () => {
    pointer.inside = false
    wake()
  }
  const onVis = () => {
    last = 0
    wake()
  }

  window.addEventListener('pointermove', onMove, { passive: true })
  window.addEventListener('pointerdown', onDown, { passive: true })
  document.documentElement.addEventListener('pointerleave', onLeave)
  document.addEventListener('visibilitychange', onVis)
  window.addEventListener('resize', resize, { passive: true })

  resize()
  if (!reduce) wake()

  let disposed = false
  return () => {
    if (disposed) return
    disposed = true
    if (raf) cancelAnimationFrame(raf)
    window.removeEventListener('pointermove', onMove)
    window.removeEventListener('pointerdown', onDown)
    document.documentElement.removeEventListener('pointerleave', onLeave)
    document.removeEventListener('visibilitychange', onVis)
    window.removeEventListener('resize', resize)
    gl.deleteBuffer(buffer)
    gl.deleteVertexArray(vao)
    gl.deleteProgram(program)
  }
}

function compile(gl: WebGL2RenderingContext): { program: WebGLProgram; uniforms: Uniforms } | null {
  const vs = gl.createShader(gl.VERTEX_SHADER)
  const fs = gl.createShader(gl.FRAGMENT_SHADER)
  const program = gl.createProgram()
  if (!vs || !fs || !program) return null

  gl.shaderSource(vs, VERTEX)
  gl.shaderSource(fs, FRAGMENT)
  gl.compileShader(vs)
  gl.compileShader(fs)
  if (!gl.getShaderParameter(fs, gl.COMPILE_STATUS)) {
    if (import.meta.env.DEV) console.warn('[galaxy] fragment shader:', gl.getShaderInfoLog(fs))
    return null
  }

  gl.attachShader(program, vs)
  gl.attachShader(program, fs)
  gl.bindAttribLocation(program, 0, 'aPosition')
  gl.linkProgram(program)
  gl.deleteShader(vs)
  gl.deleteShader(fs)

  if (!gl.getProgramParameter(program, gl.LINK_STATUS)) {
    if (import.meta.env.DEV) console.warn('[galaxy] link:', gl.getProgramInfoLog(program))
    return null
  }

  const uniforms: Uniforms = {}
  const total = gl.getProgramParameter(program, gl.ACTIVE_UNIFORMS) as number
  for (let i = 0; i < total; i += 1) {
    const info = gl.getActiveUniform(program, i)
    if (info) uniforms[info.name.replace('[0]', '')] = gl.getUniformLocation(program, info.name)
  }
  return { program, uniforms }
}
</script>

<style scoped>
/* 整层贴在视口最底，靠上下渐隐只在上半屏露出星场，正文区保持干净 */
.galaxy-layer {
  position: fixed;
  inset: 0;
  z-index: 0;
  display: block;
  width: 100%;
  height: 100%;
  pointer-events: none;
  opacity: 0.9;
  mask-image: linear-gradient(180deg, #000 0%, #000 42%, rgba(0, 0, 0, 0.55) 68%, transparent 96%);
  -webkit-mask-image: linear-gradient(180deg, #000 0%, #000 42%, rgba(0, 0, 0, 0.55) 68%, transparent 96%);
}

/* WebGL 不可用时不要留一块死黑 */
.galaxy-layer[data-webgl='off'] { display: none; }

@media (prefers-reduced-motion: reduce) {
  .galaxy-layer { opacity: 0.75; }
}
</style>
