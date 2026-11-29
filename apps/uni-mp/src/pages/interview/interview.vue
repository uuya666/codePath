<template>
  <view class="page">
    <view class="page-head">
      <view class="page-head__main">
        <view class="page-title">AI 面试</view>
        <view class="page-sub">精简流程；完整 SSE / LiveKit 请用桌面站</view>
      </view>
    </view>

    <view v-if="!auth.token" class="notice notice--warn">
      <text>请先登录后再开始面试。</text>
      <view class="notice__row">
        <navigator url="/pages/login/login" class="btn btn--sm">去登录</navigator>
      </view>
    </view>

    <template v-else>
      <!-- 创建面试 -->
      <view v-if="!session" class="card">
        <view class="field">
          <text class="field__label">岗位</text>
          <view class="input" :class="{ 'input--focus': focusKey === 'role' }">
            <input
              v-model="form.targetRole"
              class="input__control"
              placeholder="如 Java后端"
              placeholder-class="ph"
              @focus="focusKey = 'role'"
              @blur="focusKey = ''"
            />
          </view>
        </view>

        <view class="field-row">
          <view class="field">
            <text class="field__label">难度</text>
            <picker :range="difficulties" @change="onDiff">
              <view class="input input--picker">
                <text class="input__value">{{ form.difficulty }}</text>
                <view class="caret" />
              </view>
            </picker>
          </view>
          <view class="field">
            <text class="field__label">角色</text>
            <picker :range="personaLabels" :value="personaIndex" @change="onPersona">
              <view class="input input--picker">
                <text class="input__value">{{ personaLabels[personaIndex] }}</text>
                <view class="caret" />
              </view>
            </picker>
          </view>
        </view>

        <view class="field">
          <text class="field__label">主题</text>
          <view class="input" :class="{ 'input--focus': focusKey === 'topic' }">
            <input
              v-model="form.topic"
              class="input__control"
              placeholder="如 面向对象与分层"
              placeholder-class="ph"
              @focus="focusKey = 'topic'"
              @blur="focusKey = ''"
            />
          </view>
        </view>

        <button class="btn btn--block" :disabled="busy" hover-class="btn--press" @click="start">
          {{ busy ? '准备中…' : '开始面试' }}
        </button>
      </view>

      <!-- 面试进行中 -->
      <view v-else class="card">
        <view class="sess">
          <text class="tag mono">#{{ session.sessionId }}</text>
          <text class="tag">{{ session.status }}</text>
          <text class="sess__rest mono">剩余 {{ session.remainingQuestions ?? 0 }}</text>
        </view>

        <view v-if="session.currentQuestion" class="question">
          <text class="question__label">面试官</text>
          <view class="question__text">{{ session.currentQuestion }}</view>
        </view>

        <button
          v-if="session.currentQuestion"
          class="btn btn--ghost btn--sm btn--inline speak"
          hover-class="btn--ghost-hover"
          @click="speakQuestion"
        >朗读问题</button>

        <template v-if="session.status === 'ACTIVE'">
          <view class="field answer">
            <text class="field__label">你的回答</text>
            <textarea
              v-model="answer"
              class="textarea"
              placeholder="用 STAR 结构描述：情境 / 任务 / 行动 / 结果"
              placeholder-class="ph"
              :maxlength="-1"
            />
          </view>
          <view class="btn-row">
            <button class="btn" :disabled="busy" hover-class="btn--press" @click="send">
              {{ busy ? '提交中…' : '提交' }}
            </button>
            <button class="btn btn--ghost" :disabled="busy" hover-class="btn--ghost-hover" @click="finish">
              结束出报告
            </button>
          </view>
        </template>

        <template v-if="session.report">
          <view class="divider" />
          <view class="report">
            <view class="report__head">
              <view class="kpi__num">{{ session.report.totalScore }}</view>
              <view class="kpi__label">报告总分</view>
              <text v-if="session.report.templateResult" class="tag report__flag">模板降级结果</text>
            </view>
            <view class="report__body">{{ session.report.suggestionsJson }}</view>
          </view>
        </template>
      </view>

      <view v-if="error" class="notice notice--err interview__err">{{ error }}</view>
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
const focusKey = ref('')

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
.field-row {
  display: flex;
  gap: 10px;
}
.field-row .field { flex: 1; min-width: 0; }

.sess {
  display: flex;
  align-items: center;
  gap: 8px;
  padding-bottom: 12px;
  border-bottom: 1px solid var(--line-soft);
}
.sess__rest {
  margin-left: auto;
  font-size: 11.5px;
  color: var(--muted);
}

.question {
  margin-top: 14px;
  padding: 13px 14px;
  border: 1px solid var(--line);
  border-left: 2px solid var(--brand);
  border-radius: 0 10px 10px 0;
  background: #f8faff;
}
.question__label {
  font-size: 11px;
  font-weight: 600;
  letter-spacing: 0.05em;
  text-transform: uppercase;
  color: var(--faint);
}
.question__text {
  margin-top: 4px;
  font-size: 14.5px;
  line-height: 1.75;
  color: var(--ink);
}
.speak { margin-top: 12px; }

.answer { margin-top: 16px; }

.report__head {
  display: flex;
  align-items: baseline;
  gap: 8px;
  flex-wrap: wrap;
}
.report__flag { margin-left: auto; }
.report__body {
  margin-top: 10px;
  font-size: 13px;
  line-height: 1.75;
  color: var(--ink2);
  word-break: break-word;
}
.interview__err { margin-top: 14px; }
</style>
