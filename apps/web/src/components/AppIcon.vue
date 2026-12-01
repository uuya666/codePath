<script setup lang="ts">
/**
 * 统一图标组件：24 网格、currentColor 描边、圆头圆角、默认 1.8 线宽。
 * 所有界面图标都从这里取，避免再用 ★ → ← ✓ 之类的字体符号——那些会随字体
 * 回退改变粗细与基线位置，也无法统一颜色和尺寸。
 */
type IconName =
  | 'search'
  | 'trend'
  | 'calendar'
  | 'palette'
  | 'arrow-right'
  | 'arrow-left'
  | 'chevron-right'
  | 'chevron-down'
  | 'check'
  | 'heart'
  | 'close'
  | 'sun'
  | 'moon'
  | 'monitor'
  | 'notebook'
  | 'two-triangles'

withDefaults(defineProps<{ name: IconName; size?: number; stroke?: number; filled?: boolean }>(), {
  size: 16,
  stroke: 1.8,
  filled: false,
})

const PATHS: Record<IconName, string[]> = {
  /* 搜索：放大镜，圆心偏左上留出把手空间 */
  search: ['M11 3.8a7.2 7.2 0 0 1 0 14.4 7.2 7.2 0 0 1 0-14.4', 'M16.2 16.2 20.4 20.4'],
  /* 成长：上升折线 + 箭头，表示趋势/进阶，替代语义不符的 ★（收藏含义） */
  trend: ['M3.2 16.4 9.4 10.2 13.2 14 20.8 6.4', 'M15 6.4h5.8v5.8'],
  /* 日历 / 打卡 */
  calendar: [
    'M5 5.5h14a1.5 1.5 0 0 1 1.5 1.5v12A1.5 1.5 0 0 1 19 20.5H5A1.5 1.5 0 0 1 3.5 19V7A1.5 1.5 0 0 1 5 5.5Z',
    'M8 3.5v4',
    'M16 3.5v4',
    'M3.5 10h17',
  ],
  /* 主题 / 调色盘 */
  palette: [
    'M12 3.2a8.8 8.8 0 0 0 0 17.6c1.1 0 1.8-.9 1.8-1.8 0-.5-.2-.9-.5-1.2-.3-.3-.5-.7-.5-1.2a2 2 0 0 1 2-2h2.1A5.1 5.1 0 0 0 21.8 12 8.8 8.8 0 0 0 12 3.2Z',
    'M7.2 11.2a1.1 1.1 0 1 0 0-2.2 1.1 1.1 0 0 0 0 2.2Z',
    'M10.2 7.8a1.1 1.1 0 1 0 0-2.2 1.1 1.1 0 0 0 0 2.2Z',
    'M14.8 7.8a1.1 1.1 0 1 0 0-2.2 1.1 1.1 0 0 0 0 2.2Z',
    'M17.4 11.2a1.1 1.1 0 1 0 0-2.2 1.1 1.1 0 0 0 0 2.2Z',
  ],
  /* 前进 / 下一步 */
  'arrow-right': ['M4.5 12h14', 'M12.6 6.1 18.5 12l-5.9 5.9'],
  /* 返回 / 上一步 */
  'arrow-left': ['M19.5 12h-14', 'M11.4 6.1 5.5 12l5.9 5.9'],
  /* 列表行、卡片入口 */
  'chevron-right': ['M9.6 5.6 16 12l-6.4 6.4'],
  /* 折叠面板 */
  'chevron-down': ['M5.6 9.6 12 16l6.4-6.4'],
  /* 已选中 / 通过 */
  check: ['M4.8 12.6 9.4 17.2 19.2 7.2'],
  /* 收藏（filled 时实心） */
  heart: ['M12 20s-7-4.4-7-9.3A4 4 0 0 1 12 8a4 4 0 0 1 7 2.7C19 15.6 12 20 12 20Z'],
  /* 关闭 */
  close: ['M6.2 6.2 17.8 17.8', 'M17.8 6.2 6.2 17.8'],
  /* 浅色模式 */
  sun: [
    'M12 7.2a4.8 4.8 0 1 0 0 9.6 4.8 4.8 0 0 0 0-9.6Z',
    'M12 2.8v1.6',
    'M12 19.6v1.6',
    'M2.8 12h1.6',
    'M19.6 12h1.6',
    'M5.4 5.4l1.1 1.1',
    'M17.5 17.5l1.1 1.1',
    'M5.4 18.6l1.1-1.1',
    'M17.5 6.5l1.1-1.1',
  ],
  /* 深色模式 */
  moon: ['M18.4 14.2A7.2 7.2 0 0 1 9.8 5.6 7.4 7.4 0 1 0 18.4 14.2Z'],
  /* 跟随系统 */
  monitor: [
    'M4.2 5.5h15.6A1.7 1.7 0 0 1 21.5 7.2v8.2a1.7 1.7 0 0 1-1.7 1.7H4.2A1.7 1.7 0 0 1 2.5 15.4V7.2A1.7 1.7 0 0 1 4.2 5.5Z',
    'M8.5 20.5h7',
    'M12 17.1v3.4',
  ],
  /* 阅读笔记：带书脊与内页横线的笔记本 */
  notebook: [
    'M7.4 3.8h9.8A1.8 1.8 0 0 1 19 5.6v12.8a1.8 1.8 0 0 1-1.8 1.8H7.4',
    'M7.4 3.8A1.8 1.8 0 0 0 5.6 5.6v12.8a1.8 1.8 0 0 0 1.8 1.8',
    'M9.2 8.2h6.4',
    'M9.2 11.6h6.4',
    'M9.2 15h4.1',
  ],
  /* AI 问答入口：两个交叠三角形（IconPark `two-triangles` 的轮廓，48 网格坐标 × 0.5 落到 24 网格） */
  'two-triangles': ['M12 2 20.66 17H3.34Z', 'M12 22 20.66 7H3.34Z'],
}
</script>

<template>
  <svg
    class="app-icon"
    :width="size"
    :height="size"
    viewBox="0 0 24 24"
    :fill="filled ? 'currentColor' : 'none'"
    stroke="currentColor"
    :stroke-width="stroke"
    stroke-linecap="round"
    stroke-linejoin="round"
    aria-hidden="true"
    focusable="false"
  >
    <path v-for="d in PATHS[name]" :key="d" :d="d" />
  </svg>
</template>
