/**
 * 阅读笔记导出：Markdown / 纯文本。
 *
 * 设计取舍：
 * - 笔记正文原样输出（用户在纯文本域里写的，可能自带 Markdown 语法，不做二次转义或裁剪）；
 * - Markdown 版把每条笔记升成 `## 序号 · 时间`，方便 GitHub / Obsidian 直接折叠大纲；
 * - 纯文本版用 `[序号] 时间` + ASCII 分隔线，Windows 记事本、手机备忘录都能正常显示；
 * - 按时间正序排列，跟阅读时的顺序一致（界面里是最新在上，导出不该倒着读）；
 * - 文件名 `${课程}-${课时}-阅读笔记-${YYYYMMDD}.${ext}`，非法字符替换、限长 60。
 */

import type { LessonDetail, LessonNote } from '../api/content'
import { downloadBlob, safeFilename } from './download'

export type NotesExportFormat = 'md' | 'txt'

const pad = (n: number) => String(n).padStart(2, '0')

/** 后端返回的是 `2026-12-03 17:00:19.2`（空格分隔），Safari 只认 ISO 的 `T`，统一换一下再解析 */
function parseTime(iso: string) {
  const d = new Date(String(iso || '').replace(' ', 'T'))
  return Number.isNaN(d.getTime()) ? null : d
}

function formatTime(iso: string, withDate = true) {
  const d = parseTime(iso)
  if (!d) return ''
  const hm = `${pad(d.getHours())}:${pad(d.getMinutes())}`
  if (!withDate) return hm
  return `${d.getFullYear()}-${pad(d.getMonth() + 1)}-${pad(d.getDate())} ${hm}`
}

function today() {
  const d = new Date()
  return `${d.getFullYear()}${pad(d.getMonth() + 1)}${pad(d.getDate())}`
}

/** 导出用顺序：按创建时间正序；时间缺失或相同则保持原顺序 */
export function sortForExport(notes: LessonNote[]) {
  return notes
    .map((note, index) => ({ note, index }))
    .sort((a, b) => {
      const ta = parseTime(a.note.createdAt)?.getTime()
      const tb = parseTime(b.note.createdAt)?.getTime()
      if (ta === undefined || tb === undefined || ta === tb) return a.index - b.index
      return ta - tb
    })
    .map((item) => item.note)
}

function metaLines(lesson: LessonDetail, notes: LessonNote[]) {
  const exported = formatTime(new Date().toISOString())
  return [
    `课程：${lesson.courseTitle}`,
    `课时：${lesson.title}`,
    `导出：${exported} · 共 ${notes.length} 条`,
  ]
}

export function buildNotesMarkdown(lesson: LessonDetail, notes: LessonNote[]) {
  const ordered = sortForExport(notes)
  const parts = [`# 阅读笔记 · ${lesson.title}`, '', ...metaLines(lesson, ordered).map((l) => `- ${l}`), '', '---', '']
  ordered.forEach((note, i) => {
    const edited = note.updatedAt && note.updatedAt !== note.createdAt ? `（改于 ${formatTime(note.updatedAt)}）` : ''
    parts.push(`## ${i + 1} · ${formatTime(note.createdAt)}${edited}`, '', note.bodyMd.trim(), '')
  })
  return `${parts.join('\n').replace(/\n{3,}/g, '\n\n').trim()}\n`
}

export function buildNotesText(lesson: LessonDetail, notes: LessonNote[]) {
  const ordered = sortForExport(notes)
  const head = [`阅读笔记 · ${lesson.title}`, ...metaLines(lesson, ordered), '='.repeat(40), '']
  const body: string[] = []
  ordered.forEach((note, i) => {
    if (i > 0) body.push('-'.repeat(40), '')
    const edited = note.updatedAt && note.updatedAt !== note.createdAt ? `（改于 ${formatTime(note.updatedAt)}）` : ''
    body.push(`[${i + 1}] ${formatTime(note.createdAt)}${edited}`, '', note.bodyMd.trim(), '')
  })
  return `${[...head, ...body].join('\n').trim()}\n`
}

export function notesExportFilename(lesson: LessonDetail, format: NotesExportFormat) {
  const base = safeFilename(`${lesson.courseTitle}-${lesson.title}-阅读笔记`, '阅读笔记')
  return `${base}-${today()}.${format}`
}

export function exportLessonNotes(lesson: LessonDetail, notes: LessonNote[], format: NotesExportFormat) {
  if (!notes.length) return
  const content = format === 'md' ? buildNotesMarkdown(lesson, notes) : buildNotesText(lesson, notes)
  const type = format === 'md' ? 'text/markdown;charset=utf-8' : 'text/plain;charset=utf-8'
  downloadBlob(notesExportFilename(lesson, format), new Blob([content], { type }))
}
