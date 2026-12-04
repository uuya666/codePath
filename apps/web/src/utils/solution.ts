/**
 * 把「参考答案」的 Markdown 拆成「一句思路 + 每种语言一段」。
 *
 * 题面约定（见 README「题库题面规范」）：一句思路，然后每种语言一个短标签 + 一个围栏代码块。
 * 面板只展示当前沙箱语言那一份，所以必须真的切分，不能靠 CSS 隐藏——
 * 否则上一种语言的标签（「Python」「Java（类名必须是 Main）」）会孤零零留在上面。
 *
 * 切分只认「行首的 ``` 围栏」，和 `renderProblemMd()` 的判定保持一致；
 * 围栏前、距离上一段围栏之后的文字，算作这一段的标签（第一段还要再剥出那句思路）。
 */
export type SolutionPart = { lang: string; md: string }
export type SolutionSplit = { intro: string; parts: SolutionPart[] }

const FENCE = /^```[ \t]*([A-Za-z0-9_+#.-]*)[ \t]*$/
/** 标签行的样子：短、不像一句话（结尾没句读） */
function looksLikeLabel(text: string) {
  const t = text.trim()
  return !!t && t.length <= 32 && !/[。．.!?！？：:；;]$/.test(t)
}

export function splitSolution(raw: string): SolutionSplit {
  const lines = String(raw || '').replace(/\r\n/g, '\n').split('\n')
  const parts: SolutionPart[] = []
  let intro = ''
  let pending: string[] = []
  let first = true

  for (let i = 0; i < lines.length; ) {
    const m = FENCE.exec(lines[i])
    if (!m) {
      pending.push(lines[i])
      i++
      continue
    }
    const lang = (m[1] || '').toLowerCase()
    const fence: string[] = [lines[i]]
    i++
    /* 收尾围栏：内容里出现别的 ``` 只是代码，不算结束（与渲染器同规则） */
    while (i < lines.length && !FENCE.test(lines[i])) {
      fence.push(lines[i])
      i++
    }
    if (i < lines.length) {
      fence.push(lines[i])
      i++
    }

    let head = pending.join('\n').trim()
    pending = []
    if (first) {
      first = false
      const paras = head.split(/\n[ \t]*\n/)
      const last = paras[paras.length - 1] || ''
      if (paras.length > 1 && looksLikeLabel(last)) {
        intro = paras.slice(0, -1).join('\n\n').trim()
        head = last.trim()
      } else {
        intro = head
        head = ''
      }
    }
    parts.push({ lang, md: (head ? head + '\n\n' : '') + fence.join('\n') })
  }

  /* 一个围栏都没有（旧题面只写了一段话）：整篇当思路，交给调用方原样渲染 */
  if (!parts.length) return { intro: String(raw || '').trim(), parts: [] }
  return { intro, parts }
}
