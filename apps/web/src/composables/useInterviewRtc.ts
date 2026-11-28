/**
 * 面试 WebRTC：优先 LiveKit SFU；未配置时本机 SDP 信令 + local-coach。
 * 媒体存证仍由 MediaRecorder → /voice 负责；面试官 TTS 可发布到 LiveKit 房间。
 */
import { http } from '../api/http'

type IceCandidateInit = {
  candidate?: string
  sdpMid?: string | null
  sdpMLineIndex?: number | null
}

type RtcSignal = {
  type: string
  role: string
  sdp?: string
  sdpType?: string
  candidate?: IceCandidateInit
}

type SfuToken = {
  provider: string
  url: string
  token: string
  room: string
  identity: string
}

type LiveKitRoomLike = {
  on: (ev: string, cb: (...args: any[]) => void) => void
  connect: (url: string, token: string) => Promise<void>
  disconnect: () => Promise<void> | void
  localParticipant: {
    publishTrack: (track: MediaStreamTrack, opts?: Record<string, unknown>) => Promise<unknown>
    unpublishTrack: (track: MediaStreamTrack) => Promise<unknown> | unknown
  }
}

let remoteAudioEl: HTMLAudioElement | null = null

function playRemoteAudio(track: { attach: () => HTMLMediaElement; kind?: string }) {
  try {
    const el = track.attach() as HTMLAudioElement
    el.autoplay = true
    el.setAttribute('playsinline', 'true')
    void el.play().catch(() => {
      /* 需用户手势时忽略 */
    })
    remoteAudioEl = el
  } catch {
    /* ignore */
  }
}

export function createInterviewRtc(opts: {
  sessionId: () => number | null
  onState?: (s: string) => void
  onHint?: (h: string) => void
  /** 服务端 LiveKit SendData / 远端 Data：拉取 TTS（调用方负责鉴权与去重） */
  onRemoteTts?: (info: { path: string; textHash?: string }) => void
}) {
  let pc: RTCPeerConnection | null = null
  let coachPc: RTCPeerConnection | null = null
  let livekitRoom: LiveKitRoomLike | null = null
  let lkModule: typeof import('livekit-client') | null = null
  let mode: 'idle' | 'livekit' | 'signaling' = 'idle'
  let role = 'candidate'
  let handlingRemote = false
  let ttsPublication: { track: MediaStreamTrack; ctx: AudioContext; source: AudioBufferSourceNode } | null = null
  let lastLocalTtsHash = ''
  let lastLocalTtsAt = 0

  const rtcSupported = typeof RTCPeerConnection !== 'undefined'

  function markLocalTts(textHash?: string) {
    if (!textHash) return
    lastLocalTtsHash = textHash
    lastLocalTtsAt = Date.now()
  }

  function isLocalTtsEcho(textHash?: string) {
    if (!textHash || !lastLocalTtsHash) return false
    return textHash === lastLocalTtsHash && Date.now() - lastLocalTtsAt < 10000
  }

  function handleTtsDataPayload(raw: Uint8Array | ArrayBuffer | string, topic?: string) {
    if (topic && topic !== 'interviewer-tts') return
    try {
      const text = typeof raw === 'string'
        ? raw
        : new TextDecoder().decode(raw instanceof ArrayBuffer ? new Uint8Array(raw) : raw)
      const data = JSON.parse(text) as { type?: string; path?: string; textHash?: string }
      if (data?.type && data.type !== 'interviewer-tts') return
      if (!data?.path) return
      if (isLocalTtsEcho(data.textHash)) return
      opts.onRemoteTts?.({ path: data.path, textHash: data.textHash })
      hint('收到服务端 TTS 通知（LiveKit Data）')
    } catch {
      /* ignore */
    }
  }

  function hint(h: string) {
    opts.onHint?.(h)
  }

  function state(s: string) {
    opts.onState?.(s)
  }

  async function postSignal(body: RtcSignal) {
    const id = opts.sessionId()
    if (!id) return
    await http.post(`/interviews/${id}/rtc/signal`, body)
  }

  async function connectLiveKitRoom(): Promise<boolean> {
    if (livekitRoom && mode === 'livekit') return true
    const id = opts.sessionId()
    if (!id) return false
    let meta: { sfu?: boolean }
    try {
      const { data } = await http.get(`/interviews/${id}/rtc`)
      meta = data
    } catch {
      return false
    }
    if (!meta?.sfu) return false

    let tokenResp: SfuToken
    try {
      const { data } = await http.post(`/interviews/${id}/rtc/sfu-token`)
      tokenResp = data
    } catch {
      return false
    }
    if (!tokenResp?.token || !tokenResp.url) return false

    try {
      const lk = await import('livekit-client')
      lkModule = lk
      const room = new lk.Room({
        adaptiveStream: true,
        dynacast: true,
      }) as unknown as LiveKitRoomLike
      room.on('disconnected', () => {
        mode = 'idle'
        livekitRoom = null
        state('idle')
      })
      room.on('trackSubscribed', (track: any) => {
        if (track?.kind === 'audio' || track?.kind === lk.Track.Kind.Audio) {
          playRemoteAudio(track)
          hint('已收到 LiveKit 下行音轨')
        }
      })
      room.on('dataReceived', (payload: Uint8Array, _p: unknown, _k: unknown, topic?: string) => {
        handleTtsDataPayload(payload, topic)
      })
      await room.connect(tokenResp.url, tokenResp.token)
      livekitRoom = room
      mode = 'livekit'
      state('connected')
      hint(`LiveKit SFU 已入房 ${tokenResp.room}`)
      return true
    } catch (e: any) {
      hint(`LiveKit 连接失败：${e?.message || e}`)
      return false
    }
  }

  async function tryLiveKit(stream: MediaStream): Promise<boolean> {
    const ok = await connectLiveKitRoom()
    if (!ok || !livekitRoom || !lkModule) return false
    try {
      for (const track of stream.getAudioTracks()) {
        await livekitRoom.localParticipant.publishTrack(track, {
          source: lkModule.Track.Source.Microphone,
          name: 'interview-mic',
        })
      }
      return true
    } catch (e: any) {
      hint(`LiveKit 发布麦克风失败，回退本机信令：${e?.message || e}`)
      return false
    }
  }

  async function stopTtsTrack() {
    if (!ttsPublication) return
    const pub = ttsPublication
    ttsPublication = null
    try {
      pub.source.stop()
    } catch {
      /* ignore */
    }
    try {
      pub.track.stop()
    } catch {
      /* ignore */
    }
    if (livekitRoom) {
      try {
        await livekitRoom.localParticipant.unpublishTrack(pub.track)
      } catch {
        /* ignore */
      }
    }
    try {
      await pub.ctx.close()
    } catch {
      /* ignore */
    }
  }

  /**
   * 将面试官 TTS（mp3/wav blob）解码后发布到 LiveKit，供房间内其他端订阅。
   * 未入房时会尝试仅 SFU 入房（无麦克风亦可）。
   */
  async function publishInterviewerTts(blob: Blob): Promise<boolean> {
    if (!blob?.size) return false
    const connected = mode === 'livekit' && livekitRoom
      ? true
      : await connectLiveKitRoom()
    if (!connected || !livekitRoom || !lkModule) return false

    await stopTtsTrack()
    try {
      const ctx = new AudioContext()
      const buf = await ctx.decodeAudioData(await blob.arrayBuffer())
      const source = ctx.createBufferSource()
      source.buffer = buf
      const dest = ctx.createMediaStreamDestination()
      source.connect(dest)
      // 本地不经扬声器再播一遍（页面已用 Audio 播放）；只推 SFU
      const track = dest.stream.getAudioTracks()[0]
      if (!track) {
        await ctx.close()
        return false
      }
      await livekitRoom.localParticipant.publishTrack(track, {
        name: 'interviewer-tts',
        source: lkModule.Track.Source.Unknown,
      })
      ttsPublication = { track, ctx, source }
      source.onended = () => {
        void stopTtsTrack()
      }
      source.start(0)
      hint('面试官 TTS 已推送到 LiveKit')
      return true
    } catch (e: any) {
      hint(`TTS 推流失败：${e?.message || e}`)
      await stopTtsTrack()
      return false
    }
  }

  /** Java Integer.toHexString(String.hashCode())，对齐服务端 textHash */
  function javaStringHashHex(text: string) {
    let h = 0
    const s = text.slice(0, 500)
    for (let i = 0; i < s.length; i++) {
      h = (Math.imul(31, h) + s.charCodeAt(i)) | 0
    }
    return (h >>> 0).toString(16)
  }

  /** 标记本端刚播过的 TTS，避免服务端 Data/SSE 回声双播 */
  function noteLocalTts(text: string) {
    markLocalTts(javaStringHashHex(text))
  }

  async function ensureCoachAnswers(offerSdp: string, offerType: string) {
    if (coachPc) {
      try {
        coachPc.close()
      } catch {
        /* ignore */
      }
      coachPc = null
    }
    coachPc = new RTCPeerConnection({
      iceServers: [{ urls: 'stun:stun.l.google.com:19302' }],
    })
    coachPc.onicecandidate = (ev) => {
      if (!ev.candidate) return
      void postSignal({
        type: 'ice',
        role: 'local-coach',
        candidate: ev.candidate.toJSON() as IceCandidateInit,
      })
    }
    coachPc.ontrack = () => {
      hint('WebRTC：面试官端已收到音频轨（本地应答）')
    }
    await coachPc.setRemoteDescription({ type: offerType as RTCSdpType, sdp: offerSdp })
    const answer = await coachPc.createAnswer()
    await coachPc.setLocalDescription(answer)
    await postSignal({
      type: 'answer',
      role: 'local-coach',
      sdp: answer.sdp || '',
      sdpType: answer.type,
    })
  }

  async function handleSignal(raw: RtcSignal) {
    if (mode === 'livekit') return
    if (!raw?.type || raw.role === role) return
    if (!pc) return
    if (raw.type === 'answer' && raw.sdp) {
      if (pc.signalingState !== 'have-local-offer') return
      handlingRemote = true
      try {
        await pc.setRemoteDescription({
          type: (raw.sdpType || 'answer') as RTCSdpType,
          sdp: raw.sdp,
        })
        state('connected')
        hint('WebRTC 信令已接通（signaling-only）')
      } finally {
        handlingRemote = false
      }
      return
    }
    if (raw.type === 'ice' && raw.candidate && pc.remoteDescription) {
      try {
        await pc.addIceCandidate(raw.candidate)
      } catch {
        /* ignore late ice */
      }
    }
  }

  async function startSignaling(stream: MediaStream) {
    mode = 'signaling'
    role = 'candidate'
    state('connecting')
    pc = new RTCPeerConnection({
      iceServers: [{ urls: 'stun:stun.l.google.com:19302' }],
    })
    for (const track of stream.getAudioTracks()) {
      pc.addTrack(track, stream)
    }
    pc.onicecandidate = (ev) => {
      if (!ev.candidate) return
      void postSignal({
        type: 'ice',
        role,
        candidate: ev.candidate.toJSON() as IceCandidateInit,
      })
    }
    pc.onconnectionstatechange = () => {
      state(pc?.connectionState || 'closed')
    }
    await postSignal({ type: 'join', role })
    const offer = await pc.createOffer({ offerToReceiveAudio: true })
    await pc.setLocalDescription(offer)
    await postSignal({
      type: 'offer',
      role,
      sdp: offer.sdp || '',
      sdpType: offer.type,
    })
    await ensureCoachAnswers(offer.sdp || '', offer.type)
    hint('WebRTC 本机信令已建立（未启用 LiveKit SFU）')
  }

  async function start(stream: MediaStream) {
    if (!rtcSupported) {
      hint('当前浏览器不支持 WebRTC')
      return
    }
    const id = opts.sessionId()
    if (!id) return
    await stop()
    state('connecting')
    const usedSfu = await tryLiveKit(stream)
    if (!usedSfu) {
      await startSignaling(stream)
    }
  }

  async function stop() {
    const id = opts.sessionId()
    await stopTtsTrack()
    if (livekitRoom) {
      try {
        await livekitRoom.disconnect()
      } catch {
        /* ignore */
      }
      livekitRoom = null
    }
    lkModule = null
    if (remoteAudioEl) {
      try {
        remoteAudioEl.pause()
        remoteAudioEl.remove()
      } catch {
        /* ignore */
      }
      remoteAudioEl = null
    }
    if (mode === 'signaling' && id) {
      try {
        await postSignal({ type: 'leave', role })
      } catch {
        /* ignore */
      }
    }
    if (pc) {
      try {
        pc.close()
      } catch {
        /* ignore */
      }
      pc = null
    }
    if (coachPc) {
      try {
        coachPc.close()
      } catch {
        /* ignore */
      }
      coachPc = null
    }
    mode = 'idle'
    state('idle')
  }

  return {
    rtcSupported,
    start,
    stop,
    handleSignal,
    publishInterviewerTts,
    noteLocalTts,
    isLocalTtsEcho,
    ensureSfu: connectLiveKitRoom,
    get mode() {
      return mode
    },
    get handling() {
      return handlingRemote
    },
  }
}
