/**
 * 课时图示：把 assets/diagrams 下的 SVG 作为字符串内联进页面。
 *
 * 为什么不走 <img>：图示里所有颜色都是 CSS 变量（--dg-*），
 * 只有内联进 DOM 才能继承当前主题；<img> 里的 SVG 是独立文档，
 * 拿不到父页面的变量，深浅色就没法跟随。
 *
 * 约定：content_block.block_type = 'FIGURE'，body_md 存这里的 key，title 存图注。
 */
const modules = import.meta.glob('../assets/diagrams/*.svg', {
  query: '?raw',
  import: 'default',
  eager: true,
}) as Record<string, string>

const DIAGRAMS: Record<string, string> = {}
for (const [path, svg] of Object.entries(modules)) {
  const key = path.split('/').pop()?.replace('.svg', '') || ''
  if (key) DIAGRAMS[key] = svg as string
}

export const diagramKeys = Object.keys(DIAGRAMS).sort()

export function diagramSvg(key?: string | null): string {
  if (!key) return ''
  return DIAGRAMS[key.trim()] || ''
}
