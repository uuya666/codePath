<template>
  <div class="page page--narrow">
    <header class="page-head">
      <div>
        <h1>AI 模拟面试</h1>
      </div>
      <div class="page-actions">
        <button v-if="session" class="btn ghost" type="button" @click="backToSetup">返回列表</button>
        <span class="tag">结构化评分</span>
      </div>
    </header>

    <!-- 开场：还没有会话 -->
    <section v-if="!session" class="panel setup">
      <div class="section-head">
        <h2>开始一场面试</h2>
        <span class="tag plain">未登录不可开始</span>
      </div>
      <div v-if="error" class="notice notice--err">
        <div class="err-row">
          <span>{{ error }}</span>
          <button class="btn ghost sm" type="button" @click="error = ''">知道了</button>
        </div>
      </div>
      <p v-if="starting" class="empty setup-loading">正在创建会话并出题…</p>
      <div class="fields">
        <label class="field">
          <span>岗位方向</span>
          <input
            ref="roleInput"
            class="input"
            v-model="form.targetRole"
            placeholder="如：Java 后端"
            :disabled="starting"
          />
        </label>
        <label class="field">
          <span>难度</span>
          <AppSelect v-model="form.difficulty" :options="difficultyOptions" :disabled="starting" aria-label="难度" />
        </label>
        <label class="field wide">
          <span>面试主题</span>
          <input class="input" v-model="form.topic" placeholder="如：面向对象与分层" :disabled="starting" />
        </label>
        <label class="field wide">
          <span>面试官角色</span>
          <AppSelect v-model="form.persona" :options="personaOptions" :disabled="starting" aria-label="面试官角色" />
        </label>
      </div>
      <div class="setup-foot">
        <button class="btn" :disabled="!auth.token || starting" @click="start">
          {{ starting ? '正在出题…' : '开始面试' }}
        </button>
        <p v-if="!auth.token" class="notice notice--warn login-hint">
          请先
          <RouterLink :to="{ path: '/login', query: { redirect: '/interview' } }">登录</RouterLink>
          后再开始面试
        </p>
      </div>
    </section>

    <section v-if="!session && auth.token" class="panel history">
      <div class="section-head">
        <h2>历史面试</h2>
        <button class="btn ghost sm" type="button" :disabled="historyLoading" @click="loadHistory">
          {{ historyLoading ? '加载中…' : '刷新' }}
        </button>
      </div>
      <p v-if="historyLoading" class="empty">加载历史…</p>
      <p v-else-if="!history.length" class="empty">
        暂无历史。填上方表单开第一场，或先去
        <RouterLink to="/practice">练习沙箱</RouterLink>
        热身。
      </p>
      <div v-else class="hist-list">
        <div
          v-for="h in history"
          :key="h.sessionId"
          class="hist-item"
        >
          <button
            type="button"
            class="hist-main"
            :disabled="openingId === h.sessionId"
            @click="openSession(h.sessionId)"
          >
            <div class="hist-top">
              <b>#{{ h.sessionId }} · {{ h.topic || '未命名主题' }}</b>
              <span class="tag">{{ h.status }}</span>
            </div>
            <p class="hist-meta">
              {{ h.targetRole || '—' }} · {{ h.difficulty || '—' }}
              <template v-if="h.hasReport"> · 总分 {{ h.totalScore }}</template>
              <template v-if="h.templateResult"> · 模板降级</template>
            </p>
            <p class="hist-meta mono">{{ h.finishedAt || h.createdAt }}</p>
          </button>
          <button
            type="button"
            class="btn ghost sm hist-del"
            :disabled="deletingId === h.sessionId"
            @click="removeSession(h.sessionId)"
          >{{ deletingId === h.sessionId ? '删除中…' : '删除' }}</button>
        </div>
      </div>
    </section>

    <!-- 面试进行中 -->
    <div v-else class="stack">
      <section class="panel session">
        <div class="session-row">
          <span class="mono key">#{{ session.sessionId }}</span>
          <span class="tag">{{ session.status }}</span>
          <span class="meta">剩余问题约 {{ session.remainingQuestions ?? 0 }}</span>
          <span v-if="session.tokenBudget != null" class="meta mono">
            token {{ session.tokenUsed ?? 0 }}/{{ session.tokenBudget }}
          </span>
        </div>
      </section>

      <section class="panel qa">
        <div v-if="streamHint" class="stream">{{ streamHint }}</div>
        <details v-if="reportPreview" class="report-preview" open>
          <summary class="muted">报告 JSON 预览（生成中）</summary>
          <pre class="mono pre">{{ reportPreview }}</pre>
        </details>
        <div v-if="liveQuestion || session.currentQuestion" class="q">
          <div class="q-head">
            <span class="who">面试官</span>
            <label v-if="interviewTts.supported" class="tts-toggle">
              <input type="checkbox" :checked="ttsOn" @change="toggleTts" />
              朗读问题
            </label>
            <button
              v-if="interviewTts.supported"
              type="button"
              class="btn ghost mini"
              @click="speakNow"
            >重读</button>
          </div>
          <p>{{ liveQuestion || session.currentQuestion }}</p>
        </div>

        <template v-if="session.status === 'ACTIVE'">
          <textarea
            class="textarea"
            v-model="answer"
            :placeholder="liveMode ? '实时语音会写入这里，也可手动修改' : '输入你的回答，或使用下方语音录入'"
          />
          <div v-if="liveMode && (liveInterim || liveLevel > 0)" class="live-meter">
            <div class="bar"><i :style="{ width: Math.round(liveLevel * 100) + '%' }"></i></div>
            <span v-if="liveInterim" class="interim">{{ liveInterim }}</span>
          </div>
          <div class="toolbar">
            <button class="btn" :disabled="sending" @click="send">提交回答</button>
            <button
              class="btn ghost"
              :disabled="sending || voiceBusy || liveMode"
              @click="recording ? stopVoice() : startVoice()"
            >{{ recording ? '停止录音' : '语音回答' }}</button>
            <button
              class="btn ghost"
              :disabled="sending || voiceBusy || recording"
              @click="liveMode ? stopLiveVoice() : startLiveVoice()"
            >{{ liveMode ? '停止实时语音' : '实时语音' }}</button>
            <button class="btn ghost" :disabled="finishing" @click="finish">结束并生成报告</button>
          </div>
          <p v-if="rtcModeHint" class="hint muted">{{ rtcModeHint }}</p>
        </template>

        <p v-if="voiceHint" class="hint">{{ voiceHint }}</p>
        <div v-if="error" class="notice notice--err">
          <div class="err-row">
            <span>{{ error }}</span>
            <button class="btn ghost sm" type="button" @click="error = ''">知道了</button>
          </div>
        </div>
      </section>

      <!-- 报告 -->
      <section v-if="session.report" class="panel report">
        <div class="section-head">
          <h2>面试报告</h2>
          <div style="display:flex;align-items:center;gap:10px;flex-wrap:wrap">
            <span class="score mono">{{ session.report.totalScore }}<i>总分</i></span>
            <button class="btn ghost" :disabled="exporting" @click="exportReport">
              {{ exporting ? '导出中…' : '导出 JSON' }}
            </button>
          </div>
        </div>
        <p v-if="exportHint" class="hint" style="margin-top:0">{{ exportHint }}</p>

        <div v-if="session.report.templateResult" class="notice notice--warn">
          <b>模板降级结果</b>
          <p>
            未调用或未成功使用真实模型，以下分数与建议来自本地模板，<em>不是</em>新的 AI 分析。
            可在运营后台查看 AI 调用日志与 Provider 自检。
          </p>
        </div>

        <div ref="chartEl" class="score-chart" />

        <div class="report-grid">
          <div class="rep-block">
            <h3>证据</h3>
            <ul v-if="evidenceItems.length" class="rep-list">
              <li v-for="(e, i) in evidenceItems" :key="'e'+i">{{ e }}</li>
            </ul>
            <p v-else class="mono pre">{{ session.report.evidenceJson }}</p>
          </div>
          <div class="rep-block">
            <h3>建议</h3>
            <ul v-if="suggestionItems.length" class="rep-list">
              <li v-for="(s, i) in suggestionItems" :key="'s'+i">{{ s }}</li>
            </ul>
            <p v-else class="mono pre">{{ session.report.suggestionsJson }}</p>
          </div>
        </div>

        <div class="weak">
          <h3>薄弱点回链</h3>
          <ul>
            <li v-for="w in session.report.weaknesses || []" :key="w.weaknessId">
              <div class="w-head">
                <RouterLink
                  v-if="w.knowledgeCode"
                  class="w-name"
                  :to="`/knowledge/${encodeURIComponent(w.knowledgeCode)}`"
                >
                  <b>{{ w.knowledgeName }}</b>
                </RouterLink>
                <b v-else>{{ w.knowledgeName }}</b>
                <span class="mono">{{ w.knowledgeCode }}</span>
              </div>
              <p class="w-tip">{{ w.suggestion }}</p>
              <div class="w-links">
                <RouterLink
                  v-for="l in w.relatedLessons || []"
                  :key="`${l.courseSlug}/${l.lessonSlug}`"
                  class="tag link"
                  :to="`/learn/${l.courseSlug}/${l.lessonSlug}`"
                >{{ l.lessonTitle }}</RouterLink>
                <RouterLink
                  v-for="p in w.relatedProblems || []"
                  :key="p.id"
                  class="tag link"
                  :to="`/problems/${p.slug}`"
                >题：{{ p.title }}</RouterLink>
                <RouterLink
                  v-if="!(w.relatedLessons?.length || w.relatedProblems?.length)"
                  class="tag link"
                  to="/learn"
                >去学习站</RouterLink>
                <RouterLink class="tag link" to="/mistakes">错题本</RouterLink>
              </div>
            </li>
          </ul>
        </div>
      </section>
    </div>
  </div>
</template>

<script setup lang="ts">
import { computed, nextTick, onMounted, onUnmounted, reactive, ref, watch } from 'vue'
import type { ECharts } from 'echarts'
import { useRoute, useRouter } from 'vue-router'
import AppSelect from '../../components/AppSelect.vue'
import { createLiveVoice } from '../../composables/useLiveVoice'
import { createInterviewRtc } from '../../composables/useInterviewRtc'
import { createInterviewTts } from '../../composables/useInterviewTts'
import { http } from '../../api/http'
import { useAuthStore } from '../../stores/auth'

const auth = useAuthStore()
const route = useRoute()
const router = useRouter()

function syncSessionQuery(id: number | null) {
  const query = { ...route.query } as Record<string, string>
  if (id == null) delete query.session
  else query.session = String(id)
  void router.replace({ query })
}

const difficultyOptions = [
  { value: 'EASY', label: '简单' },
  { value: 'MEDIUM', label: '中等' },
  { value: 'HARD', label: '困难' },
]
const personaOptions = [
  { value: 'tech', label: '技术面试官' },
  { value: 'hr', label: 'HR 面试官' },
  { value: 'manager', label: '业务/团队负责人' },
]
const INTERVIEW_FORM_KEY = 'codepath.interview.form'
function loadSavedForm() {
  try {
    const raw = localStorage.getItem(INTERVIEW_FORM_KEY)
    if (!raw) return null
    return JSON.parse(raw) as Partial<{
      targetRole: string
      difficulty: string
      topic: string
      persona: string
    }>
  } catch {
    return null
  }
}
const savedForm = loadSavedForm()
const form = reactive({
  targetRole: savedForm?.targetRole || 'Java后端',
  difficulty: savedForm?.difficulty || 'MEDIUM',
  topic: savedForm?.topic || '面向对象与分层',
  persona: savedForm?.persona || 'tech',
})

function persistForm() {
  try {
    localStorage.setItem(INTERVIEW_FORM_KEY, JSON.stringify({ ...form }))
  } catch {
    /* ignore */
  }
}

async function prefillFromProfile() {
  if (!auth.token) return
  try {
    const { data } = await http.get('/auth/me')
    if (data?.targetRole && (!savedForm?.targetRole || form.targetRole === 'Java后端')) {
      form.targetRole = data.targetRole
    }
  } catch {
    /* ignore */
  }
}

const session = ref<any>(null)
const roleInput = ref<HTMLInputElement | null>(null)
const answer = ref('')
const starting = ref(false)
const sending = ref(false)
const finishing = ref(false)
const exporting = ref(false)
const exportHint = ref('')
const reportPreview = ref('')
const error = ref('')
const history = ref<any[]>([])
const historyLoading = ref(false)
const openingId = ref<number | null>(null)
const deletingId = ref<number | null>(null)

async function loadHistory() {
  if (!auth.token) {
    history.value = []
    return
  }
  historyLoading.value = true
  try {
    const { data } = await http.get('/interviews', { params: { limit: 20 } })
    history.value = Array.isArray(data) ? data : []
  } catch {
    history.value = []
  } finally {
    historyLoading.value = false
  }
}

async function refreshRtcStatus(sessionId: number) {
  try {
    const { data } = await http.get(`/interviews/${sessionId}/rtc`)
    if (data?.mode === 'livekit' || data?.sfu) {
      rtcModeHint.value = '实时语音通道：LiveKit SFU（启用后点「实时语音」入房）'
    } else {
      rtcModeHint.value = '实时语音通道：本机信令（未启用 LiveKit 时的降级；见 docs/ops-stack.md）'
    }
  } catch {
    rtcModeHint.value = ''
  }
}

async function openSession(id: number) {
  openingId.value = id
  error.value = ''
  try {
    const { data } = await http.get(`/interviews/${id}`)
    session.value = data
    liveQuestion.value = data.currentQuestion || ''
    syncSessionQuery(id)
    if (data.status === 'ACTIVE') {
      openSse(data.sessionId)
      if (data.currentQuestion) speakQuestion(data.currentQuestion)
      void refreshRtcStatus(data.sessionId)
    } else {
      closeSse()
      rtcModeHint.value = ''
    }
  } catch (e: any) {
    error.value = e?.message || '打开会话失败'
    syncSessionQuery(null)
  } finally {
    openingId.value = null
  }
}

async function removeSession(id: number) {
  if (!auth.token || deletingId.value) return
  if (!window.confirm('确定删除这场面试记录？删除后不可恢复。')) return
  deletingId.value = id
  error.value = ''
  try {
    await http.delete(`/interviews/${id}`)
    history.value = history.value.filter((h) => h.sessionId !== id)
    if (session.value?.sessionId === id) backToSetup()
  } catch (e: any) {
    error.value = e?.message || '删除失败'
  } finally {
    deletingId.value = null
  }
}

function backToSetup() {
  closeSse()
  interviewTts.stop()
  stopServerAudio()
  void interviewRtc.stop()
  cleanupMic()
  session.value = null
  answer.value = ''
  liveQuestion.value = ''
  streamHint.value = ''
  rtcModeHint.value = ''
  reportPreview.value = ''
  exportHint.value = ''
  error.value = ''
  syncSessionQuery(null)
  void loadHistory()
}

function parseJsonList(raw: unknown): string[] {
  if (Array.isArray(raw)) {
    return raw.map((x) => String(x)).filter(Boolean)
  }
  if (typeof raw !== 'string' || !raw.trim()) return []
  try {
    const v = JSON.parse(raw)
    if (Array.isArray(v)) return v.map((x) => (typeof x === 'string' ? x : JSON.stringify(x))).filter(Boolean)
  } catch { /* ignore */ }
  return []
}

const evidenceItems = computed(() => parseJsonList(session.value?.report?.evidenceJson))
const suggestionItems = computed(() => parseJsonList(session.value?.report?.suggestionsJson))
const streamHint = ref('')
const liveQuestion = ref('')
const voiceHint = ref('')
const voiceBusy = ref(false)
const recording = ref(false)
const liveMode = ref(false)
/** 面试 RTC：livekit | signaling-only | 未知 */
const rtcModeHint = ref('')
const liveInterim = ref('')
const liveLevel = ref(0)
const pendingAudioUri = ref<string | null>(null)
const chartEl = ref<HTMLElement | null>(null)
let chart: ECharts | null = null
let es: EventSource | null = null
let mediaRecorder: MediaRecorder | null = null
let mediaStream: MediaStream | null = null
let audioChunks: BlobPart[] = []
const liveVoice = createLiveVoice({
  onFinalText: (text) => {
    const t = text.trim()
    if (!t) return
    answer.value = answer.value ? `${answer.value.trim()} ${t}` : t
  },
  onInterim: (t) => { liveInterim.value = t },
  onLevel: (lv) => { liveLevel.value = lv },
  onHint: (h) => { voiceHint.value = h },
})
const interviewRtc = createInterviewRtc({
  sessionId: () => session.value?.sessionId ?? null,
  onHint: (h) => { voiceHint.value = h },
  onRemoteTts: (info) => {
    if (!ttsOn.value) return
    if (interviewRtc.isLocalTtsEcho(info.textHash)) return
    void playTtsFromPath(info.path, false)
  },
})
const interviewTts = createInterviewTts()
const ttsOn = ref(true)
interviewTts.warmUp()
let serverAudio: HTMLAudioElement | null = null
let serverAudioUrl: string | null = null

function stopServerAudio() {
  if (serverAudio) {
    try { serverAudio.pause() } catch { /* ignore */ }
    serverAudio = null
  }
  if (serverAudioUrl) {
    try { URL.revokeObjectURL(serverAudioUrl) } catch { /* ignore */ }
    serverAudioUrl = null
  }
}

function toggleTts(ev: Event) {
  const on = (ev.target as HTMLInputElement).checked
  ttsOn.value = on
  interviewTts.setEnabled(on)
  if (!on) {
    interviewTts.stop()
    stopServerAudio()
  }
}

/** @param publish 本端主动播报时再推 LiveKit 音轨；远端 Data/SSE 只本地播 */
async function playTtsFromPath(path: string, publish: boolean): Promise<boolean> {
  if (!auth.token) return false
  try {
    const res = await fetch(path.startsWith('/') ? path : `/${path}`, {
      headers: { Authorization: `Bearer ${auth.token}` },
    })
    if (res.status === 204 || !res.ok) return false
    const ct = res.headers.get('content-type') || ''
    if (!ct.includes('audio')) return false
    const blob = await res.blob()
    if (!blob.size) return false
    stopServerAudio()
    interviewTts.stop()
    serverAudioUrl = URL.createObjectURL(blob)
    serverAudio = new Audio(serverAudioUrl)
    await serverAudio.play()
    if (publish) {
      void interviewRtc.publishInterviewerTts(blob).then((ok) => {
        if (ok) voiceHint.value = '面试官语音（云端 TTS · 已推 LiveKit）'
      })
    } else {
      voiceHint.value = '面试官语音（服务端通知）'
    }
    return true
  } catch {
    return false
  }
}

async function playServerQuestionAudio(text: string): Promise<boolean> {
  const id = session.value?.sessionId
  if (!id || !auth.token) return false
  interviewRtc.noteLocalTts(text.slice(0, 500))
  const q = new URLSearchParams({ text: text.slice(0, 500) })
  const ok = await playTtsFromPath(`/api/v1/interviews/${id}/question-audio?${q}`, true)
  if (ok) voiceHint.value = voiceHint.value || '面试官语音（云端 TTS）'
  return ok
}

async function speakNow() {
  const q = (liveQuestion.value || session.value?.currentQuestion || '').trim()
  if (!q || !ttsOn.value) return
  if (await playServerQuestionAudio(q)) return
  interviewTts.speak(q, { force: true })
}

async function speakQuestion(text?: string) {
  const q = (text || liveQuestion.value || session.value?.currentQuestion || '').trim()
  if (!q || !ttsOn.value) return
  if (await playServerQuestionAudio(q)) return
  interviewTts.speak(q)
}

function closeSse() {
  if (es) {
    es.close()
    es = null
  }
}

function openSse(sessionId: number) {
  closeSse()
  if (!auth.token || typeof EventSource === 'undefined') return
  es = new EventSource(`/api/v1/interviews/${sessionId}/events?access_token=${encodeURIComponent(auth.token)}`)
  es.addEventListener('progress', (ev) => {
    try {
      const data = JSON.parse((ev as MessageEvent).data)
      if (data.stage === 'model_stream') {
        streamHint.value = data.message || `报告生成中… ${data.chars || ''} 字符`
        if (typeof data.preview === 'string' && data.preview) {
          reportPreview.value = data.preview
        }
      } else {
        streamHint.value = data.message || '处理中…'
      }
    } catch { /* ignore */ }
  })
  es.addEventListener('delta', (ev) => {
    try {
      const data = JSON.parse((ev as MessageEvent).data)
      liveQuestion.value = data.text || ''
      streamHint.value = '面试官追问生成中…'
    } catch { /* ignore */ }
  })
  es.addEventListener('question', (ev) => {
    try {
      const data = JSON.parse((ev as MessageEvent).data)
      session.value = { ...session.value, ...data }
      liveQuestion.value = data.currentQuestion || liveQuestion.value
      streamHint.value = ''
      if (data.currentQuestion) speakQuestion(data.currentQuestion)
    } catch { /* ignore */ }
  })
  es.addEventListener('rtc', (ev) => {
    try {
      const data = JSON.parse((ev as MessageEvent).data)
      void interviewRtc.handleSignal(data)
    } catch { /* ignore */ }
  })
  es.addEventListener('tts', (ev) => {
    try {
      const data = JSON.parse((ev as MessageEvent).data)
      if (!ttsOn.value || !data?.path) return
      if (interviewRtc.isLocalTtsEcho(data.textHash)) return
      void playTtsFromPath(data.path, false)
    } catch { /* ignore */ }
  })
  es.addEventListener('completed', (ev) => {
    try {
      const data = JSON.parse((ev as MessageEvent).data)
      session.value = data
      liveQuestion.value = ''
      streamHint.value = ''
      reportPreview.value = ''
      finishing.value = false
    } catch { /* ignore */ }
  })
  es.addEventListener('error', (ev) => {
    try {
      const data = JSON.parse((ev as MessageEvent).data)
      error.value = data.message || 'AI 流式失败'
    } catch {
      // EventSource 网络错误时也会触发；保留同步接口结果
    }
    finishing.value = false
  })
}

async function renderChart() {
  await nextTick()
  if (!chartEl.value || !session.value?.report) return
  const echarts = await import('echarts')
  if (!chart) chart = echarts.init(chartEl.value)
  const r = session.value.report
  chart.setOption({
    color: ['#39404e'],
    grid: { left: 96, right: 28, top: 8, bottom: 24 },
    xAxis: {
      type: 'value',
      max: 100,
      axisLine: { show: false },
      axisTick: { show: false },
      axisLabel: { color: '#8d94a3', fontSize: 10, fontFamily: 'JetBrains Mono, monospace' },
      splitLine: { lineStyle: { color: '#f1f3f7' } },
    },
    yAxis: {
      type: 'category',
      data: ['表达结构(20%)', '追问应对(20%)', '分析深度(30%)', '技术正确性(30%)'],
      axisLine: { show: false },
      axisTick: { show: false },
      axisLabel: { color: '#6a7180', fontSize: 11 },
    },
    series: [{
      type: 'bar',
      data: [Number(r.structureScore), Number(r.followupScore), Number(r.depthScore), Number(r.techScore)],
      barWidth: 14,
      itemStyle: { borderRadius: [0, 3, 3, 0] },
      label: {
        show: true,
        position: 'right',
        color: '#39404e',
        fontSize: 11,
        fontFamily: 'JetBrains Mono, monospace',
      },
    }],
  })
}

async function start() {
  starting.value = true
  error.value = ''
  persistForm()
  try {
    const { data } = await http.post('/interviews', form)
    session.value = data
    liveQuestion.value = data.currentQuestion || ''
    syncSessionQuery(data.sessionId)
    openSse(data.sessionId)
    if (data.currentQuestion) speakQuestion(data.currentQuestion)
    void refreshRtcStatus(data.sessionId)
    void loadHistory()
  } catch (e: any) {
    error.value = e?.message || '无法开始面试，请稍后重试'
  } finally {
    starting.value = false
  }
}

async function send() {
  sending.value = true
  error.value = ''
  streamHint.value = '已提交，等待面试官…'
  try {
    const payload: Record<string, string> = { answer: answer.value }
    if (pendingAudioUri.value) payload.audioUri = pendingAudioUri.value
    const { data } = await http.post(`/interviews/${session.value.sessionId}/answer`, payload)
    session.value = data
    if (data.currentQuestion) {
      liveQuestion.value = data.currentQuestion
      speakQuestion(data.currentQuestion)
    }
    answer.value = ''
    pendingAudioUri.value = null
    voiceHint.value = ''
    streamHint.value = ''
  } catch (e: any) {
    error.value = e?.message || '提交失败，已保留输入，请重试'
  } finally {
    sending.value = false
  }
}

async function startVoice() {
  error.value = ''
  voiceHint.value = ''
  if (!navigator.mediaDevices?.getUserMedia) {
    error.value = '当前浏览器不支持录音'
    return
  }
  try {
    mediaStream = await navigator.mediaDevices.getUserMedia({ audio: true })
    audioChunks = []
    const mime = MediaRecorder.isTypeSupported('audio/webm') ? 'audio/webm' : undefined
    mediaRecorder = mime ? new MediaRecorder(mediaStream, { mimeType: mime }) : new MediaRecorder(mediaStream)
    mediaRecorder.ondataavailable = (ev) => {
      if (ev.data.size > 0) audioChunks.push(ev.data)
    }
    mediaRecorder.onstop = () => { void uploadVoice() }
    mediaRecorder.start()
    recording.value = true
    voiceHint.value = '录音中…再次点击停止'
  } catch (e: any) {
    error.value = e?.message || '无法打开麦克风'
    cleanupMic()
  }
}

function stopVoice() {
  if (!mediaRecorder || mediaRecorder.state === 'inactive') {
    recording.value = false
    cleanupMic()
    return
  }
  recording.value = false
  voiceBusy.value = true
  voiceHint.value = '正在上传录音…'
  mediaRecorder.stop()
}

async function uploadVoice() {
  try {
    const blob = new Blob(audioChunks, { type: mediaRecorder?.mimeType || 'audio/webm' })
    cleanupMic()
    if (!blob.size) {
      voiceHint.value = '未采集到有效音频'
      return
    }
    const form = new FormData()
    form.append('file', blob, 'answer.webm')
    const { data } = await http.post(`/interviews/${session.value.sessionId}/voice`, form, {
      timeout: 60000,
    })
    pendingAudioUri.value = data.audioUri || null
    if (data.transcript) {
      answer.value = answer.value ? `${answer.value.trim()}\n${data.transcript}` : data.transcript
    }
    voiceHint.value = data.note || (data.transcribed ? '已转写' : '录音已上传')
  } catch (e: any) {
    error.value = e?.message || '语音上传失败'
    voiceHint.value = ''
  } finally {
    voiceBusy.value = false
  }
}

function cleanupMic() {
  try { mediaRecorder?.stop() } catch { /* ignore */ }
  mediaRecorder = null
  mediaStream?.getTracks().forEach((t) => t.stop())
  mediaStream = null
  audioChunks = []
  recording.value = false
}

async function startLiveVoice() {
  error.value = ''
  voiceHint.value = ''
  liveInterim.value = ''
  try {
    await liveVoice.start()
    liveMode.value = true
    const stream = liveVoice.getStream()
    if (stream && interviewRtc.rtcSupported) {
      void interviewRtc.start(stream).catch(() => {
        /* 信令失败不影响录音/转写 */
      })
    }
  } catch (e: any) {
    error.value = e?.message || '无法开启实时语音'
    liveMode.value = false
  }
}

async function stopLiveVoice() {
  voiceBusy.value = true
  voiceHint.value = '正在整理实时录音…'
  liveMode.value = false
  liveInterim.value = ''
  liveLevel.value = 0
  try {
    await interviewRtc.stop()
  } catch { /* ignore */ }
  try {
    const blob = await liveVoice.stop()
    if (!blob || !session.value?.sessionId) {
      voiceHint.value = '实时语音已结束'
      return
    }
    const form = new FormData()
    form.append('file', blob, 'live-answer.webm')
    const { data } = await http.post(`/interviews/${session.value.sessionId}/voice`, form, {
      timeout: 60000,
    })
    pendingAudioUri.value = data.audioUri || null
    if (data.transcript && !answer.value.trim()) {
      answer.value = data.transcript
    } else if (data.transcript && answer.value && !answer.value.includes(data.transcript)) {
      // 浏览器已出字时保留人工/识别稿，仅补充服务端转写差异提示
      voiceHint.value = (data.note || '录音已保存') + ' · 可核对后提交'
      return
    }
    voiceHint.value = data.note || '实时语音已保存，可提交回答'
  } catch (e: any) {
    error.value = e?.message || '实时语音收尾失败'
  } finally {
    voiceBusy.value = false
  }
}

async function exportReport() {
  if (!session.value?.sessionId || !session.value?.report) return
  exporting.value = true
  exportHint.value = ''
  error.value = ''
  try {
    const { data } = await http.post(`/interviews/${session.value.sessionId}/export`)
    const json = data?.json || JSON.stringify(data, null, 2)
    const blob = new Blob([json], { type: 'application/json;charset=utf-8' })
    const url = URL.createObjectURL(blob)
    const a = document.createElement('a')
    a.href = url
    a.download = `interview-report-${session.value.sessionId}.json`
    a.click()
    URL.revokeObjectURL(url)
    exportHint.value = data?.storageEnabled && data?.objectKey
      ? `已下载；对象存储：${data.objectKey}`
      : '已下载到本地（对象存储未启用）'
  } catch (e: any) {
    error.value = e?.message || '导出失败'
  } finally {
    exporting.value = false
  }
}

async function finish() {
  finishing.value = true
  error.value = ''
  streamHint.value = '正在生成报告…'
  reportPreview.value = ''
  try {
    const { data } = await http.post(`/interviews/${session.value.sessionId}/finish`)
    session.value = data
    streamHint.value = ''
    reportPreview.value = ''
    void loadHistory()
  } catch (e: any) {
    error.value = e?.message || '报告生成失败，请稍后重试'
  } finally {
    finishing.value = false
  }
}

watch(() => session.value?.report, () => { void renderChart() })
onMounted(async () => {
  await prefillFromProfile()
  await loadHistory()
  const raw = route.query.session
  const sid = typeof raw === 'string' ? Number(raw) : NaN
  if (auth.token && Number.isFinite(sid) && sid > 0) {
    await openSession(sid)
  } else {
    await nextTick()
    roleInput.value?.focus()
  }
})
onUnmounted(() => {
  closeSse()
  interviewTts.stop()
  stopServerAudio()
  void interviewRtc.stop()
  cleanupMic()
  liveVoice.dispose()
})
</script>

<style scoped>
.live-meter {
  display: grid;
  gap: 6px;
  margin: 8px 0 0;
}
.live-meter .bar {
  height: 6px;
  border-radius: 99px;
  background: var(--line, #e8eaef);
  overflow: hidden;
}
.live-meter .bar i {
  display: block;
  height: 100%;
  background: var(--brand, #0f6a6a);
  transition: width 80ms linear;
}
.live-meter .interim {
  font-size: 12.5px;
  color: var(--muted);
  font-style: italic;
}
.setup { padding: 18px 20px 20px; }
.setup-loading { margin: 0 0 12px; }
.err-row {
  display: flex;
  align-items: center;
  justify-content: space-between;
  gap: 12px;
  flex-wrap: wrap;
}
.history { margin-top: 14px; padding: 18px 20px 20px; }
.hist-list { display: grid; gap: 8px; }
.hist-item {
  display: flex;
  align-items: stretch;
  gap: 8px;
  border: 1px solid var(--line);
  border-radius: var(--radius-sm);
  background: var(--surface-muted, var(--panel));
  padding: 8px 10px 8px 4px;
  transition: border-color 160ms var(--ease), background 160ms var(--ease);
}
.hist-item:hover { border-color: var(--link-hover-border, var(--line)); background: var(--ghost-hover, var(--line-soft)); }
.hist-main {
  appearance: none;
  flex: 1;
  min-width: 0;
  text-align: left;
  border: 0;
  background: transparent;
  padding: 6px 10px;
  cursor: pointer;
  color: inherit;
}
.hist-main:disabled { opacity: 0.6; cursor: wait; }
.hist-del { flex-shrink: 0; align-self: center; }
.hist-top {
  display: flex;
  align-items: center;
  justify-content: space-between;
  gap: 10px;
  flex-wrap: wrap;
}
.hist-top b { font-size: 13.5px; font-weight: 600; color: var(--ink); }
.hist-meta { margin: 4px 0 0; font-size: 12px; color: var(--muted); }
.fields { display: grid; grid-template-columns: repeat(2, minmax(0, 1fr)); gap: 14px; }
.field > span { font-size: 12.5px; font-weight: 600; color: var(--ink2); }
.field.wide { grid-column: 1 / -1; }
.setup-foot { display: flex; align-items: center; gap: 14px; flex-wrap: wrap; margin-top: 18px; }
.login-hint { flex: 1; min-width: 260px; }

.stack { display: grid; gap: 14px; }
.session { padding: 12px 16px; }
.session-row { display: flex; align-items: center; gap: 10px; flex-wrap: wrap; font-size: 12.5px; color: var(--muted); }
.session-row .key { color: var(--ink); font-weight: 500; }
.session-row .meta { color: var(--muted); }

.qa { padding: 18px 20px 20px; display: grid; gap: 14px; }
.stream {
  display: inline-flex;
  align-items: center;
  gap: 7px;
  align-self: start;
  height: 24px;
  padding: 0 10px;
  border: 1px solid var(--line);
  border-radius: 999px;
  background: var(--surface-muted);
  font-size: 11.5px;
  color: var(--muted);
}
.stream::before {
  content: "";
  width: 6px;
  height: 6px;
  border-radius: 50%;
  background: linear-gradient(135deg, var(--violet), var(--cyan));
}
.report-preview {
  border: 1px solid var(--line);
  border-radius: var(--radius-sm, 8px);
  padding: 8px 10px;
  background: var(--surface-muted);
}
.report-preview summary { cursor: pointer; font-size: 12.5px; margin-bottom: 6px; }
.report-preview pre {
  margin: 0;
  max-height: 220px;
  overflow: auto;
  font-size: 11.5px;
  line-height: 1.55;
  white-space: pre-wrap;
  word-break: break-word;
}
.rep-list { margin: 0; padding-left: 1.1rem; font-size: 13px; line-height: 1.65; color: var(--ink2); }
.rep-list li { margin: 4px 0; }
.q { display: grid; gap: 6px; }
.q-head { display: flex; align-items: center; gap: 10px; flex-wrap: wrap; }
.q .who { font-size: 11px; letter-spacing: 0.05em; color: var(--faint); }
.tts-toggle {
  display: inline-flex;
  align-items: center;
  gap: 4px;
  font-size: 12px;
  color: var(--muted);
  cursor: pointer;
}
.btn.mini { height: 26px; padding: 0 10px; font-size: 12px; }
.q p {
  margin: 0;
  font-size: 16px;
  line-height: 1.7;
  letter-spacing: -0.2px;
  color: var(--ink);
}
.qa .toolbar { margin: 0; }
.hint { margin: 0; font-size: 12px; color: var(--muted); }
.hint.muted { opacity: 0.85; }

.report { padding: 18px 20px 22px; }
.report .section-head { margin-bottom: 14px; }
.score {
  font-size: 22px;
  font-weight: 700;
  letter-spacing: -0.8px;
  color: var(--ink);
}
.score i { font-style: normal; margin-left: 6px; font-size: 11px; font-weight: 500; color: var(--faint); letter-spacing: 0; }
.score-chart { height: 210px; margin: 12px 0 18px; }

.report-grid { display: grid; grid-template-columns: repeat(2, minmax(0, 1fr)); gap: 12px; }
.rep-block { border: 1px solid var(--line); border-radius: var(--radius-sm); padding: 12px 14px; background: var(--surface-muted); }
.rep-block h3 { margin: 0 0 6px; font-size: 11px; letter-spacing: 0.05em; text-transform: uppercase; color: var(--faint); font-weight: 600; }
.rep-block .pre {
  margin: 0;
  font-size: 11.5px;
  line-height: 1.65;
  color: var(--ink2);
  white-space: pre-wrap;
  word-break: break-word;
  max-height: 132px;
  overflow: auto;
}

.weak { margin-top: 20px; }
.weak h3 { margin: 0 0 10px; font-size: 13px; font-weight: 650; letter-spacing: -0.1px; }
.weak ul { list-style: none; margin: 0; padding: 0; display: grid; gap: 10px; }
.weak li {
  padding: 12px 14px;
  border: 1px solid var(--line);
  border-radius: var(--radius-sm);
  background: var(--panel);
}
.w-head { display: flex; align-items: baseline; gap: 8px; }
.w-head b { font-size: 13.5px; font-weight: 600; color: var(--ink); }
.w-head .w-name { text-decoration: none; }
.w-head .w-name:hover b { color: var(--brand-ink); }
.w-head span { font-size: 11px; color: var(--faint); }
.w-tip { margin: 4px 0 8px; font-size: 12.8px; line-height: 1.7; color: var(--muted); }
.w-links { display: flex; flex-wrap: wrap; gap: 6px; }
.w-links .link { transition: border-color 160ms var(--ease), color 160ms var(--ease), background 160ms var(--ease); }
.w-links .link:hover { border-color: var(--link-hover-border); background: var(--ghost-hover); color: var(--ink); }

@media (max-width: 900px) {
  .fields { grid-template-columns: minmax(0, 1fr); }
  .report-grid { grid-template-columns: minmax(0, 1fr); }
}
@media (max-width: 680px) {
  .setup, .qa, .report { padding: 16px; }
  .q p { font-size: 15px; }
  .qa .toolbar .btn { flex: 1; }
  .score-chart { height: 190px; }
}
</style>
