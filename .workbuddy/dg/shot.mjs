import { spawn } from 'node:child_process'
import { writeFileSync, rmSync, mkdirSync, readFileSync } from 'node:fs'

const EDGE = 'C:/Program Files (x86)/Microsoft/Edge/Application/msedge.exe'
const OUT = 'D:/openPro/codePath/codePath/.workbuddy/dg/shots'
const PORT = 9451
const PROFILE = 'C:/Users/14143/AppData/Local/Temp/cp-dg'
rmSync(PROFILE, { recursive: true, force: true })
mkdirSync(OUT, { recursive: true })

const proc = spawn(EDGE, [
  '--headless=new', `--remote-debugging-port=${PORT}`, `--user-data-dir=${PROFILE}`,
  '--enable-unsafe-swiftshader', '--hide-scrollbars', '--no-first-run',
  '--allow-file-access-from-files', '--window-size=1500,1600', 'about:blank',
], { stdio: 'ignore' })

const sleep = (ms) => new Promise((r) => setTimeout(r, ms))
let page
for (let i = 0; i < 80; i++) {
  try { const l = await (await fetch(`http://127.0.0.1:${PORT}/json/list`)).json(); page = l.find((t) => t.type === 'page'); if (page) break } catch {}
  await sleep(250)
}
const ws = new WebSocket(page.webSocketDebuggerUrl)
await new Promise((res, rej) => { ws.addEventListener('open', res, { once: true }); ws.addEventListener('error', rej, { once: true }) })
let id = 0
const pending = new Map()
ws.addEventListener('message', (e) => {
  const m = JSON.parse(e.data)
  if (m.id && pending.has(m.id)) { const p = pending.get(m.id); pending.delete(m.id); m.error ? p.reject(new Error(JSON.stringify(m.error))) : p.resolve(m.result) }
})
const send = (method, params = {}) => new Promise((resolve, reject) => { const i = ++id; pending.set(i, { resolve, reject }); ws.send(JSON.stringify({ id: i, method, params })) })
const ev = async (x) => (await send('Runtime.evaluate', { expression: x, returnByValue: true, awaitPromise: true })).result?.value

await send('Page.enable'); await send('Runtime.enable')
await send('Emulation.setDeviceMetricsOverride', { width: 1440, height: 1600, deviceScaleFactor: 2, mobile: false })

for (const theme of ['light', 'dark']) {
  const url = 'file:///D:/openPro/codePath/codePath/.workbuddy/dg/preview-' + theme + '.html'
  await send('Page.navigate', { url })
  await sleep(900)
  const n = await ev('document.querySelectorAll(".cell").length')
  for (let i = 0; i < n; i++) {
    const box = await ev(`(() => { const el = document.querySelectorAll('.cell')[${i}]; const r = el.getBoundingClientRect();
      return { x: r.x + scrollX, y: r.y + scrollY, w: r.width, h: r.height, slug: el.querySelector('h3').textContent } })()`)
    const shot = await send('Page.captureScreenshot', {
      format: 'png', captureBeyondViewport: true,
      clip: { x: box.x, y: box.y, width: Math.ceil(box.w), height: Math.ceil(box.h), scale: 2 },
    })
    writeFileSync(`${OUT}/${box.slug}-${theme}.png`, Buffer.from(shot.data, 'base64'))
  }
  console.log(theme, n, 'cells')
}
proc.kill()
console.log('done')
