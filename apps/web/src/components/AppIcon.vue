<script setup lang="ts">
/**
 * 统一图标组件：24 网格、currentColor 描边、圆头圆角、默认 1.8 线宽。
 * 所有界面图标都从这里取，避免再用 ★ → ← ✓ 之类的字体符号——那些会随字体
 * 回退改变粗细与基线位置，也无法统一颜色和尺寸。
 */
type IconName =
  | 'search'
  | 'trend'
  | 'arrow-right'
  | 'arrow-left'
  | 'chevron-right'
  | 'chevron-down'
  | 'check'
  | 'heart'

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
