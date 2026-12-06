/**
 * 后台各页共用的时间展示：后端返的是 ISO / LocalDateTime.toString()，
 * 形如 2026-12-05T22:58:03.735455 或 2026-12-05T15:05:29.645+00:00。
 * 列表里只到分钟就够，去掉 T、毫秒与时区尾巴，免得每列宽窄不一、还读不出重点。
 */
export function fmtTime(v?: string | number | null): string {
  const s = String(v ?? '').trim()
  if (!s) return '—'
  const m = s.match(/(\d{4}-\d{2}-\d{2})[T ](\d{2}:\d{2})/)
  return m ? `${m[1]} ${m[2]}` : s
}
