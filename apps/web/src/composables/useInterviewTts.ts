/**
 * 面试官问题播报：浏览器 speechSynthesis（本地下行）。
 * LiveKit 远端音轨由 useInterviewRtc 订阅播放；本模块不依赖 SFU。
 */
export function createInterviewTts() {
  const supported = typeof window !== 'undefined' && 'speechSynthesis' in window

  let enabled = true
  let lastSpoken = ''

  function setEnabled(v: boolean) {
    enabled = v
    if (!v) stop()
  }

  function stop() {
    if (!supported) return
    try {
      window.speechSynthesis.cancel()
    } catch {
      /* ignore */
    }
  }

  function speak(text: string, opts?: { force?: boolean }) {
    if (!supported || !enabled) return
    const t = (text || '').trim()
    if (!t) return
    if (!opts?.force && t === lastSpoken) return
    lastSpoken = t
    stop()
    const u = new SpeechSynthesisUtterance(t)
    u.lang = 'zh-CN'
    // 略快于默认 1.0，接近正常对话节奏（过大易听不清）
    u.rate = 1.2
    u.pitch = 1
    // 优先中文语音
    const voices = window.speechSynthesis.getVoices()
    const zh = voices.find((v) => /zh[-_]?CN|Chinese/i.test(v.lang + v.name))
    if (zh) u.voice = zh
    window.speechSynthesis.speak(u)
  }

  /** 部分浏览器需用户手势后才加载 voices */
  function warmUp() {
    if (!supported) return
    try {
      window.speechSynthesis.getVoices()
    } catch {
      /* ignore */
    }
  }

  return {
    supported,
    get enabled() {
      return enabled
    },
    setEnabled,
    speak,
    stop,
    warmUp,
  }
}
