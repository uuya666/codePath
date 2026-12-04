/* 验收：练习沙箱「参考答案」是否按当前沙箱语言标出对应那份 */
import { spawn } from 'node:child_process'
import { writeFileSync, rmSync, mkdirSync } from 'node:fs'

const EDGE = 'C:/Program Files (x86)/Microsoft/Edge/Application/msedge.exe'
const OUT = 'D:/openPro/codePath/codePath/.workbuddy/pgshots'
const PORT = 9477
const PROFILE = 'C:/Users/14143/AppData/Local/Temp/cp-prac'
const URL_ = 'http://localhost:5173/practice'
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
await new Promise((res) => ws.addEventListener('open', res, { once: true }))
let id = 0
const pending = new Map()
const logs = []
ws.addEventListener('message', (e) => {
  const m = JSON.parse(e.data)
  if (m.method === 'Runtime.consoleAPICalled' && m.params.type === 'error') {
    logs.push(m.params.args.map((a) => a.value ?? a.description).join(' '))
  }
  if (m.id && pending.has(m.id)) { pending.get(m.id)(m); pending.delete(m.id) }
})
const send = (method, params = {}) => new Promise((res) => { const mid = ++id; pending.set(mid, res); ws.send(JSON.stringify({ id: mid, method, params })) })
const ev = async (expr) => (await send('Runtime.evaluate', { expression: expr, returnByValue: true, awaitPromise: true })).result?.result?.value

await send('Runtime.enable')
await send('Page.enable')
await send('Page.navigate', { url: URL_ })
await sleep(1500)
/* 沙箱默认是空白草稿；把「上次用的题目」写进 localStorage 再刷新，它挂载时会自己 loadProblem */
await ev(`localStorage.setItem('codepath.practice.problem.v1', JSON.stringify({ slug: 'sum-two-numbers' })); 1`)
await send('Page.reload')
await sleep(3200)
await sleep(1200)

console.log('READY', JSON.stringify(await ev(`(() => {
  const details = [...document.querySelectorAll('.pp-help__box')]
  const sel = document.querySelector('.sel-field')
  return { boxes: details.length, lang: sel ? sel.textContent.trim() : null }
})()`)))

/* 直接点开「参考答案」（第二个 details 的 summary），不用管坐标：先滚进视野 */
const pt = await ev(`(() => {
  const d = [...document.querySelectorAll('.pp-help__box')][1]
  if (!d) return null
  d.scrollIntoView({ block: 'center' })
  const s = d.querySelector('summary')
  const r = s.getBoundingClientRect()
  return { x: Math.round(r.left + r.width / 2), y: Math.round(r.top + r.height / 2) }
})()`)
if (!pt) { console.log('NO SOLUTION BOX'); proc.kill(); process.exit(1) }
await sleep(300)
const pt2 = await ev(`(() => {
  const s = [...document.querySelectorAll('.pp-help__box')][1].querySelector('summary')
  const r = s.getBoundingClientRect()
  return { x: Math.round(r.left + r.width / 2), y: Math.round(r.top + r.height / 2) }
})()`)
await send('Input.dispatchMouseEvent', { type: 'mousePressed', x: pt2.x, y: pt2.y, button: 'left', clickCount: 1 })
await send('Input.dispatchMouseEvent', { type: 'mouseReleased', x: pt2.x, y: pt2.y, button: 'left', clickCount: 1 })
await sleep(700)

const probe = `(() => {
  const d = [...document.querySelectorAll('.pp-help__box')][1]
  const badge = d.querySelector('.cp-cur-lang')
  const note = d.querySelector('.pp-note')
  const codes = [...d.querySelectorAll('pre.md-code code')]
  return {
    open: d.open,
    sel: (document.querySelector('.sel-field .sel__label') || {}).textContent,
    note: note ? note.textContent.trim() : null,
    badge: badge ? badge.textContent : null,
    codeCnt: codes.length,
    langs: codes.map((c) => [...c.classList].find((x) => x.startsWith('lang-')) || 'none'),
    text: (d.textContent || '').replace(/\\s+/g, ' ').trim().slice(0, 70),
    badgeBg: badge ? getComputedStyle(badge).backgroundColor : null,
  }
})()`
console.log('SOLUTION_BOX', JSON.stringify(await ev(probe)))
let shot = await send('Page.captureScreenshot', { format: 'png' })
writeFileSync(`${OUT}/prac-solution-light.png`, Buffer.from(shot.result.data, 'base64'))

/* 换语言（C++），展开状态下面板重标 */
const selPt = await ev(`(() => {
  const s = document.querySelector('.sel-field')
  s.scrollIntoView({ block: 'center' })
  const r = s.getBoundingClientRect()
  return { x: Math.round(r.left + 40), y: Math.round(r.top + r.height / 2) }
})()`)
await send('Input.dispatchMouseEvent', { type: 'mousePressed', x: selPt.x, y: selPt.y, button: 'left', clickCount: 1 })
await send('Input.dispatchMouseEvent', { type: 'mouseReleased', x: selPt.x, y: selPt.y, button: 'left', clickCount: 1 })
await sleep(400)
const optPt = await ev(`(() => {
  const all = [...document.querySelectorAll('[role="option"]')]
  const t = all.find((b) => String(b.textContent || '').indexOf('C++') >= 0)
  if (!t) return { miss: true, n: all.length }
  const r = t.getBoundingClientRect()
  return { x: Math.round(r.left + r.width / 2), y: Math.round(r.top + r.height / 2) }
})()`) || { miss: true, err: true }
if (!optPt.miss) {
  await send('Input.dispatchMouseEvent', { type: 'mousePressed', x: optPt.x, y: optPt.y, button: 'left', clickCount: 1 })
  await send('Input.dispatchMouseEvent', { type: 'mouseReleased', x: optPt.x, y: optPt.y, button: 'left', clickCount: 1 })
  await sleep(700)
  console.log('AFTER_CPP', JSON.stringify(await ev(probe)))
} else {
  console.log('AFTER_CPP skip (no option)')
}

/* 深色 */
await ev(`document.documentElement.setAttribute('data-theme','dark'); 1`)
await sleep(250)
console.log('DARK', JSON.stringify(await ev(probe)))
shot = await send('Page.captureScreenshot', { format: 'png' })
writeFileSync(`${OUT}/prac-solution-dark.png`, Buffer.from(shot.result.data, 'base64'))

console.log('CONSOLE_ERRORS', JSON.stringify(logs.slice(0, 5)))
ws.close(); proc.kill(); process.exit(0)
