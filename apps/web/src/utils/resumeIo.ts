/**
 * 简历导入 / 导出。
 * HTML 导出版式对齐「程序员简历模板」（A4、章节 h2、列表圆点、打印隐藏工具栏）。
 */

import { downloadBlob, safeFilename } from './download'
import { buildDocxBlob } from './docx'
import type { DocxBlock } from './docx'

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

export function exportResumeTxt(payload: ResumeExportPayload) {
  const name = safeFilename(payload.title || '简历', '简历')
  const body = `${payload.title}\n\n${payload.content || ''}`.trim() + '\n'
  downloadBlob(`${name}.txt`, new Blob([body], { type: 'text/plain;charset=utf-8' }))
}

export function exportResumeMd(payload: ResumeExportPayload) {
  const name = safeFilename(payload.title || '简历', '简历')
  const md = `# ${payload.title || '简历'}\n\n${toMarkdownBody(payload.content || '')}\n`
  downloadBlob(`${name}.md`, new Blob([md], { type: 'text/markdown;charset=utf-8' }))
}

export function exportResumeHtml(payload: ResumeExportPayload) {
  const name = safeFilename(payload.title || '简历', '简历')
  const html = buildResumeHtml(payload)
  downloadBlob(`${name}.html`, new Blob([html], { type: 'text/html;charset=utf-8' }))
}

/**
 * 导出 Word（.docx）。
 *
 * 这里生成真正的 OOXML 包（见 utils/docx.ts），而不是「HTML 改后缀存成 .doc」。
 * 后者扩展名、MIME、内部结构三者不一致：Word 会警告「文件格式与扩展名不匹配」，
 * 系统还可能把 .doc 关联到浏览器/记事本，打开就是一屏 HTML 源码。
 */
export function exportResumeWord(payload: ResumeExportPayload) {
  const name = safeFilename(payload.title || '简历', '简历')
  downloadBlob(`${name}.docx`, buildResumeDocx(payload))
}

/**
 * 导出 PDF：新窗口打开排版好的 A4 页面并自动唤起打印，
 * 由浏览器打印引擎输出（中文与文字均可选中、可搜索，比截图转 PDF 更适合投递）。
 */
export function exportResumePdf(payload: ResumeExportPayload) {
  const html = buildResumeHtml(payload).replace(
    '</body>',
    `<script>
window.addEventListener('load', function () {
  setTimeout(function () { window.focus(); window.print() }, 400)
})
</script>
</body>`,
  )
  const url = URL.createObjectURL(new Blob([html], { type: 'text/html;charset=utf-8' }))
  const w = window.open(url, '_blank')
  if (!w) {
    URL.revokeObjectURL(url)
    throw new Error('浏览器拦截了弹窗，请允许本站弹窗后再导出 PDF')
  }
  window.setTimeout(() => URL.revokeObjectURL(url), 60_000)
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

/** 简历正文 → docx 段落模型：抬头 + 六个标准章节 + 未归类内容 */
export function buildResumeDocx(payload: ResumeExportPayload): Blob {
  const parsed = parsePlainResume(payload.content || '')
  const name =
    payload.meta?.name || parsed.name || guessNameFromTitle(payload.title) || '姓名'
  // 抬头第一行只留联系方式：原先把整条「联系与意向」压进来，字段一多就折成两行
  const contactFallback = compactContactLine(payload.meta?.genderAge || parsed.contactLine) || '性别｜年龄｜电话｜邮箱'
  const meta1 =
    [parsed.phone && `电话：${parsed.phone}`, parsed.email && `邮箱：${parsed.email}`]
      .filter(Boolean)
      .join('｜') || contactFallback
  const meta2 =
    [
      payload.meta?.intention || parsed.intention,
      payload.meta?.salary || parsed.salary,
      payload.meta?.city || parsed.city,
    ]
      .filter(Boolean)
      .join('｜') || '求职意向｜期望薪资｜期望城市'
  // Word 版没有「基本信息」网格，把模板里那几格（出生年月 / 民族 / 政治面貌 / 毕业院校 / 学历）
  // 单独并成一行抬头，避免这些信息在 .docx 里整块消失
  const eduHead = parseEducationHead(parsed.sections['教育经历'] || '')
  const meta3 = [
    parsed.birth && `出生年月：${parsed.birth}`,
    parsed.nation && `民族：${parsed.nation}`,
    parsed.political && `政治面貌：${parsed.political}`,
    (parsed.school || eduHead.school) && `毕业院校：${parsed.school || eduHead.school}`,
    (parsed.degree || eduHead.degree) && `学历：${parsed.degree || eduHead.degree}`,
  ]
    .filter(Boolean)
    .join('｜')

  const blocks: DocxBlock[] = [
    { kind: 'title', text: name },
    { kind: 'meta', text: meta1 },
    { kind: 'meta', text: meta2 },
  ]
  if (meta3) blocks.push({ kind: 'meta', text: meta3 })

  for (const key of ORDERED_SECTIONS) {
    const body = parsed.sections[key]
    if (!body?.trim()) continue
    blocks.push({ kind: 'heading', text: SECTION_TITLES[key] || key }, ...wordSectionBlocks(key, body))
  }

  const leftover = parsed.leftover.trim()
  if (leftover) blocks.push({ kind: 'heading', text: '其他' }, ...wordSectionBlocks('其他', leftover))

  return buildDocxBlob(blocks)
}

function wordSectionBlocks(section: string, body: string): DocxBlock[] {
  const lines = body
    .split('\n')
    .map((l) => l.trim())
    .filter(Boolean)
  if (!lines.length) return []

  // 技能行优先拆成「标签：内容」，标签加粗，导出后在 Word 里也能一眼看出层级
  if (section === '专业技能') {
    return lines.map((l): DocxBlock => {
      const m = l.match(/^(?:[-•·]\s*)?([^：:]{1,20})[：:]\s*(.+)$/)
      if (m) {
        return {
          kind: 'para',
          runs: [{ text: `${m[1].trim()}：`, bold: true }, { text: m[2].trim() }],
        }
      }
      return { kind: 'para', runs: [{ text: l.replace(/^[-•·]\s*/, '') }] }
    })
  }

  if (section === '教育经历') {
    const head = lines[0]
    const rest = lines.slice(1).join('；')
    const out: DocxBlock[] = [{ kind: 'lead', text: head }]
    if (rest) out.push({ kind: 'para', runs: [{ text: rest }] })
    return out
  }

  return lines
    .map((l) => l.replace(/^\s*(?:[-•·*]|\d+[.)、])\s*/, '').trim())
    .filter(Boolean)
    .map((text): DocxBlock => ({ kind: 'bullet', text }))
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

  // 出生年月 / 民族 / 政治面貌 / 毕业院校 / 学历 这些不在表单里，但用户可能自己在正文里写了；
  // 保存时不能因为「表单没有这一项」就把它们抹掉，原样带回去
  const extraContact = (parsed.contactLine || '')
    .split(/[｜|]/)
    .map((s) => s.trim())
    .filter(Boolean)
    .filter((seg) => !/^(电话|手机|邮箱|邮件|求职意向|期望薪资|期望城市|意向岗位|应聘岗位)[：:]/.test(seg))
  if (extraContact.length) contactLines.push(extraContact.join('｜'))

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

/* ─── HTML / PDF 导出版式：蓝条模板（与 public/templates/resume-blue.html 同源） ─── */

/** 章节展示名：解析用的规范名 → 版式上的标题（模板用「教育背景」「技能证书」） */
const SECTION_TITLES: Record<string, string> = {
  个人优势: '个人优势',
  教育经历: '教育背景',
  项目经历: '项目经历',
  实习经历: '实习经历',
  专业技能: '专业技能',
  荣誉证书: '技能证书',
}

/** 起止时间：2021.09-2025.06 / 2021年9月-2025年6月 / 2021-2025 */
const TIME_RANGE_RE = /(?:19|20)\d{2}\s*[.\-/年]?\s*\d{0,2}\s*[-–~至]\s*(?:19|20)\d{2}\s*[.\-/年]?\s*\d{0,2}/
const DEGREE_RE = /本科|硕士|博士|专科|大专|研究生|学士/

const BULLET_RE = /^[-•·*]\s*(.+)$/
const ORDERED_RE = /^\d+[.)、]\s*(.+)$/

type EduHead = { time: string; school: string; degree: string; role: string; rest: string[] }

/** 拆教育经历首行：时间 / 学校 / 专业·学历 */
function parseEducationHead(body: string): EduHead {
  const lines = body.split('\n').map((l) => l.trim()).filter(Boolean)
  const head = lines[0] || ''
  const rest = lines.slice(1)
  const match = head.match(TIME_RANGE_RE)
  const time = match ? match[0].replace(/\s+/g, '') : ''
  const remainder = (match ? head.replace(match[0], '') : head).trim()
  let parts = remainder.split(/[·｜|]+/).map((x) => x.trim()).filter(Boolean)
  if (parts.length < 2) parts = remainder.split(/\s+/).map((x) => x.trim()).filter(Boolean)
  let school = ''
  let degree = ''
  const others: string[] = []
  for (const part of parts) {
    if (!degree && DEGREE_RE.test(part)) degree = part
    else if (!school) school = part
    else others.push(part)
  }
  return { time, school, degree, role: [...others, degree].filter(Boolean).join(' · '), rest }
}

/** 基本信息的一格（空值不参与排版，外层已过滤） */
function infoCell(label: string, value: string): string {
  return `      <div><span class="label">${label}：</span>${escapeHtml(value)}</div>`
}

/** 一行「标签：内容」→ 加粗标签；blue=true 时用模板的蓝色标签（描述类） */
function labeledLine(line: string, blue = false): string {
  const m = line.match(/^([^：:]{1,14})[：:]\s*(.+)$/)
  if (!m) return `<p>${escapeHtml(line)}</p>`
  const label = `${escapeHtml(m[1].trim())}：`
  return `<p>${blue ? `<span class="tag">${label}</span>` : `<b>${label}</b>`}${escapeHtml(m[2].trim())}</p>`
}

/** 个人优势等纯要点：蓝色标签行 + 编号列表 */
function renderBulletSection(body: string): string {
  const lines = body.split('\n').map((l) => l.trim()).filter(Boolean)
  const chunks: string[] = []
  let items: string[] = []
  const flush = () => {
    if (!items.length) return
    chunks.push(`      <ol>${items.join('')}</ol>`)
    items = []
  }
  for (const line of lines) {
    const b = line.match(BULLET_RE) || line.match(ORDERED_RE)
    if (b) {
      items.push(`<li>${escapeHtml(b[1].trim())}</li>`)
      continue
    }
    flush()
    chunks.push(`      ${labeledLine(line, true)}`)
  }
  flush()
  return `    <div class="content">\n${chunks.join('\n')}\n    </div>`
}

/** 专业技能 / 技能证书：「类别：内容」逐行加粗 */
function renderLabeledSection(body: string): string {
  const lines = body
    .split('\n')
    .map((l) => l.trim())
    .filter(Boolean)
    .map((l) => l.replace(/^[-•·*]\s*/, ''))
  return `    <div class="content">\n${lines.map((l) => `      ${labeledLine(l)}`).join('\n')}\n    </div>`
}

/** 教育背景：时间 / 学校 / 专业·学历 三列行 + 主修课程等正文（课程名按模板独占一行） */
function renderEducationSection(body: string): string {
  const { time, school, role, rest } = parseEducationHead(body)
  const row =
    `    <div class="row"><span class="left">${escapeHtml(time || '时间待补充')}</span>` +
    `<span>${escapeHtml(school || '学校待补充')}</span>` +
    `<span class="right">${escapeHtml(role)}</span></div>`
  if (!rest.length) return row
  const inner = rest.map((l) => educationLine(l)).join('\n')
  return `${row}\n    <div class="content">\n${inner}\n    </div>`
}

/** 教育经历正文：课程类标签独占一行、内容另起一行（模板里「主修课程：」就是这样排的） */
function educationLine(line: string) {
  const m = line.match(/^([^：:]{1,10})[：:]\s*(.+)$/)
  if (m && /课程|主修|核心/.test(m[1])) {
    return `      <p><b>${escapeHtml(m[1].trim())}：</b></p>\n      <p>${escapeHtml(m[2].trim())}</p>`
  }
  return `      ${labeledLine(line, true)}`
}

/** 条目头：带时间区间，或「单位 · 角色」这种短标题 */
function isExperienceHead(line: string) {
  if (/^[-•·*]/.test(line)) return false
  if (TIME_RANGE_RE.test(line)) return true
  return /[·｜|]/.test(line) && line.length <= 40 && !/[。；;]/.test(line)
}

function splitExperienceHead(line: string) {
  const match = line.match(TIME_RANGE_RE)
  const time = match ? match[0].replace(/\s+/g, '') : ''
  const remainder = (match ? line.replace(match[0], '') : line).trim()
  const parts = remainder.split(/[·｜|]+/).map((x) => x.trim()).filter(Boolean)
  return { time, org: parts[0] || '', role: parts.slice(1).join(' · ') }
}

/** 实习 / 项目：可多段，每段「时间 单位 角色」+ 描述要点 */
function renderExperienceSection(body: string): string {
  const lines = body.split('\n').map((l) => l.trim()).filter(Boolean)
  const out: string[] = []
  let items: string[] = []
  const flush = () => {
    if (!items.length) return
    out.push(`    <div class="content">\n      <ol>${items.join('')}</ol>\n    </div>`)
    items = []
  }
  for (const line of lines) {
    if (isExperienceHead(line)) {
      flush()
      const { time, org, role } = splitExperienceHead(line)
      out.push(
        `    <div class="row"><span class="left">${escapeHtml(time || '时间待补充')}</span>` +
          `<span>${escapeHtml(org)}</span>` +
          `<span class="right">${escapeHtml(role)}</span></div>`,
      )
      continue
    }
    const b = line.match(BULLET_RE) || line.match(ORDERED_RE)
    if (b) {
      items.push(`<li>${escapeHtml(b[1].trim())}</li>`)
      continue
    }
    flush()
    out.push(`    <div class="content">\n      ${labeledLine(line, true)}\n    </div>`)
  }
  flush()
  return out.join('\n')
}

function sectionHtml(key: string, body: string): string {
  const inner =
    key === '教育经历'
      ? renderEducationSection(body)
      : key === '专业技能' || key === '荣誉证书'
        ? renderLabeledSection(body)
        : key === '实习经历' || key === '项目经历'
          ? renderExperienceSection(body)
          : renderBulletSection(body)
  return `  <div class="section">
    <div class="sec-title">${escapeHtml(SECTION_TITLES[key] || key)}</div>
    <div class="rule"></div>
${inner}
  </div>`
}

function buildResumeHtmlInternal(payload: ResumeExportPayload): string {
  const parsed = parsePlainResume(payload.content || '')
  const name =
    payload.meta?.name || parsed.name || guessNameFromTitle(payload.title) || '姓名'
  const phone = payload.meta?.phone || parsed.phone || ''
  const email = payload.meta?.email || parsed.email || ''
  const intention = payload.meta?.intention || parsed.intention || ''
  const salary = payload.meta?.salary || parsed.salary || ''
  const city = payload.meta?.city || parsed.city || ''
  const edu = parseEducationHead(parsed.sections['教育经历'] || '')

  // 基本信息按模板的字段与顺序铺两列（姓名｜出生年月 / 民族｜政治面貌 / 电话｜毕业院校 /
  // 邮箱｜学历 / 住址｜目标职位）。空值直接不占格子：整块按顺序左填右填，
  // 缺字段时不会留下「右边一个洞」，也不会出现「待补充」占位。
  const infoFields: [string, string][] = [
    ['姓　名', name],
    ['出生年月', parsed.birth || ''],
    ['民　族', parsed.nation || ''],
    ['政治面貌', parsed.political || ''],
    ['电　话', phone],
    ['毕业院校', parsed.school || edu.school],
    ['邮　箱', email],
    ['学　历', parsed.degree || edu.degree],
    ['住　址', city],
    ['目标职位', intention],
    // 模板没有「期望薪资」这一格，但用户填了不该在导出时丢掉，排在目标职位之后
    ['期望薪资', salary],
  ]
  const infoHtml = infoFields
    .filter(([, v]) => !!v)
    .map(([label, v]) => infoCell(label, v))
    .join('\n')

  const sectionsHtml = ORDERED_SECTIONS.map((key) => {
    const body = parsed.sections[key]
    if (!body?.trim()) return ''
    return sectionHtml(key, body)
  })
    .filter(Boolean)
    .join('\n')

  const leftover = parsed.leftover.trim()
  const extra = leftover ? sectionHtml('其他', leftover) : ''

  return `<!DOCTYPE html>
<html lang="zh-CN">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>${escapeHtml(payload.title || name + ' - 个人简历')}</title>
<style>
${RESUME_HTML_CSS}
</style>
</head>
<body>
<div class="toolbar">
  <button type="button" onclick="window.print()">打印 / 导出 PDF</button>
  <span>由 CodePath 导出 · 占位文字请替换为真实信息后投递</span>
</div>
<div class="page">
  <div class="top">
    <div class="titles">
      <h1>个人简历</h1>
      <div class="bar"></div>
      <div class="sub">
        <span class="en">Personal resume</span>
      </div>
    </div>
  </div>
  <div class="blue-bar"></div>

  <div class="section">
    <div class="sec-title">基本信息</div>
    <div class="rule"></div>
    <div class="info">
${infoHtml}
      <div class="photo">
        <svg width="70" height="90" viewBox="0 0 70 90" fill="none" xmlns="http://www.w3.org/2000/svg">
          <circle cx="35" cy="30" r="15" fill="#b9c9de"/>
          <path d="M8 88c0-20 12-30 27-30s27 10 27 30" fill="#b9c9de"/>
        </svg>
      </div>
    </div>
  </div>
${sectionsHtml}
${extra}
  <div class="foot">个人简历 · Personal resume</div>
</div>
</body>
</html>
`
}

/** 章节顺序：对齐蓝条模板（教育 → 实习 → 项目 → 技能 → 证书），AI 生成与导出、docx 都用这一套 */
const ORDERED_SECTIONS = ['个人优势', '教育经历', '实习经历', '项目经历', '专业技能', '荣誉证书'] as const

type ParsedPlain = {
  name?: string
  contactLine?: string
  phone?: string
  email?: string
  intention?: string
  salary?: string
  city?: string
  birth?: string
  nation?: string
  political?: string
  degree?: string
  school?: string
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
  const pick = (re: RegExp) => (content.match(re) || [])[1]?.trim() || ''
  const phone = (content.match(/1[3-9]\d[\s-]?\d{4}[\s-]?\d{4}/) || [])[0]
  const email = (content.match(/[A-Z0-9._%+-]+@[A-Z0-9.-]+\.[A-Z]{2,}/i) || [])[0]
  const intention = pick(/求职意向[：:]\s*([^\n｜|]+)/)
  const salary = pick(/期望薪资[：:]\s*([^\n｜|]+)/)
  const city = pick(/期望城市[：:]\s*([^\n｜|]+)/)
  // 模板「基本信息」里还有出生年月 / 民族 / 政治面貌 / 学历 / 毕业院校，写了就展示
  const birth = pick(/出生年月[：:]\s*([^\n｜|]+)/)
  const nation = pick(/民族[：:]\s*([^\n｜|]+)/)
  const political = pick(/政治面貌[：:]\s*([^\n｜|]+)/)
  const degree = pick(/学历[：:]\s*([^\n｜|]+)/)
  const school = pick(/毕业院校[：:]\s*([^\n｜|]+)/)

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
    birth,
    nation,
    political,
    degree,
    school,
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

/** 抬头第一行只保留身份与联系方式，去掉与第二行重复的求职意向 / 薪资 / 城市 */
function compactContactLine(raw?: string) {
  return (raw || '')
    .split(/[｜|]/)
    .map((s) => s.trim())
    .filter(Boolean)
    .filter((s) => !/^(求职意向|期望薪资|期望城市|意向岗位|应聘岗位)[：:]/.test(s))
    .join('｜')
}

function guessNameFromTitle(title?: string) {
  if (!title) return ''
  const m = title.match(/^([\u4e00-\u9fa5]{2,4})/)
  return m?.[1] || ''
}

function escapeHtml(s: string) {
  return s
    .replace(/&/g, '&amp;')
    .replace(/</g, '&lt;')
    .replace(/>/g, '&gt;')
    .replace(/"/g, '&quot;')
}

/**
 * 与 public/templates/resume-blue.html 同源的 A4 版式：
 * 蓝色主色 #2b5d99，白字蓝底斜切章节标签 + 贯通细线，基本信息两列 + 右侧证件照。
 * 导出的 HTML / PDF 与模板页视觉一致，改样式时两边一起改。
 */
const RESUME_HTML_CSS = `
  * { margin: 0; padding: 0; box-sizing: border-box; }
  body {
    background: #e8ebf0; color: #333;
    font-family: "Microsoft YaHei", "PingFang SC", "Hiragino Sans GB", -apple-system, "Segoe UI", sans-serif;
    display: flex; flex-direction: column; align-items: center;
    padding: 24px 0; -webkit-font-smoothing: antialiased;
  }
  .toolbar {
    width: 210mm; max-width: 100%; display: flex; flex-wrap: wrap; gap: 10px;
    justify-content: space-between; align-items: center;
    margin-bottom: 10px; font-size: 12px; color: #7b8492;
  }
  .toolbar button {
    font: inherit; font-size: 12px; color: #fff; background: #2b5d99;
    border: 0; border-radius: 6px; padding: 8px 16px; cursor: pointer;
  }
  .toolbar button:hover { background: #244f83; }
  .page {
    width: 210mm; min-height: 297mm; background: #fff;
    padding: 22mm 18mm 16mm; box-shadow: 0 8px 30px rgba(0,0,0,.18);
    position: relative;
  }
  /* 顶部：个人简历 + 竖线 + 标语 + 右上圆形动作 */
  .top { display: flex; align-items: flex-start; justify-content: space-between; }
  .titles { display: flex; align-items: center; gap: 12px; }
  .titles h1 { font-size: 36px; color: #2b5d99; font-weight: 500; letter-spacing: 2px; }
  .titles .bar { width: 2px; height: 46px; background: #2b5d99; }
  .titles .sub { display: flex; flex-direction: column; gap: 3px; }
  .titles .sub span { font-size: 12px; color: #666; }
  .titles .sub .en { font-size: 20px; color: #2b5d99; letter-spacing: .5px; }
  .blue-bar { height: 14px; background: #2b5d99; margin-top: 14px; }
  /* 区块标题：白字蓝底 + 右下斜切 + 浅蓝折角 */
  .section { margin-top: 18px; }
  .sec-title {
    height: 22px; background: linear-gradient(90deg, #2b5d99 0%, #3f6fae 100%);
    color: #fff; font-size: 13px; font-weight: bold; padding: 0 12px;
    display: inline-flex; align-items: center; position: relative;
    min-width: 130px; margin-bottom: 8px;
    clip-path: polygon(0 0, 100% 0, calc(100% - 14px) 100%, 0 100%);
  }
  .sec-title::after {
    content: ""; position: absolute; right: -4px; top: 0;
    width: 14px; height: 22px; background: #9ab6dc;
    clip-path: polygon(0 0, 100% 0, 0 100%); z-index: -1;
  }
  .rule { height: 1px; background: #b9c5d6; margin: 0 0 8px; }
  /* 基本信息：两列 + 右侧证件照 */
  .info {
    display: grid; grid-template-columns: 1fr 1fr; column-gap: 24px; row-gap: 7px;
    position: relative; padding-right: 130px; font-size: 12px;
  }
  .info .label { color: #666; display: inline-block; width: 70px; white-space: nowrap; }
  .photo {
    position: absolute; right: 0; top: -6px; width: 108px; height: 138px;
    border: 1px solid #ccd5e2; background: linear-gradient(135deg, #eef2f8, #dce5f0);
    display: flex; align-items: center; justify-content: center;
    color: #8fa4bf; font-size: 12px; text-align: center;
  }
  .photo svg { opacity: .75; }
  /* 通用行 / 正文 */
  .row { display: flex; justify-content: space-between; gap: 14px; font-size: 12px; margin-bottom: 6px; }
  .row .left { font-weight: bold; }
  .row .right { color: #444; }
  .content { font-size: 12px; line-height: 1.75; color: #333; }
  .content p { margin: 1px 0; }
  .content ol, .content ul { margin: 2px 0 0 20px; }
  .content li { margin: 1px 0; }
  .tag { color: #2b5d99; font-weight: bold; }
  .foot {
    position: absolute; bottom: 8mm; left: 0; right: 0; text-align: center;
    font-size: 10px; color: #aaa;
  }
  @media print {
    body { background: #fff; padding: 0; display: block; -webkit-print-color-adjust: exact; print-color-adjust: exact; }
    .toolbar { display: none !important; }
    .page { box-shadow: none; width: 100%; min-height: auto; padding: 14mm 16mm; }
    @page { size: A4; margin: 0; }
  }
`
