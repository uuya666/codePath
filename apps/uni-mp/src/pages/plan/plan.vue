<template>
  <view class="page">
    <view class="page-head">
      <view class="page-head__main">
        <view class="page-title">学习计划</view>
        <view class="page-sub">按路线 / 错题 / 薄弱点生成下一步</view>
      </view>
    </view>

    <view v-if="!auth.token" class="notice notice--warn">
      <text>请先登录，登录后可生成个性化计划。</text>
      <view class="notice__row">
        <navigator url="/pages/login/login" class="btn btn--sm">去登录</navigator>
      </view>
    </view>

    <view v-if="error" class="notice notice--err">{{ error }}</view>

    <template v-if="auth.token">
      <view v-if="plan" class="card plan">
        <view class="plan__name">{{ plan.pathName }}</view>
        <view class="plan__kpis kpis">
          <view class="kpi">
            <view class="kpi__num">{{ plan.progressPercent ?? 0 }}<text class="plan__unit">%</text></view>
            <view class="kpi__label">完成进度</view>
          </view>
          <view class="kpi">
            <view class="kpi__num">{{ (plan.steps || []).length }}</view>
            <view class="kpi__label">待办步骤</view>
          </view>
        </view>
        <view v-if="plan.targetRole" class="plan__target">
          <text class="tag">目标 {{ plan.targetRole }}</text>
        </view>
        <view v-if="plan.summary" class="plan__summary">{{ plan.summary }}</view>
      </view>

      <view v-else class="empty">还没有计划，点下方按钮生成。</view>

      <template v-if="plan && (plan.steps || []).length">
        <view class="section-head">
          <view class="section-title">下一步</view>
          <text class="section-note mono">{{ plan.steps.length }} 步</text>
        </view>
        <view class="rows">
          <view v-for="s in plan.steps || []" :key="s.order" class="step">
            <view class="step__idx mono">{{ s.order }}</view>
            <view class="row__main">
              <view class="row__title">{{ s.title }}</view>
              <view v-if="s.reason" class="row__meta">{{ s.reason }}</view>
            </view>
          </view>
        </view>
      </template>

      <view class="plan__action">
        <button class="btn btn--block" :disabled="busy" hover-class="btn--press" @click="refresh">
          {{ busy ? '生成中…' : '重新生成计划' }}
        </button>
      </view>
    </template>
  </view>
</template>

<script setup lang="ts">
import { onMounted, ref } from 'vue'
import { http } from '../../utils/http'
import { useAuthStore } from '../../stores/auth'

const auth = useAuthStore()
const plan = ref<any>(null)
const error = ref('')
const busy = ref(false)

async function load() {
  if (!auth.token) return
  try {
    const { data } = await http.get('/learning-plan/me')
    plan.value = data
  } catch (e: any) {
    error.value = e?.message || '加载失败'
  }
}

async function refresh() {
  busy.value = true
  error.value = ''
  try {
    const { data } = await http.post('/learning-plan/refresh')
    plan.value = data
  } catch (e: any) {
    error.value = e?.message || '生成失败'
  } finally {
    busy.value = false
  }
}

onMounted(load)
</script>

<style scoped>
.plan { padding-bottom: 14px; }
.plan__name {
  font-size: 17px;
  font-weight: 700;
  letter-spacing: -0.4px;
  line-height: 1.35;
  color: var(--ink);
}
.plan__kpis { margin-top: 12px; }
.plan__unit { font-size: 13px; font-weight: 600; margin-left: 1px; }
.plan__target { margin-top: 12px; }
.plan__summary {
  margin-top: 12px;
  font-size: 13.5px;
  line-height: 1.75;
  color: var(--ink2);
}
.step {
  display: flex;
  align-items: flex-start;
  gap: 10px;
  padding: 13px 14px;
  border: 1px solid var(--line);
  border-radius: var(--radius-sm);
  background: #fff;
}
.step__idx {
  flex: none;
  display: flex;
  align-items: center;
  justify-content: center;
  width: 22px;
  height: 22px;
  border: 1px solid var(--line);
  border-radius: 6px;
  background: #fbfcfe;
  font-size: 11.5px;
  font-weight: 600;
  color: var(--ink2);
}
.plan__action { margin-top: 18px; }
</style>
