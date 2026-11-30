import { spawn } from 'node:child_process'
import { writeFileSync, rmSync } from 'node:fs'

const EDGE = 'C:/Program Files (x86)/Microsoft/Edge/Application/msedge.exe'
const OUT = 'D:/openPro/codePath/codePath/.workbuddy/courses'
const PORT = 9421
const PROFILE = 'C:/Users/14143/AppData/Local/Temp/cp-courses'
rmSync(PROFILE, { recursive: true, force: true })

const proc = spawn(EDGE, [
  '--headless=new', `--remote-debugging-port=${PORT}`, `--user-data-dir=${PROFILE}`,
  '--enable-unsafe-swiftshader', '--hide-scrollbars', '--no-first-run',
  '--window-size=1440,1200', 'about:blank',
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
const logs = []
ws.addEventListener('message', (e) => {
  const m = JSON.parse(e.data)
  if (m.method === 'Log.entryAdded' && m.params.entry.level === 'error') logs.push(m.params.entry.text.slice(0, 160))
  if (m.method === 'Runtime.exceptionThrown') logs.push('EXC ' + (m.params.exceptionDetails.text || '').slice(0, 160))
  if (m.id && pending.has(m.id)) { const p = pending.get(m.id); pending.delete(m.id); m.error ? p.reject(new Error(JSON.stringify(m.error))) : p.resolve(m.result) }
})
const send = (method, params = {}) => new Promise((resolve, reject) => { const i = ++id; pending.set(i, { resolve, reject }); ws.send(JSON.stringify({ id: i, method, params })) })
const ev = async (x) => (await send('Runtime.evaluate', { expression: x, returnByValue: true, awaitPromise: true })).result?.value

await send('Page.enable'); await send('Runtime.enable'); await send('Log.enable')

const jobs = [
  { tag: 'cc-dark', route: 'learn', theme: 'dark', w: 1440, h: 1500 },
  { tag: 'cc-light', route: 'learn', theme: 'light', w: 1440, h: 1500 },
  { tag: 'cc-dark-mobile', route: 'learn', theme: 'dark', w: 390, h: 844 },
  { tag: 'home-dark', route: '', theme: 'dark', w: 1440, h: 1200 },
  { tag: 'lesson-py-dark', route: 'learn/python-basics/py-collections', theme: 'dark', w: 1440, h: 1300 },
  { tag: 'lesson-mysql-dark', route: 'learn/mysql-index-tuning/mysql-deep-paging', theme: 'dark', w: 1440, h: 1300 },
  { tag: 'lesson-node-light', route: 'learn/nodejs-server-basics/node-express', theme: 'light', w: 1440, h: 1300 },
  { tag: 'lesson-linux-mobile', route: 'learn/linux-command-line/linux-permissions', theme: 'dark', w: 390, h: 844 },
]

const report = []
for (const job of jobs) {
  await send('Emulation.setDeviceMetricsOverride', { width: job.w, height: job.h, deviceScaleFactor: 2, mobile: job.w < 700 })
  await send('Page.navigate', { url: 'http://localhost:5173/' })
  await sleep(1200)
  await ev(`localStorage.setItem('cp_theme', ${JSON.stringify(job.theme)})`)
  await send('Page.navigate', { url: `http://localhost:5173/${job.route}` })
  for (let i = 0; i < 50; i++) {
    await sleep(300)
    if (await ev(`document.body.innerText.length > 400`)) break
  }
  await sleep(1400)
  const info = await ev(`(() => {
    const cards = [...document.querySelectorAll('.course-grid .card, .course-grid a')]
    const icons = [...document.querySelectorAll('img[src*="/icons/courses/"]')]
    return {
      h1: document.querySelector('h1')?.innerText || '',
      cards: cards.length,
      icons: icons.length,
      brokenIcons: icons.filter((i) => !i.complete || i.naturalWidth === 0).map((i) => i.getAttribute('src')),
      iconNames: [...new Set(icons.map((i) => i.getAttribute('src').split('/').pop()))].slice(0, 30),
      overflowX: document.documentElement.scrollWidth - innerWidth,
    }
  })()`)
  const shot = await send('Page.captureScreenshot', { format: 'png', captureBeyondViewport: true, clip: { x: 0, y: 0, width: job.w, height: job.h, scale: 1 } })
  writeFileSync(`${OUT}/${job.tag}.png`, Buffer.from(shot.data, 'base64'))
  report.push({ ...job, ...info })
  console.log(JSON.stringify(report[report.length - 1]))
}

console.log('LOGS', JSON.stringify(logs))
ws.close(); proc.kill(); process.exit(0)
