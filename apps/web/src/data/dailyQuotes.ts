export interface DailyQuote {
  text: string
}

export interface DailyQuoteMeta {
  /** 本地日期键：YYYY-MM-DD */
  day: string
  quote: DailyQuote
}

/**
 * 首页 Hero 每天的编程短句。
 * 只放站点自有的短句，不署名、不引用未核实的外部出处。
 */
const QUOTES: DailyQuote[] = [
  { text: '先让它跑起来，再让它跑对，最后才让它跑快。' },
  { text: '能复现的 bug 才好修，先写一个会失败的用例。' },
  { text: '读代码的时间总比写代码多，写的时候就替下一个人想想。' },
  { text: '复杂度不会消失，只会从你的脑子里搬到别人的脑子里。' },
  { text: '边界条件不是例外，它才是需求本身。' },
  { text: '命名是最便宜的文档，也是最容易被欠下的债。' },
  { text: '把问题描述清楚，答案就已经出现一半。' },
  { text: '看不懂报错时，先把完整堆栈读完再动手。' },
  { text: '没测过的路径上，别相信自己的直觉。' },
  { text: '每天删掉一点代码，比每天加一点代码更需要勇气。' },
  { text: '今天的复盘，就是明天的直觉。' },
]

function dayKey(date: Date): string {
  const y = date.getFullYear()
  const m = String(date.getMonth() + 1).padStart(2, '0')
  const d = String(date.getDate()).padStart(2, '0')
  return `${y}-${m}-${d}`
}

/** FNV-1a：同一天固定取同一条，跨天自动换，刷新不会跳 */
function hash(text: string): number {
  let h = 2166136261
  for (let i = 0; i < text.length; i += 1) {
    h ^= text.charCodeAt(i)
    h = Math.imul(h, 16777619)
  }
  return h >>> 0
}

export function dailyQuoteMeta(date: Date = new Date()): DailyQuoteMeta {
  const day = dayKey(date)
  return { day, quote: QUOTES[hash(day) % QUOTES.length] }
}
