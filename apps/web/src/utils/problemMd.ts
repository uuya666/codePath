/**
 * 题面 Markdown 的极简渲染：只覆盖题库实际用到的语法
 * （段落 / 一~三级标题 / 无序列表 / 围栏代码块 / 行内 code、bold）。
 * 全量 Markdown 解析器不值得为这点语法引入依赖；先转义再拼标签，避免 XSS。
 */
export function renderProblemMd(raw: string): string {
  const text = normalizeBreaks(raw || '').trim()
  if (!text) return ''
  const esc = (s: string) => s.replace(/&/g, '&amp;').replace(/</g, '&lt;').replace(/>/g, '&gt;')
  const parts: string[] = []
  let i = 0
  const lines = text.split('\n')
  while (i < lines.length) {
    const line = lines[i]
    if (line.startsWith('```')) {
      const lang = esc(line.slice(3).trim())
      const buf: string[] = []
      i++
      while (i < lines.length && !lines[i].startsWith('```')) {
        buf.push(lines[i])
        i++
      }
      parts.push(`<pre class="md-code"><code class="lang-${lang}">${esc(buf.join('\n'))}</code></pre>`)
      i++
      continue
    }
    if (/^#{1,3}\s+/.test(line)) {
      const level = line.match(/^#+/)![0].length
      parts.push(`<h${level}>${inlineMd(esc(line.replace(/^#{1,3}\s+/, '')))}</h${level}>`)
      i++
      continue
    }
    if (/^[-*]\s+/.test(line)) {
      const items: string[] = []
      while (i < lines.length && /^[-*]\s+/.test(lines[i])) {
        items.push(`<li>${inlineMd(esc(lines[i].replace(/^[-*]\s+/, '')))}</li>`)
        i++
      }
      parts.push(`<ul>${items.join('')}</ul>`)
      continue
    }
    if (!line.trim()) {
      i++
      continue
    }
    const para: string[] = []
    while (
      i < lines.length &&
      lines[i].trim() &&
      !/^#{1,3}\s+/.test(lines[i]) &&
      !/^[-*]\s+/.test(lines[i]) &&
      !lines[i].startsWith('```')
    ) {
      para.push(lines[i])
      i++
    }
    parts.push(`<p>${inlineMd(esc(para.join('\n')))}</p>`)
  }
  return parts.join('')
}

function inlineMd(s: string) {
  return s
    .replace(/`([^`]+)`/g, '<code>$1</code>')
    .replace(/\*\*([^*]+)\*\*/g, '<strong>$1</strong>')
    .replace(/\n/g, '<br>')
}

/**
 * 题库里部分题面的换行被存成了字面 `\n`（反斜杠 + n），直接渲染会连成一行、
 * 粗体标记也失效。这里还原成真换行，但跳过围栏代码块——示例代码里的 `\n`
 * 是给人看的字符串字面量，不能动。
 */
export function normalizeBreaks(raw: string): string {
  return raw
    .replace(/\r\n/g, '\n')
    .split(/(```[\s\S]*?```)/g)
    .map((seg, i) => (i % 2 === 1 ? seg : seg.replace(/\\n/g, '\n')))
    .join('')
}
