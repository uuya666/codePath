/**
 * 实时语音回答：getUserMedia + MediaRecorder 存证，Web Speech API 边说边出字。
 * WebRTC 信令见 useInterviewRtc（可复用同一 MediaStream）。
 */
export type LiveVoiceState = {
  supported: boolean
  speechSupported: boolean
  live: boolean
  level: number
  interim: string
  hint: string
}

type SpeechRec = {
  lang: string
  continuous: boolean
  interimResults: boolean
  onresult: ((ev: any) => void) | null
  onerror: ((ev: any) => void) | null
  onend: (() => void) | null
  start: () => void
  stop: () => void
  abort: () => void
}

function getSpeechRecognition(): (new () => SpeechRec) | null {
  const w = window as any
  return w.SpeechRecognition || w.webkitSpeechRecognition || null
}

export function createLiveVoice(opts: {
  onFinalText: (text: string) => void
  onInterim?: (text: string) => void
  onLevel?: (level: number) => void
  onHint?: (hint: string) => void
}) {
  let mediaStream: MediaStream | null = null
  let mediaRecorder: MediaRecorder | null = null
  let audioChunks: BlobPart[] = []
  let recognition: SpeechRec | null = null
  let audioCtx: AudioContext | null = null
  let analyser: AnalyserNode | null = null
  let raf = 0
  let wantLive = false

  const speechSupported = !!getSpeechRecognition()
  const supported = typeof navigator !== 'undefined'
    && !!navigator.mediaDevices
    && typeof navigator.mediaDevices.getUserMedia === 'function'
    && typeof window !== 'undefined'
    && typeof (window as unknown as { MediaRecorder?: unknown }).MediaRecorder === 'function'

  function setHint(h: string) {
    opts.onHint?.(h)
  }

  function tickLevel() {
    if (!analyser) return
    const data = new Uint8Array(analyser.frequencyBinCount)
    analyser.getByteTimeDomainData(data)
    let sum = 0
    for (let i = 0; i < data.length; i++) {
      const v = (data[i] - 128) / 128
      sum += v * v
    }
    const rms = Math.sqrt(sum / data.length)
    opts.onLevel?.(Math.min(1, rms * 4))
    raf = requestAnimationFrame(tickLevel)
  }

  async function start(): Promise<void> {
    if (!supported) {
      throw new Error('当前浏览器不支持麦克风实时采集')
    }
    wantLive = true
    audioChunks = []
    mediaStream = await navigator.mediaDevices.getUserMedia({
      audio: { echoCancellation: true, noiseSuppression: true },
    })
    const mime = MediaRecorder.isTypeSupported('audio/webm;codecs=opus')
      ? 'audio/webm;codecs=opus'
      : MediaRecorder.isTypeSupported('audio/webm')
        ? 'audio/webm'
        : undefined
    mediaRecorder = mime
      ? new MediaRecorder(mediaStream, { mimeType: mime })
      : new MediaRecorder(mediaStream)
    mediaRecorder.ondataavailable = (ev) => {
      if (ev.data.size > 0) audioChunks.push(ev.data)
    }
    mediaRecorder.start(1000)

    try {
      audioCtx = new AudioContext()
      const src = audioCtx.createMediaStreamSource(mediaStream)
      analyser = audioCtx.createAnalyser()
      analyser.fftSize = 512
      src.connect(analyser)
      raf = requestAnimationFrame(tickLevel)
    } catch {
      // 电平可选
    }

    const SR = getSpeechRecognition()
    if (SR) {
      recognition = new SR()
      recognition.lang = 'zh-CN'
      recognition.continuous = true
      recognition.interimResults = true
      recognition.onresult = (ev: any) => {
        let interim = ''
        let finalChunk = ''
        for (let i = ev.resultIndex; i < ev.results.length; i++) {
          const r = ev.results[i]
          const t = r[0]?.transcript || ''
          if (r.isFinal) finalChunk += t
          else interim += t
        }
        if (finalChunk) opts.onFinalText(finalChunk)
        opts.onInterim?.(interim)
      }
      recognition.onerror = (ev: any) => {
        if (ev?.error === 'not-allowed') setHint('未授权麦克风/语音识别')
        else if (ev?.error !== 'aborted' && ev?.error !== 'no-speech') {
          setHint(`语音识别：${ev?.error || '异常'}（仍会保存录音）`)
        }
      }
      recognition.onend = () => {
        if (wantLive && recognition) {
          try { recognition.start() } catch { /* ignore */ }
        }
      }
      try {
        recognition.start()
        setHint('实时聆听中…边说边出字，点停止后上传录音')
      } catch {
        setHint('实时转写不可用，仍在录音，停止后可上传')
      }
    } else {
      setHint('浏览器无 Web Speech，已用麦克风录音；停止后上传并由服务端转写')
    }
  }

  async function stop(): Promise<Blob | null> {
    wantLive = false
    opts.onInterim?.('')
    opts.onLevel?.(0)
    if (raf) cancelAnimationFrame(raf)
    raf = 0
    try { recognition?.stop() } catch { /* ignore */ }
    recognition = null

    const blob = await new Promise<Blob | null>((resolve) => {
      if (!mediaRecorder || mediaRecorder.state === 'inactive') {
        resolve(null)
        return
      }
      mediaRecorder.onstop = () => {
        const b = new Blob(audioChunks, { type: mediaRecorder?.mimeType || 'audio/webm' })
        resolve(b.size ? b : null)
      }
      try { mediaRecorder.stop() } catch { resolve(null) }
    })

    mediaStream?.getTracks().forEach((t) => t.stop())
    mediaStream = null
    mediaRecorder = null
    audioChunks = []
    try { await audioCtx?.close() } catch { /* ignore */ }
    audioCtx = null
    analyser = null
    return blob
  }

  function dispose() {
    wantLive = false
    void stop()
  }

  function getStream() {
    return mediaStream
  }

  return { supported, speechSupported, start, stop, dispose, getStream }
}
