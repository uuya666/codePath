/**
 * 简历导入 / 导出。
 * HTML 导出版式对齐「程序员简历模板」（A4、章节 h2、列表圆点、打印隐藏工具栏）。
 */

const SECTION_ALIASES: Record<string, string[]> = {
  个人优势: ['个人优势', '个人摘要', '自我评价', '简介', 'summary', 'profile'],
  教育经历: ['教育经历', '教育背景', '教育', 'education'],
  专业技能: ['专业技能', '技能', '技术栈', 'skills'],
  项目经历: ['项目经历', '项目经验', '项目', 'projects'],
  实习经历: ['实习经历', '工作经历', '工作经验', '经历', 'experience'],
  荣誉证书: ['荣誉证书', '证书', '获奖', '其他', 'awards'],
}

export type ResumeExportPayload = {
  title: string
  content: string
  meta?: {
    name?: string
    phone?: string
    email?: string
    intention?: string
    salary?: string
    city?: string
    genderAge?: string
  }
}

export function downloadBlob(filename: string, blob: Blob) {
  const url = URL.createObjectURL(blob)
  const a = document.createElement('a')
  a.href = url
  a.download = filename
  a.rel = 'noopener'
  document.body.appendChild(a)
  a.click()
  a.remove()
  URL.revokeObjectURL(url)
}

export function exportResumeTxt(payload: ResumeExportPayload) {
  const name = safeFilename(payload.title || '简历')
  const body = `${payload.title}\n\n${payload.content || ''}`.trim() + '\n'
  downloadBlob(`${name}.txt`, new Blob([body], { type: 'text/plain;charset=utf-8' }))
}

export function exportResumeMd(payload: ResumeExportPayload) {
  const name = safeFilename(payload.title || '简历')
  const md = `# ${payload.title || '简历'}\n\n${toMarkdownBody(payload.content || '')}\n`
  downloadBlob(`${name}.md`, new Blob([md], { type: 'text/markdown;charset=utf-8' }))
}

export function exportResumeHtml(payload: ResumeExportPayload) {
  const name = safeFilename(payload.title || '简历')
  const html = buildResumeHtml(payload)
  downloadBlob(`${name}.html`, new Blob([html], { type: 'text/html;charset=utf-8' }))
}

/** 新窗口打开 A4 预览，便于打印转 PDF（不强制下载） */
export function openResumePreview(payload: ResumeExportPayload) {
  const html = buildResumeHtml(payload)
  const blob = new Blob([html], { type: 'text/html;charset=utf-8' })
  const url = URL.createObjectURL(blob)
  const w = window.open(url, '_blank', 'noopener')
  if (!w) {
    URL.revokeObjectURL(url)
    throw new Error('浏览器拦截了弹窗，请允许本站弹窗后再预览')
  }
  window.setTimeout(() => URL.revokeObjectURL(url), 60_000)
}

/** 按 README 章节约定检查待补项，供前端高亮 */
export function detectMissingFields(content: string): string[] {
  const text = (content || '').replace(/\r\n/g, '\n')
  const missing: string[] = []
  const has = (re: RegExp) => re.test(text)
  if (!has(/【个人优势】|个人优势|自我评价/)) missing.push('个人优势')
  if (!has(/【教育经历】|教育经历|教育背景/)) missing.push('教育经历')
  if (!has(/【专业技能】|专业技能|【技能】/)) missing.push('专业技能')
  if (!has(/【项目经历】|项目经历|项目经验/)) missing.push('项目经历')
  if (/待补充/.test(text)) missing.push('含「待补充」占位，投递前请替换')
  if (!/\d+\s*(ms|s|%|人|次|万|QPS|qps)/i.test(text) && has(/【项目经历】|项目/)) {
    missing.push('项目成果量化指标（metric）')
  }
  if (!/1[3-9]\d/.test(text) && !/@/.test(text)) missing.push('联系方式（电话或邮箱）')
  return missing
}

export function buildResumeHtml(payload: ResumeExportPayload): string {
  return buildResumeHtmlInternal(payload)
}

/** README 目标 JSON 的精简前端模型：抬头 + 常用章节纯文本 */
export type ResumeStructuredBasics = {
  name: string
  phone: string
  email: string
  intention: string
  salary: string
  city: string
  summary: string
  education: string
  skills: string
  projects: string
}

export function emptyResumeBasics(): ResumeStructuredBasics {
  return {
    name: '',
    phone: '',
    email: '',
    intention: '',
    salary: '',
    city: '',
    summary: '',
    education: '',
    skills: '',
    projects: '',
  }
}

/** 从纯文本正文抽出可编辑字段（不丢未映射章节） */
export function extractResumeBasics(content: string): ResumeStructuredBasics {
  const parsed = parsePlainResume(content || '')
  return {
    name: parsed.name || '',
    phone: parsed.phone || '',
    email: parsed.email || '',
    intention: parsed.intention || '',
    salary: parsed.salary || '',
    city: parsed.city || '',
    summary: (parsed.sections['个人优势'] || '').trim(),
    education: (parsed.sections['教育经历'] || '').trim(),
    skills: (parsed.sections['专业技能'] || '').trim(),
    projects: (parsed.sections['项目经历'] || '').trim(),
  }
}

/** 把结构化字段写回【章节】正文；保留实习/荣誉/其他未编辑章节 */
export function applyResumeBasics(content: string, basics: ResumeStructuredBasics): string {
  const parsed = parsePlainResume(content || '')
  const contactLines = [
    basics.phone?.trim() && `电话：${basics.phone.trim()}`,
    basics.email?.trim() && `邮箱：${basics.email.trim()}`,
    basics.intention?.trim() && `求职意向：${basics.intention.trim()}`,
    basics.salary?.trim() && `期望薪资：${basics.salary.trim()}`,
    basics.city?.trim() && `期望城市：${basics.city.trim()}`,
  ].filter(Boolean) as string[]

  const parts: string[] = []
  if (basics.name?.trim()) {
    parts.push(`【姓名】\n${basics.name.trim()}`)
  }
  if (contactLines.length) {
    parts.push(`【联系与意向】\n${contactLines.join('\n')}`)
  }

  const sectionMap: Record<string, string> = {
    个人优势: basics.summary?.trim() || '',
    教育经历: basics.education?.trim() || '',
    专业技能: basics.skills?.trim() || '',
    项目经历: basics.projects?.trim() || '',
    实习经历: (parsed.sections['实习经历'] || '').trim(),
    荣誉证书: (parsed.sections['荣誉证书'] || '').trim(),
  }
  for (const key of ORDERED_SECTIONS) {
    const body = sectionMap[key]
    if (body) parts.push(`【${key}】\n${body}`)
  }
  if (parsed.leftover?.trim()) {
    parts.push(parsed.leftover.trim())
  }
  return parts.join('\n\n').trim()
}

export async function importResumeFile(file: File): Promise<{ title: string; content: string }> {
  const raw = await file.text()
  const lower = file.name.toLowerCase()
  if (lower.endsWith('.html') || lower.endsWith('.htm') || looksLikeHtml(raw)) {
    return parseResumeHtml(raw, file.name)
  }
  if (lower.endsWith('.md') || lower.endsWith('.markdown')) {
    return parseResumeMarkdown(raw, file.name)
  }
  // .txt / 其它纯文本
  const title = file.name.replace(/\.[^.]+$/, '') || '导入的简历'
  return { title, content: raw.replace(/\r\n/g, '\n').trim() }
}

function looksLikeHtml(s: string) {
  return /<\s*html[\s>]/i.test(s) || /<\s*body[\s>]/i.test(s) || /<\s*h1[\s>]/i.test(s)
}

function parseResumeMarkdown(raw: string, filename: string) {
  const text = raw.replace(/\r\n/g, '\n').trim()
  const m = text.match(/^#\s+(.+)\n([\s\S]*)$/)
  if (m) {
    return { title: m[1].trim(), content: m[2].trim() }
  }
  return {
    title: filename.replace(/\.[^.]+$/, '') || '导入的简历',
    content: text,
  }
}

export function parseResumeHtml(html: string, filename = '简历.html'): { title: string; content: string } {
  const doc = new DOMParser().parseFromString(html, 'text/html')
  const page = doc.querySelector('main.page, .page, main') || doc.body
  const h1 = page.querySelector('h1')?.textContent?.trim() || ''
  const metaLines = [...page.querySelectorAll('.meta')]
    .map((el) => el.textContent?.replace(/\s+/g, ' ').trim() || '')
    .filter(Boolean)

  const parts: string[] = []
  if (h1) parts.push(`【姓名】\n${h1}`)
  if (metaLines.length) parts.push(`【联系与意向】\n${metaLines.join('\n')}`)

  const sections = page.querySelectorAll('section')
  if (sections.length) {
    sections.forEach((sec) => {
      const title = sec.querySelector('h2')?.textContent?.trim() || '章节'
      const body = sectionToText(sec)
      if (body) parts.push(`【${title}】\n${body}`)
    })
  } else {
    const clone = page.cloneNode(true) as HTMLElement
    clone.querySelectorAll('script, style, .toolbar, .tips').forEach((n) => n.remove())
    const plain = (clone.textContent || '').replace(/\n{3,}/g, '\n\n').trim()
    if (plain) parts.push(plain)
  }

  return {
    title: h1 ? `${h1} · 简历` : filename.replace(/\.[^.]+$/, '') || '导入的简历',
    content: parts.join('\n\n').trim(),
  }
}

function sectionToText(sec: Element): string {
  const lines: string[] = []
  const walk = (el: Element) => {
    if (el.matches('h2')) return
    if (el.matches('ul.list, ul')) {
      el.querySelectorAll(':scope > li').forEach((li) => {
        const t = li.textContent?.replace(/\s+/g, ' ').trim()
        if (t) lines.push(`- ${t}`)
      })
      return
    }
    if (el.matches('.row, .block-head, .skill, .kv, .block-title')) {
      const t = el.textContent?.replace(/\s+/g, ' ').trim()
      if (t) lines.push(t)
      return
    }
    if (el.matches('.block')) {
      ;[...el.children].forEach((c) => walk(c as Element))
      return
    }
  }
  ;[...sec.children].forEach((c) => {
    if ((c as Element).matches('h2')) return
    walk(c as Element)
  })
  // fallback
  if (!lines.length) {
    const clone = sec.cloneNode(true) as HTMLElement
    clone.querySelector('h2')?.remove()
    return (clone.textContent || '').replace(/\s+\n/g, '\n').replace(/\n{3,}/g, '\n\n').trim()
  }
  return lines.join('\n')
}

function toMarkdownBody(content: string) {
  return content
    .replace(/\r\n/g, '\n')
    .replace(/【([^】]+)】/g, '## $1')
    .trim()
}

function buildResumeHtmlInternal(payload: ResumeExportPayload): string {
  const parsed = parsePlainResume(payload.content || '')
  const name =
    payload.meta?.name ||
    parsed.name ||
    guessNameFromTitle(payload.title) ||
    '姓名'
  const meta1 =
    payload.meta?.genderAge ||
    parsed.contactLine ||
    '性别｜年龄｜电话｜邮箱'
  const meta2 =
    [
      payload.meta?.intention || parsed.intention,
      payload.meta?.salary || parsed.salary,
      payload.meta?.city || parsed.city,
    ]
      .filter(Boolean)
      .join('｜') || '求职意向｜期望薪资｜期望城市'

  const phone = payload.meta?.phone || parsed.phone
  const email = payload.meta?.email || parsed.email

  const sectionsHtml = ORDERED_SECTIONS.map((key) => {
    const body = parsed.sections[key]
    if (!body?.trim()) return ''
    return `  <section>\n    <h2>${escapeHtml(key)}</h2>\n${renderSectionBody(key, body)}\n  </section>`
  })
    .filter(Boolean)
    .join('\n\n')

  const leftover = parsed.leftover.trim()
  const extra = leftover
    ? `  <section>\n    <h2>其他</h2>\n${renderBullets(leftover)}\n  </section>`
    : ''

  return `<!DOCTYPE html>
<html lang="zh-CN">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>${escapeHtml(payload.title || name + ' - 简历')}</title>
<style>
${RESUME_HTML_CSS}
</style>
</head>
<body>
<div class="toolbar">
  <button type="button" onclick="window.print()">打印 / 导出 PDF</button>
  <span>由 CodePath 导出 · 灰字请替换为真实信息后投递</span>
</div>
<main class="page">
  <header class="head">
    <div class="photo" aria-hidden="true">
      <svg viewBox="0 0 100 112" xmlns="http://www.w3.org/2000/svg" role="img" aria-label="证件照占位">
        <rect width="100" height="112" fill="#e8f3f8"/>
        <circle cx="50" cy="42" r="18" fill="#b9cee0"/>
        <path d="M50 65c17 0 30 12 30 27v20H20V92c0-15 13-27 30-27z" fill="#b9cee0"/>
      </svg>
      <span class="photo-hint">替换照片</span>
    </div>
    <h1>${escapeHtml(name)}</h1>
    <div class="meta">${formatMetaLine(meta1, phone, email)}</div>
    <div class="meta">${escapeHtml(meta2)}</div>
  </header>
${sectionsHtml}
${extra}
</main>
<div class="tips">
  <strong>使用说明</strong>
  <ol>
    <li>模板中姓名、电话、邮箱、学校、公司及项目数据请逐项核对，勿保留「待补充」。</li>
    <li>可用浏览器「打印 → 另存为 PDF」导出；建议文件名「姓名-岗位-届别.pdf」。</li>
    <li>整份尽量控制在一页；内容多时优先压缩个人优势与早期项目。</li>
  </ol>
</div>
</body>
</html>
`
}

const ORDERED_SECTIONS = ['个人优势', '教育经历', '专业技能', '项目经历', '实习经历', '荣誉证书'] as const

type ParsedPlain = {
  name?: string
  contactLine?: string
  phone?: string
  email?: string
  intention?: string
  salary?: string
  city?: string
  sections: Record<string, string>
  leftover: string
}

function parsePlainResume(content: string): ParsedPlain {
  const text = content.replace(/\r\n/g, '\n').trim()
  const sections: Record<string, string> = {}
  const leftoverParts: string[] = []

  // Split by 【标题】 or ## 标题 or 纯标题行
  const chunks = splitSections(text)
  for (const chunk of chunks) {
    const canon = canonicalizeSection(chunk.title)
    if (canon === '姓名') {
      sections._name = chunk.body
      continue
    }
    if (canon === '联系与意向') {
      sections._contact = chunk.body
      continue
    }
    if (canon && ORDERED_SECTIONS.includes(canon as (typeof ORDERED_SECTIONS)[number])) {
      sections[canon] = (sections[canon] ? sections[canon] + '\n' : '') + chunk.body
    } else if (chunk.title || chunk.body) {
      leftoverParts.push([chunk.title, chunk.body].filter(Boolean).join('\n'))
    }
  }

  const name = (sections._name || '').split('\n')[0]?.trim()
  const contactLine = (sections._contact || '').split('\n').map((l) => l.trim()).filter(Boolean).join('｜')
  const phone = (content.match(/1[3-9]\d[\s-]?\d{4}[\s-]?\d{4}/) || [])[0]
  const email = (content.match(/[A-Z0-9._%+-]+@[A-Z0-9.-]+\.[A-Z]{2,}/i) || [])[0]
  const intention = (content.match(/求职意向[：:]\s*([^\n｜|]+)/) || [])[1]?.trim()
  const salary = (content.match(/期望薪资[：:]\s*([^\n｜|]+)/) || [])[1]?.trim()
  const city = (content.match(/期望城市[：:]\s*([^\n｜|]+)/) || [])[1]?.trim()

  delete sections._name
  delete sections._contact

  return {
    name,
    contactLine,
    phone,
    email,
    intention,
    salary,
    city,
    sections,
    leftover: leftoverParts.join('\n\n'),
  }
}

function splitSections(text: string): { title: string; body: string }[] {
  const lines = text.split('\n')
  const out: { title: string; body: string }[] = []
  let curTitle = ''
  let curBody: string[] = []

  const flush = () => {
    out.push({ title: curTitle, body: curBody.join('\n').trim() })
    curBody = []
  }

  for (const line of lines) {
    const bracket = line.match(/^【\s*([^】]+)\s*】\s*$/)
    const md = line.match(/^##\s+(.+)\s*$/)
    const plain = line.match(
      /^(个人优势|个人摘要|自我评价|教育经历|教育背景|专业技能|技能|项目经历|项目经验|实习经历|工作经历|荣誉证书|证书|其他)\s*$/,
    )
    const title = bracket?.[1] || md?.[1] || plain?.[1]
    if (title) {
      if (curTitle || curBody.length) flush()
      curTitle = title.trim()
      continue
    }
    curBody.push(line)
  }
  if (curTitle || curBody.length) flush()
  return out
}

function canonicalizeSection(title: string): string | null {
  const t = title.trim().toLowerCase()
  if (!t) return null
  if (t === '姓名' || t === 'name') return '姓名'
  if (t.includes('联系') || t.includes('意向')) return '联系与意向'
  for (const [canon, aliases] of Object.entries(SECTION_ALIASES)) {
    if (aliases.some((a) => t === a.toLowerCase() || t.includes(a.toLowerCase()))) return canon
  }
  return title.trim()
}

function renderSectionBody(section: string, body: string): string {
  if (section === '专业技能') {
    const rows = body
      .split('\n')
      .map((l) => l.trim())
      .filter(Boolean)
      .map((l) => {
        const m = l.match(/^(?:[-•·]\s*)?([^：:]+)[：:]\s*(.+)$/)
        if (m) {
          return `    <div class="skill"><div class="k">${escapeHtml(m[1].trim())}</div><div class="v">${escapeHtml(m[2].trim())}</div></div>`
        }
        return null
      })
      .filter(Boolean)
    if (rows.length) return rows.join('\n')
  }
  if (section === '教育经历') {
    const lines = body.split('\n').map((l) => l.trim()).filter(Boolean)
    if (lines.length) {
      const head = lines[0]
      const rest = lines.slice(1).join('；')
      return `    <div class="row"><div><span class="org">${escapeHtml(head)}</span></div></div>${
        rest ? `\n    <div class="kv">${escapeHtml(rest)}</div>` : ''
      }`
    }
  }
  return renderBullets(body)
}

function renderBullets(body: string): string {
  const items = body
    .split('\n')
    .map((l) => l.replace(/^[-•·*\d)+、.\s]+/, '').trim())
    .filter(Boolean)
  if (!items.length) return `    <p class="hint">（待补充）</p>`
  return `    <ul class="list">\n${items.map((i) => `      <li>${escapeHtml(i)}</li>`).join('\n')}\n    </ul>`
}

function formatMetaLine(meta1: string, phone?: string, email?: string) {
  let s = escapeHtml(meta1)
  if (phone && !s.includes(phone)) s += `｜${escapeHtml(phone)}`
  if (email && !s.includes(email)) s += `｜${escapeHtml(email)}`
  return s.replace(/\|/g, '<span class="bar">|</span>')
}

function guessNameFromTitle(title?: string) {
  if (!title) return ''
  const m = title.match(/^([\u4e00-\u9fa5]{2,4})/)
  return m?.[1] || ''
}

function safeFilename(name: string) {
  return name.replace(/[\\/:*?"<>|]+/g, '_').slice(0, 60) || '简历'
}

function escapeHtml(s: string) {
  return s
    .replace(/&/g, '&amp;')
    .replace(/</g, '&lt;')
    .replace(/>/g, '&gt;')
    .replace(/"/g, '&quot;')
}

/** 与下载模板一致的 A4 样式（压缩保留关键规则） */
const RESUME_HTML_CSS = `
  :root {
    --ink: #1a1a1a; --body: #333; --meta: #5a5a5a; --muted: #8c8c8c;
    --faint: #adadad; --line: #e6e6e6; --tag: #5b7f9e; --photo-bg: #e8f3f8;
  }
  * { box-sizing: border-box; }
  body {
    margin: 0; background: #eef0f2; color: var(--body);
    font-family: "Microsoft YaHei", "PingFang SC", "Hiragino Sans GB", -apple-system, "Segoe UI", sans-serif;
    font-size: 13px; line-height: 1.72; -webkit-font-smoothing: antialiased;
  }
  .toolbar {
    max-width: 210mm; margin: 20px auto 10px; display: flex; flex-wrap: wrap;
    justify-content: space-between; align-items: center; gap: 10px;
    font-size: 12px; color: var(--muted);
  }
  .toolbar button {
    font: inherit; font-size: 12px; color: #fff; background: #2b2b2b;
    border: 0; border-radius: 6px; padding: 8px 16px; cursor: pointer;
  }
  .toolbar button:hover { background: #000; }
  .page {
    width: 210mm; min-height: 297mm; margin: 0 auto 30px;
    padding: 15mm 17mm 14mm; background: #fff;
    box-shadow: 0 2px 14px rgba(0,0,0,.08);
  }
  .head { position: relative; text-align: center; padding: 2px 0 4px; }
  .head h1 {
    margin: 0 0 10px; font-size: 26px; font-weight: 700;
    letter-spacing: 3px; color: var(--ink);
  }
  .meta { font-size: 12.5px; color: var(--meta); line-height: 1.95; }
  .meta .bar { display: inline-block; margin: 0 9px; color: #cfcfcf; }
  .photo {
    position: absolute; top: 0; right: 0; width: 26mm; height: 29mm;
    background: var(--photo-bg); border-radius: 2px; overflow: hidden;
  }
  .photo svg { width: 100%; height: 100%; display: block; }
  .photo-hint {
    position: absolute; left: 0; right: 0; bottom: 3px; text-align: center;
    font-size: 9px; color: #8aa8bb; letter-spacing: .08em;
  }
  h2 {
    margin: 21px 0 9px; padding-bottom: 5px; font-size: 15.5px; font-weight: 700;
    letter-spacing: .06em; color: var(--ink); border-bottom: 1px solid var(--line);
  }
  p { margin: 0; }
  ul.list { margin: 2px 0 0; padding: 0; list-style: none; }
  ul.list li { position: relative; padding-left: 14px; margin: 3px 0; }
  ul.list li::before {
    content: ""; position: absolute; left: 3px; top: .74em;
    width: 4px; height: 4px; border-radius: 50%; background: #b3b3b3;
  }
  .row {
    display: flex; justify-content: space-between; align-items: baseline;
    gap: 16px; padding: 3px 0;
  }
  .row .org { font-size: 13.6px; font-weight: 700; color: var(--ink); }
  .kv { margin-top: 2px; font-size: 12.5px; color: #6b6b6b; }
  .skill {
    display: grid; grid-template-columns: 82px 1fr; gap: 0 8px; padding: 1px 0;
  }
  .skill .k { font-weight: 700; color: var(--ink); font-size: 12.8px; }
  .skill .v { color: var(--body); }
  .hint { color: var(--faint); font-style: italic; }
  .tips {
    max-width: 210mm; margin: 0 auto 40px; padding: 14px 18px;
    background: #fff; border: 1px solid #e2e2e2; border-radius: 8px;
    font-size: 12px; color: #555;
  }
  .tips strong { display: block; margin-bottom: 6px; color: var(--ink); }
  .tips ol { margin: 0; padding-left: 18px; }
  @media print {
    body { background: #fff; -webkit-print-color-adjust: exact; print-color-adjust: exact; }
    .toolbar, .tips { display: none !important; }
    .page { width: auto; min-height: 0; margin: 0; padding: 0; box-shadow: none; }
    @page { size: A4; margin: 15mm 16mm; }
  }
`
