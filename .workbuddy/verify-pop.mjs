/* 验收：提示 / 参考答案浮窗（可拖动 + 玻璃）via CDP，真实输入事件 */
import { spawn } from 'node:child_process'
import { writeFileSync, rmSync, mkdirSync } from 'node:fs'

const EDGE = 'C:/Program Files (x86)/Microsoft/Edge/Application/msedge.exe'
const OUT = 'D:/openPro/codePath/codePath/.workbuddy/pgshots'
const PORT = 9471
const PROFILE = 'C:/Users/14143/AppData/Local/Temp/cp-pop'
const URL_ = 'http://localhost:5173/problems/sum-two-numbers'
rmSync(PROFILE, { recursive: true, force: true })
mkdirSync(OUT, { recursive: true })

const proc = spawn(EDGE, [
  '--headless=new', `--remote-debugging-port=${PORT}`, `--user-data-dir=${PROFILE}`,
  '--enable-unsafe-swiftshader', '--hide-scrollbars', '--no-first-run',
  '--window-size=1440,900', 'about:blank',
], { stdio: 'ignore' })

const sleep = (ms) => new Promise((r) => setTimeout(r, ms))
let page
for (let i = 0; i < 80; i++) {
  try {
    const l = await (await fetch(`http://127.0.0.1:${PORT}/json/list`)).json()
    page = l.find((t) => t.type === 'page')
    if (page) break
  } catch {}
  await sleep(250)
}
const ws = new WebSocket(page.webSocketDebuggerUrl)
await new Promise((res, rej) => {
  ws.addEventListener('open', res, { once: true })
  ws.addEventListener('error', rej, { once: true })
})
let id = 0
const pending = new Map()
const logs = []
ws.addEventListener('message', (e) => {
  const m = JSON.parse(e.data)
  if (m.method === 'Runtime.consoleAPICalled' && m.params.type === 'error') {
    logs.push(m.params.args.map((a) => a.value ?? a.description).join(' '))
  }
  if (m.method === 'Runtime.exceptionThrown') {
    logs.push('EXC ' + (m.params.exceptionDetails.exception?.description || m.params.exceptionDetails.text))
  }
  if (m.id && pending.has(m.id)) {
    pending.get(m.id)(m)
    pending.delete(m.id)
  }
})
function send(method, params = {}) {
  return new Promise((res) => {
    const mid = ++id
    pending.set(mid, res)
    ws.send(JSON.stringify({ id: mid, method, params }))
  })
}
async function ev(expr) {
  const r = await send('Runtime.evaluate', { expression: expr, returnByValue: true, awaitPromise: true })
  if (r.result?.exceptionDetails) throw new Error(JSON.stringify(r.result.exceptionDetails))
  return r.result?.result?.value
}

await send('Runtime.enable')
await send('Page.enable')
await send('Page.navigate', { url: URL_ })
await sleep(2600)

const ready = await ev(`(() => {
  const b = document.querySelectorAll('.runbar .icon-btn')
  return { icons: b.length, hasProblem: !!document.querySelector('.desc'), title: document.title }
})()`)
console.log('READY', JSON.stringify(ready))

/* 点第一个图标（提示）。先把它滚进视口中央——工具栏在首屏底部（y≈886），
   直接按坐标点会点到视口外，CDP 的真实鼠标事件打在空处 */
async function bringIcon(i = 0) {
  return ev(`(() => {
    const b = document.querySelectorAll('.runbar .icon-btn')[${i}]
    b.scrollIntoView({ block: 'center' })
    const r = b.getBoundingClientRect()
    return { x: Math.round(r.left + r.width / 2), y: Math.round(r.top + r.height / 2) }
  })()`)
}
let hit = await bringIcon(0)
await sleep(300)
hit = await bringIcon(0)
if (!hit) { console.log('NO ICON'); proc.kill(); process.exit(1) }

async function click(x, y) {
  await send('Input.dispatchMouseEvent', { type: 'mousePressed', x, y, button: 'left', clickCount: 1 })
  await send('Input.dispatchMouseEvent', { type: 'mouseReleased', x, y, button: 'left', clickCount: 1 })
}
await click(hit.x, hit.y)
await sleep(500)

const measure = `(() => {
  const el = document.querySelector('.hp-pop')
  if (!el) return { open: false }
  const cs = getComputedStyle(el)
  const r = el.getBoundingClientRect()
  const head = el.querySelector('.hp-pop__head')
  const trig = document.querySelectorAll('.runbar .icon-btn')[0]
  const tr = trig ? trig.getBoundingClientRect() : null
  /* 窗口和触发按钮之间的净空：正数=不重叠（下摆时是 gapBelow，上翻时是 gapAbove） */
  const gapBelow = tr ? Math.round(r.top - tr.bottom) : null
  const gapAbove = tr ? Math.round(tr.top - r.bottom) : null
  const overlapsTrigger = tr
    ? !(r.bottom <= tr.top + 1 || r.top >= tr.bottom - 1 || r.right <= tr.left + 1 || r.left >= tr.right - 1)
    : null
  return {
    overlapTrigger: overlapsTrigger,
    gapBelow,
    gapAbove,
    open: true,
    rect: { x: Math.round(r.left), y: Math.round(r.top), w: Math.round(r.width), h: Math.round(r.height) },
    bg: cs.backgroundColor,
    img: cs.backgroundImage.slice(0, 60),
    blur: cs.backdropFilter || cs.webkitBackdropFilter,
    border: cs.borderTopColor,
    radius: cs.borderRadius,
    headCursor: getComputedStyle(head).cursor,
    maxH: cs.maxHeight,
    bodyH: el.querySelector('.hp-pop__body').scrollHeight,
    scrollTop: Math.round(el.querySelector('.hp-pop__body').scrollTop),
    curBadge: (() => { const b = el.querySelector('.cp-cur-lang'); return b ? b.textContent : null })(),
    codeCnt: el.querySelectorAll('pre.md-code').length,
    langs: [...el.querySelectorAll('pre.md-code code')].map(
      (c) => [...c.classList].find((x) => x.startsWith('lang-')) || 'none',
    ),
    bodyText: (el.querySelector('.hp-pop__body').textContent || '').replace(/\s+/g, ' ').trim().slice(0, 80),
    inViewport: r.top >= 0 && r.left >= 0 && r.bottom <= innerHeight + 1 && r.right <= innerWidth + 1,
    text: (el.querySelector('.hp-pop__body').textContent || '').trim().slice(0, 40),
  }
})()`

const light = await ev(measure)
console.log('LIGHT', JSON.stringify(light))

/* 拖头栏 +120 / +90 */
const head = await ev(`(() => {
  const h = document.querySelector('.hp-pop__head')
  const r = h.getBoundingClientRect()
  return { x: Math.round(r.left + r.width / 2), y: Math.round(r.top + r.height / 2) }
})()`)
await send('Input.dispatchMouseEvent', { type: 'mousePressed', x: head.x, y: head.y, button: 'left', clickCount: 1 })
for (let i = 1; i <= 6; i++) {
  await send('Input.dispatchMouseEvent', {
    type: 'mouseMoved', x: head.x + Math.round(120 * i / 6), y: head.y + Math.round(90 * i / 6), button: 'left', buttons: 1,
  })
  await sleep(30)
}
await send('Input.dispatchMouseEvent', { type: 'mouseReleased', x: head.x + 120, y: head.y + 90, button: 'left', clickCount: 1 })
await sleep(300)
const dragged = await ev(measure)
console.log('DRAGGED', JSON.stringify({ rect: dragged.rect, open: dragged.open, cursor: dragged.headCursor }))

/* 拖到视口外应被夹住：往上拖 -900 */
const head2 = await ev(`(() => { const r = document.querySelector('.hp-pop__head').getBoundingClientRect(); return { x: Math.round(r.left + 60), y: Math.round(r.top + 10) } })()`)
await send('Input.dispatchMouseEvent', { type: 'mousePressed', x: head2.x, y: head2.y, button: 'left', clickCount: 1 })
for (let i = 1; i <= 4; i++) {
  await send('Input.dispatchMouseEvent', { type: 'mouseMoved', x: head2.x, y: head2.y - Math.round(900 * i / 4), button: 'left', buttons: 1 })
  await sleep(25)
}
await send('Input.dispatchMouseEvent', { type: 'mouseReleased', x: head2.x, y: head2.y - 900, button: 'left', clickCount: 1 })
await sleep(250)
const clamped = await ev(measure)
console.log('CLAMP_TOP', JSON.stringify({ rect: clamped.rect, open: clamped.open }))

/* 页面滚动：窗口应留在原地、不关闭 */
await ev(`window.scrollBy(0, 260); 1`)
await sleep(350)
const afterScroll = await ev(measure)
console.log('AFTER_SCROLL', JSON.stringify({ rect: afterScroll.rect, open: afterScroll.open }))

/* 浮层内部滚动：不应关闭 */
await ev(`(() => { const b = document.querySelector('.hp-pop__body'); b.scrollTop = 999; return b.scrollTop })()`)
await sleep(200)
const afterInner = await ev(measure)
console.log('AFTER_INNER_SCROLL', JSON.stringify({ open: afterInner.open }))

/* 深色玻璃 */
await ev(`document.documentElement.setAttribute('data-theme','dark'); 1`)
await sleep(200)
const dark = await ev(measure)
console.log('DARK', JSON.stringify({ bg: dark.bg, img: dark.img, blur: dark.blur, border: dark.border }))

/* 浅色截图 + 深色截图 */
let shot = await send('Page.captureScreenshot', { format: 'png' })
writeFileSync(`${OUT}/pop-glass-light.png`, Buffer.from(shot.result.data, 'base64'))
await ev(`document.documentElement.removeAttribute('data-theme'); 1`)
await sleep(200)

/* Esc 关闭 */
await send('Input.dispatchKeyEvent', { type: 'keyDown', key: 'Escape', code: 'Escape', windowsVirtualKeyCode: 27 })
await send('Input.dispatchKeyEvent', { type: 'keyUp', key: 'Escape', code: 'Escape', windowsVirtualKeyCode: 27 })
await sleep(400)
console.log('AFTER_ESC', JSON.stringify(await ev(`!!document.querySelector('.hp-pop')`)))

/* 重新打开：位置应回到按钮下方（拖过的位置要清掉） */
hit = await bringIcon(0)
await sleep(300)
hit = await bringIcon(0)
await click(hit.x, hit.y)
await sleep(500)
const reopened = await ev(measure)
console.log('REOPEN', JSON.stringify({ rect: reopened.rect, open: reopened.open }))

/* 点外部关闭 */
await send('Input.dispatchMouseEvent', { type: 'mousePressed', x: 300, y: 600, button: 'left', clickCount: 1 })
await send('Input.dispatchMouseEvent', { type: 'mouseReleased', x: 300, y: 600, button: 'left', clickCount: 1 })
await sleep(350)
console.log('AFTER_OUTSIDE', JSON.stringify(await ev(`!!document.querySelector('.hp-pop')`)))

/* 参考答案面板（第二个图标）玻璃 + 可拖 + 认当前语言（默认 Java） */
await click(hit.x + 36, hit.y)
await sleep(600)
const sol = await ev(measure)
console.log('SOLUTION', JSON.stringify(sol))
shot = await send('Page.captureScreenshot', { format: 'png' })
writeFileSync(`${OUT}/pop-solution-light.png`, Buffer.from(shot.result.data, 'base64'))

/* 窗口开着时把工具栏语言换成 Python，答案标记要跟着走 */
const selPt = await ev(`(() => {
  const s = document.querySelector('.runbar .sel-field')
  const r = s.getBoundingClientRect()
  return { x: Math.round(r.left + 40), y: Math.round(r.top + r.height / 2) }
})()`)
await click(selPt.x, selPt.y)
await sleep(400)
const optPt = await ev(`(() => {
  const items = [...document.querySelectorAll('.sel-menu button, .sel-pop button, [role="option"]')]
  const t = items.find((b) => /Python/.test(b.textContent || ''))
  if (!t) return { miss: true, n: items.length }
  const r = t.getBoundingClientRect()
  return { x: Math.round(r.left + r.width / 2), y: Math.round(r.top + r.height / 2) }
})()`)
console.log('OPT', JSON.stringify(optPt))
if (!optPt.miss) {
  await click(optPt.x, optPt.y)
  await sleep(700)
  /* 点语言下拉属于「窗口外点击」，浮窗会被关掉——重新打开才看得到标记是否跟着换 */
  const closed = await ev(`!!document.querySelector('.hp-pop')`)
  hit = await bringIcon(1)
  await sleep(300)
  hit = await bringIcon(1)
  await click(hit.x, hit.y)
  await sleep(800)
  const sw = await ev(measure)
  console.log('AFTER_LANG_SWITCH', JSON.stringify({
    closedOnSelect: !closed, open: sw.open, curBadge: sw.curBadge, codeCnt: sw.codeCnt, langs: sw.langs, scrollTop: sw.scrollTop,
  }))
  shot = await send('Page.captureScreenshot', { format: 'png' })
  writeFileSync(`${OUT}/pop-solution-python.png`, Buffer.from(shot.result.data, 'base64'))
}

await ev(`document.documentElement.setAttribute('data-theme','dark'); 1`)
await sleep(250)
shot = await send('Page.captureScreenshot', { format: 'png' })
writeFileSync(`${OUT}/pop-solution-dark.png`, Buffer.from(shot.result.data, 'base64'))

console.log('CONSOLE_ERRORS', JSON.stringify(logs.slice(0, 6)))
ws.close()
proc.kill()
process.exit(0)
