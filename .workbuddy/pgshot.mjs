import { spawn } from 'node:child_process'
import { writeFileSync, rmSync, mkdirSync } from 'node:fs'

const EDGE = 'C:/Program Files (x86)/Microsoft/Edge/Application/msedge.exe'
const OUT = 'D:/openPro/codePath/codePath/.workbuddy/pgshots'
const PORT = 9463
const PROFILE = 'C:/Users/14143/AppData/Local/Temp/cp-pg'
rmSync(PROFILE, { recursive: true, force: true })
mkdirSync(OUT, { recursive: true })

const targets = JSON.parse(process.argv[2] || '[]')

const proc = spawn(EDGE, [
  '--headless=new', `--remote-debugging-port=${PORT}`, `--user-data-dir=${PROFILE}`,
  '--enable-unsafe-swiftshader', '--hide-scrollbars', '--no-first-run',
  '--window-size=1500,1400', 'about:blank',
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
    const p = pending.get(m.id); pending.delete(m.id)
    m.error ? p.reject(new Error(JSON.stringify(m.error))) : p.resolve(m.result)
  }
})
const send = (method, params = {}) =>
  new Promise((resolve, reject) => {
    const i = ++id; pending.set(i, { resolve, reject })
    ws.send(JSON.stringify({ id: i, method, params }))
  })
const ev = async (x) =>
  (await send('Runtime.evaluate', { expression: x, returnByValue: true, awaitPromise: true })).result?.value

await send('Page.enable')
await send('Runtime.enable')

for (const t of targets) {
  await send('Emulation.setDeviceMetricsOverride', {
    width: t.w || 1440, height: t.h || 1400, deviceScaleFactor: t.dpr || 1.5, mobile: !!t.mobile,
  })
  await send('Emulation.setEmulatedMedia', {
    features: [{ name: 'prefers-color-scheme', value: t.theme || 'light' }],
  })
  await send('Page.navigate', { url: t.url })
  await sleep(t.wait || 2200)
  if (t.scrollTo) {
    await ev(`(() => { const el = document.querySelector('${t.scrollTo}'); if (el) el.scrollIntoView({block:'start'}); window.scrollBy(0, -70); return 1 })()`)
    await sleep(700)
  }
  if (t.click) {
    await ev(`(() => { const el = document.querySelector(${JSON.stringify(t.click)}); if (el) el.click(); return 1 })()`)
    await sleep(t.clickWait || 800)
  }
  const metrics = await ev(`(() => {
    const de = document.documentElement
    const fig = document.querySelector('.dg-fig__canvas')
    return {
      overflowX: de.scrollWidth - de.clientWidth,
      bodyText: (document.body.innerText || '').length,
      figCount: document.querySelectorAll('.dg-fig').length,
      figSvg: document.querySelectorAll('.dg-fig svg').length,
      figScroll: fig ? fig.scrollWidth - fig.clientWidth : -1,
      codeBlocks: document.querySelectorAll('.code-block, pre').length,
      tables: document.querySelectorAll('.prose table').length,
      h1: document.querySelector('h1')?.innerText || '',
      hint: (() => { const h = document.querySelector('.dg-fig__hint'); if (!h) return 'no-el'; const cs = getComputedStyle(h); return cs.display + '/' + cs.visibility + '/' + Math.round(h.getBoundingClientRect().height) })(),
      vw: window.innerWidth,
    }
  })()`)
  const shot = await send('Page.captureScreenshot', { format: 'png', captureBeyondViewport: false })
  writeFileSync(`${OUT}/${t.name}.png`, Buffer.from(shot.data, 'base64'))
  /* 可选：只截某个元素（放大核对小图标/小字），clipSelector + clipScale */
  if (t.clipSelector) {
    const r = await ev(`(() => { const el = document.querySelector(${JSON.stringify(t.clipSelector)}); if (!el) return null; const b = el.getBoundingClientRect(); return { x: b.x, y: b.y, w: b.width, h: b.height } })()`)
    if (r) {
      const pad = t.clipPad ?? 8
      const zoom = await send('Page.captureScreenshot', {
        format: 'png',
        clip: { x: r.x - pad, y: r.y - pad, width: r.w + pad * 2, height: r.h + pad * 2, scale: t.clipScale || 6 },
      })
      writeFileSync(`${OUT}/${t.name}-clip.png`, Buffer.from(zoom.data, 'base64'))
    }
  }
  console.log(JSON.stringify({ name: t.name, ...metrics }))
}

console.log('consoleErrors:', logs.length ? JSON.stringify(logs.slice(0, 5)) : 'none')
ws.close()
proc.kill()
process.exit(0)
