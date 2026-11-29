/** 内容域分块图标：本地高质量矢量（源自 Simple Icons，品牌色着色） */
const KNOWN = new Set([
  'frontend',
  'backend',
  'interview',
  'api',
  'middleware',
  'ops',
  'testing',
  'ai',
  'default',
])

export function categoryIconSrc(code?: string | null): string {
  const key = (code || 'default').toLowerCase()
  const file = KNOWN.has(key) ? key : 'default'
  return `/icons/categories/${file}.svg`
}
