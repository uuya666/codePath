/**
 * 轻量 Markdown 渲染（集训营物料在线预览用）。
 * 只支持常用子集：标题 / 段落 / 引用 / 表格 / 列表 /  fenced 代码 / 行内代码 / 粗体 / 链接。
 * 先整体转义 HTML 再做结构化拼装，不引入第三方依赖，杜绝 XSS。
 */

function escapeHtml(s: string): string {
  return s
    .replace(/&/g, '&amp;')
    .replace(/</g, '&lt;')
    .replace(/>/g, '&gt;')
    .replace(/"/g, '&quot;')
}

function inline(s: string): string {
  return s
    .replace(/`([^`]+)`/g, '<code>$1</code>')
    .replace(/\*\*([^*]+)\*\*/g, '<strong>$1</strong>')
    .replace(
      /\[([^\]]+)\]\((https?:\/\/[^)\s]+)\)/g,
      '<a href="$2" target="_blank" rel="noopener noreferrer">$1</a>',
    )
}

function splitRow(line: string): string[] {
  return line
    .trim()
    .replace(/^\|/, '')
    .replace(/\|$/, '')
    .split('|')
    .map((c) => c.trim())
}

export function renderMarkdown(src: string): string {
  const text = escapeHtml(String(src ?? '').replace(/\r\n?/g, '\n'))
  const codes: string[] = []
  const withTokens = text.replace(/```([^\n`]*)\n([\s\S]*?)```/g, (_m, lang: string, code: string) => {
    const cls = lang.trim() ? ` class="lang-${lang.trim().replace(/[^\w-]/g, '')}"` : ''
    codes.push(`<pre class="md-code"><code${cls}>${code.replace(/\n$/, '')}</code></pre>`)
    return `\u0000CODE${codes.length - 1}\u0000`
  })
  const lines = withTokens.split('\n')
  const out: string[] = []
  let i = 0
  while (i < lines.length) {
    const line = lines[i]
    const token = line.match(/^\u0000CODE(\d+)\u0000$/)
    if (token) {
      out.push(codes[Number(token[1])])
      i++
      continue
    }
    if (!line.trim()) {
      i++
      continue
    }
    const h = line.match(/^(#{1,4})\s+(.*)$/)
    if (h) {
      const n = h[1].length
      out.push(`<h${n}>${inline(h[2])}</h${n}>`)
      i++
      continue
    }
    if (/^(-{3,}|\*{3,})$/.test(line.trim())) {
      out.push('<hr />')
      i++
      continue
    }
    if (line.startsWith('&gt;')) {
      const buf: string[] = []
      while (i < lines.length && lines[i].startsWith('&gt;')) {
        buf.push(lines[i].replace(/^&gt;\s?/, ''))
        i++
      }
      out.push(`<blockquote>${buf.map(inline).join('<br />')}</blockquote>`)
      continue
    }
    if (
      line.trimStart().startsWith('|')
      && i + 1 < lines.length
      && /^\s*\|[\s:|-]+\|\s*$/.test(lines[i + 1])
    ) {
      const header = splitRow(line)
      i += 2
      const rows: string[][] = []
      while (i < lines.length && lines[i].trimStart().startsWith('|')) {
        rows.push(splitRow(lines[i]))
        i++
      }
      out.push(
        '<div class="md-table-wrap"><table class="md-table"><thead><tr>'
        + header.map((c) => `<th>${inline(c)}</th>`).join('')
        + '</tr></thead><tbody>'
        + rows.map((r) => '<tr>' + r.map((c) => `<td>${inline(c)}</td>`).join('') + '</tr>').join('')
        + '</tbody></table></div>',
      )
      continue
    }
    if (/^\s*([-*]|\d+\.)\s+/.test(line)) {
      const ordered = /^\s*\d+\./.test(line)
      const items: string[] = []
      while (i < lines.length && /^\s*([-*]|\d+\.)\s+/.test(lines[i])) {
        items.push(lines[i].replace(/^\s*([-*]|\d+\.)\s+/, ''))
        i++
      }
      const tag = ordered ? 'ol' : 'ul'
      out.push(`<${tag}>${items.map((it) => `<li>${inline(it)}</li>`).join('')}</${tag}>`)
      continue
    }
    const buf: string[] = [line]
    i++
    while (
      i < lines.length
      && lines[i].trim()
      && !/^(#{1,4}\s|&gt;|\s*([-*]|\d+\.)\s|\s*\||\u0000CODE)/.test(lines[i])
      && !/^(-{3,}|\*{3,})$/.test(lines[i].trim())
    ) {
      buf.push(lines[i])
      i++
    }
    out.push(`<p>${buf.map(inline).join('<br />')}</p>`)
  }
  return out.join('\n')
}