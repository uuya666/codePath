/* 验收：集训营列表页的筛选条只剩 4 个 chip，旧的场景深链回落到「全部」 */
import { spawn } from 'node:child_process'
import { writeFileSync, rmSync, mkdirSync } from 'node:fs'

const EDGE = 'C:/Program Files (x86)/Microsoft/Edge/Application/msedge.exe'
const OUT = 'D:/openPro/codePath/codePath/.workbuddy/pgshots'
const PORT = 9483
const PROFILE = 'C:/Users/14143/AppData/Local/Temp/cp-camps'
rmSync(PROFILE, { recursive: true, force: true })
mkdirSync(OUT, { recursive: true })

const proc = spawn(EDGE, [
  '--headless=new', `--remote-debugging-port=${PORT}`, `--user-data-dir=${PROFILE}`,
  '--enable-unsafe-swiftshader', '--hide-scrollbars', '--no-first-run',
  '--window-size=1440,1000', 'about:blank',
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
const errs = []
ws.addEventListener('message', (e) => {
  const m = JSON.parse(e.data)
  if (m.method === 'Runtime.exceptionThrown') errs.push(m.params.exceptionDetails.text)
  if (m.id && pending.has(m.id)) { pending.get(m.id)(m); pending.delete(m.id) }
})
const send = (method, params = {}) => new Promise((res) => { const mid = ++id; pending.set(mid, res); ws.send(JSON.stringify({ id: mid, method, params })) })
const ev = async (expr) => (await send('Runtime.evaluate', { expression: expr, returnByValue: true, awaitPromise: true })).result?.result?.value

await send('Runtime.enable')
await send('Page.enable')
await send('Page.navigate', { url: 'http://localhost:5173/camps' })
await sleep(1600)
await ev(`localStorage.setItem('cp_theme_v2', JSON.stringify({base:'dark',followSystem:false})); localStorage.setItem('cp_theme','dark'); 1`)
await send('Page.navigate', { url: 'http://localhost:5173/camps' })
await sleep(2600)

const probe = `(() => {
  const row = document.querySelector('.filters')
  if (!row) return { none: true }
  const chips = [...row.querySelectorAll('.chip')].map((b) => b.textContent.trim())
  const r = row.getBoundingClientRect()
  return { chips, count: chips.length, y: Math.round(r.top), h: Math.round(r.height), cards: document.querySelectorAll('.ccard').length }
})()`
console.log('DARK', JSON.stringify(await ev(probe)))
let shot = await send('Page.captureScreenshot', { format: 'png' })
writeFileSync(`${OUT}/camps-filters-dark.png`, Buffer.from(shot.result.data, 'base64'))

/* 旧深链应该回落到「全部」而不是「筛选中但没有 chip 高亮」 */
await send('Page.navigate', { url: 'http://localhost:5173/camps?filter=erp' })
await sleep(2200)
console.log('DEEP_LINK', JSON.stringify(await ev(`(() => {
  const on = [...document.querySelectorAll('.filters .chip')].filter((b) => b.classList.contains('on')).map((b) => b.textContent.trim())
  return { on, cards: document.querySelectorAll('.ccard').length, url: location.search }
})()`)))

/* 官方 / 进行中 仍能筛 */
const pt = await ev(`(() => {
  const b = [...document.querySelectorAll('.filters .chip')].find((x) => x.textContent.trim() === '官方')
  const r = b.getBoundingClientRect()
  return { x: Math.round(r.left + r.width / 2), y: Math.round(r.top + r.height / 2) }
})()`)
await send('Input.dispatchMouseEvent', { type: 'mousePressed', x: pt.x, y: pt.y, button: 'left', clickCount: 1 })
await send('Input.dispatchMouseEvent', { type: 'mouseReleased', x: pt.x, y: pt.y, button: 'left', clickCount: 1 })
await sleep(700)
console.log('OFFICIAL', JSON.stringify(await ev(`(() => {
  const on = [...document.querySelectorAll('.filters .chip')].filter((b) => b.classList.contains('on')).map((b) => b.textContent.trim())
  return { on, cards: document.querySelectorAll('.ccard').length, url: location.search }
})()`)))

for (const t of ['light', 'dark']) {
  await ev(`localStorage.setItem('cp_theme_v2', JSON.stringify({base:'${t}',followSystem:false})); localStorage.setItem('cp_theme','${t}'); 1`)
  await send('Page.navigate', { url: 'http://localhost:5173/camps' })
  await sleep(2200)
  shot = await send('Page.captureScreenshot', { format: 'png' })
  writeFileSync(`${OUT}/camps-filters-${t}.png`, Buffer.from(shot.result.data, 'base64'))
}

console.log('ERRORS', JSON.stringify(errs.slice(0, 4)))
ws.close(); proc.kill(); process.exit(0)
