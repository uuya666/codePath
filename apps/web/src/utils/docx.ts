/**
 * 极简 .docx 生成器（OOXML + zip，无第三方依赖）。
 *
 * 为什么不用「HTML 存成 .doc」：
 * 那种文件本质是 HTML，扩展名、MIME、内部结构三者不一致。
 * Word 会弹「文件格式与扩展名不匹配」，系统还会把它关联到浏览器 / 记事本打开，
 * 于是用户看到的就是一整屏 HTML 源码。真正的 .docx 是 zip 包，
 * 无论 Word / WPS / Pages / 在线预览都按文档解析，不会出现源码视图。
 *
 * 只实现段落级排版（标题 / 小字 / 章节标题 / 正文 / 项目符号），
 * 足够简历这种纯文字版式；不做表格、图片、目录。
 */

export type DocxRun = { text: string; bold?: boolean }

export type DocxBlock =
  /** 文档大标题（姓名），居中加粗 */
  | { kind: 'title'; text: string }
  /** 抬头小字（联系方式 / 求职意向），居中灰色 */
  | { kind: 'meta'; text: string }
  /** 章节标题，带下边框 */
  | { kind: 'heading'; text: string }
  /** 普通段落，可混排加粗片段 */
  | { kind: 'para'; runs: DocxRun[] }
  /** 强调段（如教育经历首行），加粗正文号 */
  | { kind: 'lead'; text: string }
  /** 项目符号列表项 */
  | { kind: 'bullet'; text: string }

/** 段落样式 id，需与 styles.xml 里的 w:styleId 一致 */
const STYLE = {
  title: 'CPTitle',
  meta: 'CPMeta',
  heading: 'CPHeading',
  para: 'CPBody',
  lead: 'CPLead',
  bullet: 'CPBullet',
} as const

const XML_HEAD = '<?xml version="1.0" encoding="UTF-8" standalone="yes"?>'
const W_NS = 'http://schemas.openxmlformats.org/wordprocessingml/2006/main'

function esc(s: string) {
  return s
    .replace(/&/g, '&amp;')
    .replace(/</g, '&lt;')
    .replace(/>/g, '&gt;')
    .replace(/"/g, '&quot;')
    // eslint-disable-next-line no-control-regex
    .replace(/[\u0000-\u0008\u000b\u000c\u000e-\u001f]/g, '')
}

function runsXml(runs: DocxRun[]) {
  return runs
    .map((r) => {
      const rPr = r.bold ? '<w:rPr><w:b/><w:bCs/></w:rPr>' : ''
      return `<w:r>${rPr}<w:t xml:space="preserve">${esc(r.text)}</w:t></w:r>`
    })
    .join('')
}

function paraXml(style: string, runs: DocxRun[]) {
  return `<w:p><w:pPr><w:pStyle w:val="${style}"/></w:pPr>${runsXml(runs)}</w:p>`
}

function blockXml(b: DocxBlock): string {
  switch (b.kind) {
    case 'title':
      return paraXml(STYLE.title, [{ text: b.text }])
    case 'meta':
      return paraXml(STYLE.meta, [{ text: b.text }])
    case 'heading':
      return paraXml(STYLE.heading, [{ text: b.text }])
    case 'lead':
      return paraXml(STYLE.lead, [{ text: b.text }])
    case 'bullet':
      // 用字面量圆点 + 悬挂缩进，避免依赖 numbering.xml（少一个部件就少一处损坏风险）
      return paraXml(STYLE.bullet, [{ text: `•\u00a0${b.text}` }])
    case 'para':
      return paraXml(STYLE.para, b.runs.length ? b.runs : [{ text: '' }])
  }
}

function documentXml(blocks: DocxBlock[]) {
  const body = blocks.map(blockXml).join('')
  // A4 = 11906 × 16838 twip；页边距 上下 1.5cm/1.4cm、左右 1.7cm
  const sectPr =
    '<w:sectPr><w:pgSz w:w="11906" w:h="16838"/>' +
    '<w:pgMar w:top="850" w:right="964" w:bottom="794" w:left="964" w:header="567" w:footer="567" w:gutter="0"/>' +
    '</w:sectPr>'
  return `${XML_HEAD}<w:document xmlns:w="${W_NS}"><w:body>${body}${sectPr}</w:body></w:document>`
}

function stylesXml() {
  const style = (id: string, name: string, pPr: string, rPr: string) =>
    `<w:style w:type="paragraph" w:styleId="${id}"><w:name w:val="${name}"/><w:basedOn w:val="Normal"/><w:qFormat/>` +
    `<w:pPr>${pPr}</w:pPr><w:rPr>${rPr}</w:rPr></w:style>`

  return (
    `${XML_HEAD}<w:styles xmlns:w="${W_NS}">` +
    '<w:docDefaults>' +
    // OOXML 规定 pPr / rPr 子元素顺序（rFonts → color → spacing → sz → lang）。
    // Word 比较宽容，但 WPS / Pages / 在线预览按 schema 解析，顺序错了会被静默忽略。
    '<w:rPrDefault><w:rPr>' +
    '<w:rFonts w:ascii="Microsoft YaHei" w:hAnsi="Microsoft YaHei" w:eastAsia="Microsoft YaHei" w:cs="Microsoft YaHei"/>' +
    '<w:color w:val="333333"/>' +
    '<w:sz w:val="21"/><w:szCs w:val="21"/>' +
    '<w:lang w:val="en-US" w:eastAsia="zh-CN"/>' +
    '</w:rPr></w:rPrDefault>' +
    '<w:pPrDefault><w:pPr><w:spacing w:before="0" w:after="0" w:line="330" w:lineRule="auto"/></w:pPr></w:pPrDefault>' +
    '</w:docDefaults>' +
    '<w:style w:type="paragraph" w:default="1" w:styleId="Normal"><w:name w:val="Normal"/><w:qFormat/></w:style>' +
    style(
      STYLE.title,
      'CP Title',
      '<w:spacing w:before="0" w:after="120" w:line="300" w:lineRule="auto"/><w:jc w:val="center"/>',
      '<w:b/><w:bCs/><w:color w:val="2B5D99"/><w:spacing w:val="60"/><w:sz w:val="36"/><w:szCs w:val="36"/>',
    ) +
    style(
      STYLE.meta,
      'CP Meta',
      '<w:spacing w:before="0" w:after="0" w:line="320" w:lineRule="auto"/><w:jc w:val="center"/>',
      '<w:color w:val="595959"/><w:sz w:val="19"/><w:szCs w:val="19"/>',
    ) +
    style(
      STYLE.heading,
      'CP Heading',
      // 白字蓝底（与 HTML 模板的章节标签同色），段落底纹会铺满整行
      '<w:keepNext/><w:shd w:val="clear" w:color="auto" w:fill="2B5D99"/>' +
        '<w:spacing w:before="220" w:after="110" w:line="300" w:lineRule="auto"/>',
      '<w:b/><w:bCs/><w:color w:val="FFFFFF"/><w:sz w:val="24"/><w:szCs w:val="24"/>',
    ) +
    style(
      STYLE.para,
      'CP Body',
      '<w:spacing w:before="0" w:after="0" w:line="330" w:lineRule="auto"/>',
      '<w:sz w:val="21"/><w:szCs w:val="21"/>',
    ) +
    style(
      STYLE.lead,
      'CP Lead',
      '<w:spacing w:before="40" w:after="0" w:line="330" w:lineRule="auto"/>',
      '<w:b/><w:bCs/><w:color w:val="2B5D99"/><w:sz w:val="21"/><w:szCs w:val="21"/>',
    ) +
    style(
      STYLE.bullet,
      'CP Bullet',
      '<w:spacing w:before="40" w:after="0" w:line="330" w:lineRule="auto"/>' +
        '<w:ind w:left="284" w:hanging="284"/>',
      '<w:sz w:val="21"/><w:szCs w:val="21"/>',
    ) +
    '</w:styles>'
  )
}

const CONTENT_TYPES =
  `${XML_HEAD}<Types xmlns="http://schemas.openxmlformats.org/package/2006/content-types">` +
  '<Default Extension="rels" ContentType="application/vnd.openxmlformats-package.relationships+xml"/>' +
  '<Default Extension="xml" ContentType="application/xml"/>' +
  '<Override PartName="/word/document.xml" ContentType="application/vnd.openxmlformats-officedocument.wordprocessingml.document.main+xml"/>' +
  '<Override PartName="/word/styles.xml" ContentType="application/vnd.openxmlformats-officedocument.wordprocessingml.styles+xml"/>' +
  '</Types>'

const ROOT_RELS =
  `${XML_HEAD}<Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships">` +
  '<Relationship Id="rId1" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/officeDocument" Target="word/document.xml"/>' +
  '</Relationships>'

const DOC_RELS =
  `${XML_HEAD}<Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships">` +
  '<Relationship Id="rId1" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/styles" Target="styles.xml"/>' +
  '</Relationships>'

/** CRC-32（zip 必须，写错会直接报「文件已损坏」） */
const CRC_TABLE = (() => {
  const table = new Uint32Array(256)
  for (let i = 0; i < 256; i++) {
    let c = i
    for (let k = 0; k < 8; k++) c = c & 1 ? 0xedb88320 ^ (c >>> 1) : c >>> 1
    table[i] = c >>> 0
  }
  return table
})()

function crc32(buf: Uint8Array) {
  let c = 0xffffffff
  for (let i = 0; i < buf.length; i++) c = CRC_TABLE[(c ^ buf[i]) & 0xff] ^ (c >>> 8)
  return (c ^ 0xffffffff) >>> 0
}

type ZipEntry = { name: string; data: Uint8Array }

/**
 * 打包成 zip：全部用 store（不压缩）。
 * docx 的 XML 本身很小，省下 deflate 实现比压缩率更划算，也不会踩压缩库的兼容坑。
 */
function buildZip(entries: ZipEntry[]): Uint8Array {
  const now = new Date()
  const dosTime =
    (now.getHours() << 11) | (now.getMinutes() << 5) | Math.floor(now.getSeconds() / 2)
  const dosDate = ((now.getFullYear() - 1980) << 9) | ((now.getMonth() + 1) << 5) | now.getDate()

  const chunks: Uint8Array[] = []
  const centrals: Uint8Array[] = []
  let offset = 0

  for (const entry of entries) {
    const name = new TextEncoder().encode(entry.name)
    const crc = crc32(entry.data)
    const size = entry.data.length

    const local = new Uint8Array(30 + name.length + size)
    const lv = new DataView(local.buffer)
    lv.setUint32(0, 0x04034b50, true) // 本地文件头签名
    lv.setUint16(4, 20, true) // 解压所需版本
    lv.setUint16(6, 0x0800, true) // bit11：文件名为 UTF-8
    lv.setUint16(8, 0, true) // 存储方式：store
    lv.setUint16(10, dosTime, true)
    lv.setUint16(12, dosDate, true)
    lv.setUint32(14, crc, true)
    lv.setUint32(18, size, true)
    lv.setUint32(22, size, true)
    lv.setUint16(26, name.length, true)
    lv.setUint16(28, 0, true)
    local.set(name, 30)
    local.set(entry.data, 30 + name.length)
    chunks.push(local)

    const central = new Uint8Array(46 + name.length)
    const cv = new DataView(central.buffer)
    cv.setUint32(0, 0x02014b50, true) // 中央目录签名
    cv.setUint16(4, 20, true) // 创建版本
    cv.setUint16(6, 20, true) // 解压所需版本
    cv.setUint16(8, 0x0800, true)
    cv.setUint16(10, 0, true)
    cv.setUint16(12, dosTime, true)
    cv.setUint16(14, dosDate, true)
    cv.setUint32(16, crc, true)
    cv.setUint32(20, size, true)
    cv.setUint32(24, size, true)
    cv.setUint16(28, name.length, true)
    cv.setUint16(30, 0, true) // extra
    cv.setUint16(32, 0, true) // comment
    cv.setUint16(34, 0, true) // 起始磁盘号
    cv.setUint16(36, 0, true) // 内部属性
    cv.setUint32(38, 0, true) // 外部属性
    cv.setUint32(42, offset, true) // 本地头偏移
    central.set(name, 46)
    centrals.push(central)

    offset += local.length
  }

  const centralSize = centrals.reduce((n, c) => n + c.length, 0)
  const end = new Uint8Array(22)
  const ev = new DataView(end.buffer)
  ev.setUint32(0, 0x06054b50, true) // 中央目录结束签名
  ev.setUint16(4, 0, true)
  ev.setUint16(6, 0, true)
  ev.setUint16(8, entries.length, true)
  ev.setUint16(10, entries.length, true)
  ev.setUint32(12, centralSize, true)
  ev.setUint32(16, offset, true)
  ev.setUint16(20, 0, true)

  const total = offset + centralSize + end.length
  const out = new Uint8Array(total)
  let p = 0
  for (const c of chunks) {
    out.set(c, p)
    p += c.length
  }
  for (const c of centrals) {
    out.set(c, p)
    p += c.length
  }
  out.set(end, p)
  return out
}

/** 生成 .docx 的 Blob（MIME 用官方 OOXML 类型，避免被当成 HTML/文本） */
export function buildDocxBlob(blocks: DocxBlock[]): Blob {
  const enc = new TextEncoder()
  const zip = buildZip([
    { name: '[Content_Types].xml', data: enc.encode(CONTENT_TYPES) },
    { name: '_rels/.rels', data: enc.encode(ROOT_RELS) },
    { name: 'word/document.xml', data: enc.encode(documentXml(blocks)) },
    { name: 'word/styles.xml', data: enc.encode(stylesXml()) },
    { name: 'word/_rels/document.xml.rels', data: enc.encode(DOC_RELS) },
  ])
  return new Blob([zip], {
    type: 'application/vnd.openxmlformats-officedocument.wordprocessingml.document',
  })
}
