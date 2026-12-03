<script setup lang="ts">
/**
 * 语言标记：把「所有语言都用一个 <>」换成带各自识别色的字母标记。
 *
 * 为什么不画官方 logo：13 套 logo 里能用手绘描边还原的不到一半（Python 双蛇、Go 地鼠、
 * Swift 雨燕都得靠面片叠出来），剩下几个只能写“C++”“PHP”这种文字，
 * 混在一起风格必然参差。字母标记的好处是同一套骨架、同一个光学尺寸，
 * 语言名本来就在右侧，标记只承担「一眼区分」而不是「教会你认 logo」。
 *
 * 配色只用一支强调色，其余全部用 color-mix 从主题令牌里推：
 * 底 = 16~20% 强调色 + 面板色，字 = 38~42% 强调色 + 墨色。
 * 这样深浅两套主题各自算出可用对比度（都 > 7:1），不用为每个语言准备两套色值，
 * 也不会出现「某个颜色在深色下看不清」这种逐个排查的麻烦。
 */
withDefaults(defineProps<{ mark: string; accent: string; size?: number }>(), { size: 32 })
</script>

<template>
  <span
    class="lang-mark"
    :class="`lang-mark--${mark.length}`"
    :style="{ '--lm-accent': accent, '--lm-size': `${size}px` }"
    aria-hidden="true"
  >
    {{ mark }}
  </span>
</template>

<style scoped>
.lang-mark {
  width: var(--lm-size, 32px);
  height: var(--lm-size, 32px);
  flex: none;
  display: inline-grid;
  place-items: center;
  border-radius: 9px;
  background: color-mix(in srgb, var(--lm-accent) 15%, var(--panel));
  border: 1px solid color-mix(in srgb, var(--lm-accent) 30%, var(--line));
  color: color-mix(in srgb, var(--lm-accent) 38%, var(--ink));
  font-family: var(--font-mono);
  font-size: 11.5px;
  font-weight: 700;
  line-height: 1;
  letter-spacing: -0.03em;
  font-variant-ligatures: none;
  user-select: none;
  /* 等宽字体的字身在网格里偏下 0.5px，深色底上这点偏移看得出来 */
  padding-bottom: 0.5px;
}
/* 三字标记（C++ / SQL / PHP）降一档字号，左右才留得住气口 */
.lang-mark--3 {
  font-size: 9.5px;
  letter-spacing: -0.05em;
}
.lang-mark--1 {
  font-size: 13px;
}
/* 深色主题：底抬到 20%，字往白里再混 4 个点，避免彩色小字在深空底上发闷 */
html[data-theme='dark'] .lang-mark {
  background: color-mix(in srgb, var(--lm-accent) 20%, var(--panel));
  border-color: color-mix(in srgb, var(--lm-accent) 36%, var(--line));
  color: color-mix(in srgb, var(--lm-accent) 42%, var(--ink));
}
</style>
