/**
 * 简历体检：投递前的确定性质量检查（不调用 AI、不编造事实）。
 * 覆盖抬头联系方式、章节齐全与顺序、占位词、量化成果、bullet 长度与整体篇幅。
 * 与 README「简历 · JD 模块规范」的版式顺序 / AI 硬约束一致。
 */

export type CheckLevel = 'error' | 'warn' | 'tip'
export type CheckIssue = { level: CheckLevel; text: string }
export type ResumeCheckResult = {
  score: number
  level: 'good' | 'fair' | 'poor'
  issues: CheckIssue[]
  stats: { chars: number; bullets: number; quantified: number }
}

const SECTION_ORDER = ['个人优势', '教育经历', '专业技能', '项目经历', '实习经历', '荣誉证书']
const ALIASES: Record<string, string> = {
  自我评价: '个人优势',
  教育背景: '教育经历',
  项目经验: '项目经历',
  工作经历: '实习经历',
  技能: '专业技能',
  荣誉: '荣誉证书',
}

type Section = { name: string; body: string }

function canon(name: string): string {
  const n = name.trim()
  return ALIASES[n] || n
}

/** 解析【章节】；无括号章节时退化为行首标题。 */
function parseSections(text: string): Section[] {
  const marks: { name: string; start: number; end: number }[] = []
  const re = /【([^】]{1,12})】/g
  let m: RegExpExecArray | null
  while ((m = re.exec(text))) {
    marks.push({ name: m[1].trim(), start: m.index, end: m.index + m[0].length })
  }
  if (!marks.length) {
    const lines = text.split('\n')
    let offset = 0
    const headRe = /^(个人优势|自我评价|教育经历|教育背景|专业技能|项目经历|项目经验|实习经历|工作经历|荣誉证书)[:：]?\s*$/
    for (const line of lines) {
      const hm = line.match(headRe)
      if (hm) marks.push({ name: hm[1], start: offset, end: offset + line.length })
      offset += line.length + 1
    }
  }
  const out: Section[] = []
  for (let i = 0; i < marks.length; i++) {
    const bodyEnd = i + 1 < marks.length ? marks[i + 1].start : text.length
    out.push({ name: canon(marks[i].name), body: text.slice(marks[i].end, bodyEnd).trim() })
  }
  return out
}

function bulletsOf(sections: Section[]): string[] {
  const out: string[] = []
  for (const s of sections) {
    for (const raw of s.body.split('\n')) {
      const line = raw.replace(/^\s*([-*•·]|\d+[.、)])\s*/, '').trim()
      if (line.length >= 6) out.push(line)
    }
  }
  return out
}

const METRIC_RE = /\d+\s*(ms|s|%|人|次|万|元|QPS|qps|TPS|tps|倍|个|条|篇|天|小时|分钟)|\d+\s*→\s*\d+|\d+%/i

export function checkResume(content: string): ResumeCheckResult {
  const text = (content || '').replace(/\r\n/g, '\n')
  if (!text.trim()) {
    return {
      score: 0,
      level: 'poor',
      issues: [{ level: 'error', text: '正文为空：先粘贴简历或用 AI 工坊生成' }],
      stats: { chars: 0, bullets: 0, quantified: 0 },
    }
  }
  const issues: CheckIssue[] = []
  const add = (level: CheckLevel, t: string) => issues.push({ level, text: t })

  const sections = parseSections(text)
  const bullets = bulletsOf(sections)
  const quantified = bullets.filter((b) => METRIC_RE.test(b)).length
  const chars = text.replace(/\s/g, '').length

  // ---- 抬头与联系方式
  const digits = text.replace(/[\s-]/g, '')
  const phoneOk = /1[3-9]\d{9}/.test(digits)
  const emailOk = /[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}/.test(text)
  if (!phoneOk && !emailOk) {
    add('error', '缺少联系方式：电话或邮箱至少留一个，否则 HR 无法联系你')
  } else {
    if (!phoneOk && /1\d{10}/.test(text.replace(/\D/g, ''))) {
      add('warn', '检测到 11 位数字但手机号格式存疑，请核对')
    }
    if (!emailOk && text.includes('@')) add('warn', '邮箱格式存疑（需形如 name@example.com），请核对')
  }
  const firstSectionStart = text.search(/【|^(个人优势|自我评价|教育经历|教育背景|专业技能|项目经历|项目经验|实习经历|工作经历|荣誉证书)/m)
  const head = firstSectionStart > 0 ? text.slice(0, firstSectionStart) : text.slice(0, 60)
  const nameOk = /姓名[:：]\s*\S+/.test(head) || head.split('\n').some((l) => {
    const t = l.trim()
    return t.length >= 2 && t.length <= 10 && !/[\d@【】]/.test(t)
  })
  if (!nameOk) add('warn', '未检测到抬头姓名，建议在正文首行写姓名')
  if (!/求职意向|意向岗位|应聘岗位/.test(text)) add('tip', '建议写明求职意向岗位，便于 HR 快速归类')

  // ---- 章节齐全与顺序
  const names = sections.map((s) => s.name)
  const has = (n: string) => names.includes(n)
  if (!has('个人优势')) add('warn', '缺少「个人优势」章节：3–4 条与岗位相关的亮点')
  if (!has('教育经历')) add('warn', '缺少「教育经历」章节：学校｜学历｜专业｜时间')
  if (!has('专业技能')) add('warn', '缺少「专业技能」章节：建议「类别：内容」分行')
  const hasPractice = has('项目经历') || has('实习经历')
  if (!hasPractice) add('error', '缺少项目 / 实习经历：没有实践内容很难通过初筛')
  for (const s of sections) {
    if (!s.body) add('warn', `章节「${s.name}」内容为空`)
  }
  const knownIdx = names.map((n) => SECTION_ORDER.indexOf(n)).filter((i) => i >= 0)
  const ordered = knownIdx.every((v, i) => i === 0 || v >= knownIdx[i - 1])
  if (!ordered) add('warn', '章节顺序与投递版式不一致，建议：优势 → 教育 → 技能 → 项目 → 实习 → 荣誉')

  // ---- 占位与虚构
  if (/待补充|TODO|xxx|XXX|示例大学|示例公司|虚构/.test(text)) {
    add('error', '含「待补充 / 示例 / TODO」占位文案，投递前必须替换为真实内容')
  }

  // ---- 量化与措辞
  if (hasPractice && quantified === 0) {
    add('warn', '项目 / 实习成果没有量化指标：用「动作 + 对象 + 技术手段 + 结果」，数字必须真实，无数据先标待实测')
  } else if (bullets.length > 0 && quantified / bullets.length < 0.2) {
    add('tip', '量化成果占比偏低，优先给核心项目补真实数据（如 210ms→45ms）')
  }
  const longBullets = bullets.filter((b) => b.length > 60).length
  if (longBullets > 0) add('warn', `${longBullets} 条要点超过 60 字，建议拆分或精简，一条只说一件事`)

  // ---- 篇幅
  if (chars > 0 && chars < 400) add('warn', `正文约 ${chars} 字，内容偏薄，建议补齐章节与项目要点`)
  if (chars > 1800) add('warn', `正文约 ${chars} 字，大概率超过一页，建议精简到一页`)

  // ---- 技能格式
  const skills = sections.find((s) => s.name === '专业技能')
  if (skills && skills.body && !/[:：]/.test(skills.body)) {
    add('tip', '专业技能建议写成「类别：内容」行，导出 HTML 时便于分栏')
  }

  const errors = issues.filter((i) => i.level === 'error').length
  const warns = issues.filter((i) => i.level === 'warn').length
  const tips = issues.filter((i) => i.level === 'tip').length
  const score = Math.max(0, Math.min(100, 100 - errors * 15 - warns * 8 - tips * 3))
  const level = score >= 85 ? 'good' : score >= 60 ? 'fair' : 'poor'
  return { score, level, issues, stats: { chars, bullets: bullets.length, quantified } }
}