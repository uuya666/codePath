<template>
  <div class="content-area" style="max-width:860px;margin:0 auto">
    <h1 style="font-family:var(--font-serif)">AI 模拟面试</h1>
    <p class="muted">受控流程：出题 → 追问（SSE）→ 结构化报告（模板降级会明确标注）</p>

    <div v-if="!session" class="panel" style="padding:1rem;display:grid;gap:0.75rem;max-width:480px">
      <input class="input" v-model="form.targetRole" placeholder="岗位方向" />
      <select class="select" v-model="form.difficulty">
        <option>EASY</option>
        <option>MEDIUM</option>
        <option>HARD</option>
      </select>
      <input class="input" v-model="form.topic" placeholder="面试主题" />
      <button class="btn" :disabled="!auth.token || starting" @click="start">开始面试</button>
      <p v-if="!auth.token" class="err">请先登录</p>
    </div>

    <div v-else class="panel" style="padding:1rem">
      <p>
        会话 #{{ session.sessionId }} · {{ session.status }} · 剩余问题约 {{ session.remainingQuestions ?? 0 }}
        <span v-if="session.tokenBudget != null" class="muted">
          · token {{ session.tokenUsed ?? 0 }}/{{ session.tokenBudget }}
        </span>
      </p>
      <p v-if="streamHint" class="muted">{{ streamHint }}</p>
      <p v-if="liveQuestion || session.currentQuestion">
        <strong>面试官：</strong>{{ liveQuestion || session.currentQuestion }}
      </p>
      <textarea v-if="session.status === 'ACTIVE'" class="textarea" v-model="answer" placeholder="输入你的回答，或使用下方语音录入" />
      <div class="toolbar" v-if="session.status === 'ACTIVE'">
        <button class="btn" :disabled="sending" @click="send">提交回答</button>
        <button
          class="btn ghost"
          :disabled="sending || voiceBusy"
          @click="recording ? stopVoice() : startVoice()"
        >{{ recording ? '停止录音' : '语音回答' }}</button>
        <button class="btn ghost" :disabled="finishing" @click="finish">结束并生成报告</button>
      </div>
      <p v-if="voiceHint" class="muted">{{ voiceHint }}</p>
      <p v-if="error" class="err">{{ error }}</p>

      <div v-if="session.report" style="margin-top:1rem">
        <h3>面试报告</h3>
        <div v-if="session.report.templateResult" class="degrade-banner">
          <strong>模板降级结果</strong>
          <p style="margin:0.35rem 0 0">未调用或未成功使用真实模型，以下分数与建议来自本地模板，<em>不是</em>新的 AI 分析。可在运营后台查看 AI 调用日志与 Provider 自检。</p>
        </div>
        <p>总分 {{ session.report.totalScore }}</p>
        <div ref="chartEl" class="score-chart" />
        <p><strong>证据：</strong>{{ session.report.evidenceJson }}</p>
        <p><strong>建议：</strong>{{ session.report.suggestionsJson }}</p>
        <h4>薄弱点回链</h4>
        <ul>
          <li v-for="w in session.report.weaknesses || []" :key="w.weaknessId">
            {{ w.knowledgeName }}（{{ w.knowledgeCode }}）— {{ w.suggestion }}
            <template v-if="w.relatedLessons?.length">
              ·
              <RouterLink
                v-for="l in w.relatedLessons"
                :key="`${l.courseSlug}/${l.lessonSlug}`"
                :to="`/learn/${l.courseSlug}/${l.lessonSlug}`"
              >{{ l.lessonTitle }}</RouterLink>
            </template>
            <template v-if="w.relatedProblems?.length">
              ·
              <RouterLink
                v-for="p in w.relatedProblems"
                :key="p.id"
                :to="`/problems/${p.slug}`"
              >题：{{ p.title }}</RouterLink>
            </template>
            <template v-if="!(w.relatedLessons?.length || w.relatedProblems?.length)">
              · <RouterLink to="/learn">去学习站</RouterLink>
            </template>
            · <RouterLink to="/mistakes">错题本</RouterLink>
          </li>
        </ul>
      </div>
    </div>
  </div>
</template>

<script setup lang="ts">
import { nextTick, onUnmounted, reactive, ref, watch } from 'vue'
import type { ECharts } from 'echarts'
import { http } from '../../api/http'
import { useAuthStore } from '../../stores/auth'

const auth = useAuthStore()
const form = reactive({ targetRole: 'Java后端', difficulty: 'MEDIUM', topic: '面向对象与分层' })
const session = ref<any>(null)
const answer = ref('')
const starting = ref(false)
const sending = ref(false)
const finishing = ref(false)
const error = ref('')
const streamHint = ref('')
const liveQuestion = ref('')
const voiceHint = ref('')
const voiceBusy = ref(false)
const recording = ref(false)
const pendingAudioUri = ref<string | null>(null)
const chartEl = ref<HTMLElement | null>(null)
let chart: ECharts | null = null
let es: EventSource | null = null
let mediaRecorder: MediaRecorder | null = null
let mediaStream: MediaStream | null = null
let audioChunks: BlobPart[] = []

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
      streamHint.value = data.message || '处理中…'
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
    } catch { /* ignore */ }
  })
  es.addEventListener('completed', (ev) => {
    try {
      const data = JSON.parse((ev as MessageEvent).data)
      session.value = data
      liveQuestion.value = ''
      streamHint.value = ''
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
    color: ['#0f6a6a'],
    grid: { left: 80, right: 24, top: 16, bottom: 28 },
    xAxis: { type: 'value', max: 100, splitLine: { lineStyle: { color: '#e5ebe8' } } },
    yAxis: {
      type: 'category',
      data: ['表达结构(20%)', '追问应对(20%)', '分析深度(30%)', '技术正确性(30%)'],
    },
    series: [{
      type: 'bar',
      data: [Number(r.structureScore), Number(r.followupScore), Number(r.depthScore), Number(r.techScore)],
      barWidth: 18,
      label: { show: true, position: 'right' },
    }],
  })
}

async function start() {
  starting.value = true
  error.value = ''
  try {
    const { data } = await http.post('/interviews', form)
    session.value = data
    liveQuestion.value = data.currentQuestion || ''
    openSse(data.sessionId)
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
    if (data.currentQuestion) liveQuestion.value = data.currentQuestion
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

async function finish() {
  finishing.value = true
  error.value = ''
  streamHint.value = '正在生成报告…'
  try {
    const { data } = await http.post(`/interviews/${session.value.sessionId}/finish`)
    session.value = data
    streamHint.value = ''
  } catch (e: any) {
    error.value = e?.message || '报告生成失败，请稍后重试'
  } finally {
    finishing.value = false
  }
}

watch(() => session.value?.report, () => { void renderChart() })
onUnmounted(() => {
  closeSse()
  cleanupMic()
})
</script>

<style scoped>
.score-chart { height: 220px; margin: 0.75rem 0 1rem; }
.degrade-banner {
  margin: 0.5rem 0 1rem;
  padding: 0.85rem 1rem;
  border-radius: 10px;
  border: 1px solid #e0c48a;
  background: #fff8ea;
  color: #5c4518;
}
</style>
