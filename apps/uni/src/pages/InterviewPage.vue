<template>
  <div>
    <h1>AI 面试</h1>
    <p class="muted">移动端精简流程；完整 SSE / 实时语音请用桌面站</p>

    <div v-if="!auth.token" class="card">
      <p class="err">请先登录</p>
      <RouterLink class="btn" to="/login">去登录</RouterLink>
    </div>

    <template v-else>
      <div v-if="!session" class="card">
        <label>岗位 <input v-model="form.targetRole" /></label>
        <label>难度
          <select v-model="form.difficulty">
            <option>EASY</option>
            <option>MEDIUM</option>
            <option>HARD</option>
          </select>
        </label>
        <label>主题 <input v-model="form.topic" /></label>
        <label>角色
          <select v-model="form.persona">
            <option value="tech">技术</option>
            <option value="hr">HR</option>
            <option value="manager">负责人</option>
          </select>
        </label>
        <button class="btn" :disabled="busy" @click="start">开始面试</button>
      </div>

      <div v-else class="card">
        <p class="muted">#{{ session.sessionId }} · {{ session.status }} · 剩余 {{ session.remainingQuestions ?? 0 }}</p>
        <p><strong>面试官：</strong>{{ session.currentQuestion }}</p>
        <button
          v-if="session.currentQuestion"
          type="button"
          class="btn ghost"
          style="margin-bottom:8px"
          @click="speakQuestion"
        >朗读问题</button>
        <textarea v-if="session.status === 'ACTIVE'" v-model="answer" rows="5" placeholder="输入回答" />
        <div class="row" v-if="session.status === 'ACTIVE'">
          <button class="btn" :disabled="busy" @click="send">提交</button>
          <button class="btn ghost" :disabled="busy" @click="finish">结束出报告</button>
        </div>
        <div v-if="session.report" class="report">
          <h2>报告 · 总分 {{ session.report.totalScore }}</h2>
          <p v-if="session.report.templateResult" class="muted">模板降级结果</p>
          <p>{{ session.report.suggestionsJson }}</p>
        </div>
      </div>
      <p v-if="error" class="err">{{ error }}</p>
    </template>
  </div>
</template>

<script setup lang="ts">
import { reactive, ref } from 'vue'
import { http } from '../api'
import { useAuthStore } from '../store'
import { speakText } from '../shims/uni'

const auth = useAuthStore()
const form = reactive({
  targetRole: 'Java后端',
  difficulty: 'MEDIUM',
  topic: '面向对象与分层',
  persona: 'tech',
})
const session = ref<any>(null)
const answer = ref('')
const busy = ref(false)
const error = ref('')

async function start() {
  busy.value = true
  error.value = ''
  try {
    const { data } = await http.post('/interviews', form)
    session.value = data
    if (data?.currentQuestion) speakText(data.currentQuestion)
  } catch (e: any) {
    error.value = e?.message || '开始失败'
  } finally {
    busy.value = false
  }
}

function speakQuestion() {
  if (session.value?.currentQuestion) speakText(session.value.currentQuestion)
}

async function send() {
  if (!session.value) return
  busy.value = true
  error.value = ''
  try {
    const { data } = await http.post(`/interviews/${session.value.sessionId}/answer`, {
      answer: answer.value,
    })
    session.value = data
    answer.value = ''
    if (data?.currentQuestion) speakText(data.currentQuestion)
  } catch (e: any) {
    error.value = e?.message || '提交失败'
  } finally {
    busy.value = false
  }
}

async function finish() {
  if (!session.value) return
  busy.value = true
  error.value = ''
  try {
    const { data } = await http.post(`/interviews/${session.value.sessionId}/finish`)
    session.value = data
  } catch (e: any) {
    error.value = e?.message || '报告失败'
  } finally {
    busy.value = false
  }
}
</script>

<style scoped>
label { display: grid; gap: 4px; margin-bottom: 10px; font-size: 13px; }
input, select, textarea {
  width: 100%;
  box-sizing: border-box;
  padding: 8px 10px;
  border: 1px solid #d5ddd9;
  border-radius: 8px;
}
.row { display: flex; gap: 8px; margin-top: 10px; flex-wrap: wrap; }
.report { margin-top: 12px; padding-top: 10px; border-top: 1px solid #e5ebe8; }
</style>
