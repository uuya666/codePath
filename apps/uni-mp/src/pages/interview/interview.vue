<template>
  <view class="page-pad">
    <view class="title">AI 面试</view>
    <view class="muted" style="margin:0 24rpx 16rpx">精简流程；完整 SSE / LiveKit 请用桌面站</view>

    <view v-if="!auth.token" class="card">
      <view class="err">请先登录</view>
      <navigator url="/pages/login/login" class="btn" style="margin-top:16rpx">去登录</navigator>
    </view>

    <template v-else>
      <view v-if="!session" class="card">
        <view class="lab">岗位</view>
        <input class="input" v-model="form.targetRole" />
        <view class="lab">难度</view>
        <picker :range="difficulties" @change="onDiff">
          <view class="input">{{ form.difficulty }}</view>
        </picker>
        <view class="lab">主题</view>
        <input class="input" v-model="form.topic" />
        <view class="lab">角色</view>
        <picker :range="personaLabels" @change="onPersona">
          <view class="input">{{ personaLabels[personaIndex] }}</view>
        </picker>
        <button class="btn" :disabled="busy" @click="start">开始面试</button>
      </view>

      <view v-else class="card">
        <view class="muted">#{{ session.sessionId }} · {{ session.status }} · 剩余 {{ session.remainingQuestions ?? 0 }}</view>
        <view style="margin-top:12rpx"><text style="font-weight:600">面试官：</text>{{ session.currentQuestion }}</view>
        <button
          v-if="session.currentQuestion"
          class="btn ghost"
          style="margin:16rpx 0"
          @click="speakQuestion"
        >朗读问题</button>
        <textarea
          v-if="session.status === 'ACTIVE'"
          class="input"
          style="min-height:160rpx"
          v-model="answer"
          placeholder="输入回答"
        />
        <view v-if="session.status === 'ACTIVE'" class="row">
          <button class="btn" :disabled="busy" @click="send">提交</button>
          <button class="btn ghost" :disabled="busy" @click="finish">结束出报告</button>
        </view>
        <view v-if="session.report" style="margin-top:20rpx;padding-top:16rpx;border-top:1px solid #e5ebe8">
          <view style="font-weight:700">报告 · 总分 {{ session.report.totalScore }}</view>
          <view v-if="session.report.templateResult" class="muted">模板降级结果</view>
          <view>{{ session.report.suggestionsJson }}</view>
        </view>
      </view>
      <view v-if="error" class="err" style="margin:16rpx 24rpx">{{ error }}</view>
    </template>
  </view>
</template>

<script setup lang="ts">
import { reactive, ref } from 'vue'
import { http } from '../../utils/http'
import { useAuthStore } from '../../stores/auth'
import { speakText } from '../../utils/speak'

const auth = useAuthStore()
const difficulties = ['EASY', 'MEDIUM', 'HARD']
const personaValues = ['tech', 'hr', 'manager']
const personaLabels = ['技术', 'HR', '负责人']
const personaIndex = ref(0)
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

function onDiff(e: any) {
  form.difficulty = difficulties[Number(e.detail.value)] || 'MEDIUM'
}
function onPersona(e: any) {
  personaIndex.value = Number(e.detail.value) || 0
  form.persona = personaValues[personaIndex.value]
}

async function start() {
  busy.value = true
  error.value = ''
  try {
    const { data } = await http.post('/interviews', form)
    session.value = data
    if ((data as any)?.currentQuestion) speakText((data as any).currentQuestion)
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
    if ((data as any)?.currentQuestion) speakText((data as any).currentQuestion)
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
.lab { font-size: 24rpx; color: #6b7c75; margin-bottom: 8rpx; }
.row { display: flex; gap: 16rpx; margin-top: 16rpx; flex-wrap: wrap; }
</style>
