<template>
  <view class="page-pad">
    <view class="title">学习计划</view>
    <view class="muted" style="margin:0 24rpx 16rpx">按路线 / 错题 / 薄弱点生成下一步</view>
    <view v-if="!auth.token" class="err" style="margin:0 24rpx">请先登录</view>
    <view v-if="error" class="err" style="margin:0 24rpx">{{ error }}</view>
    <view v-if="auth.token" style="margin:0 24rpx">
      <button class="btn" :disabled="busy" @click="refresh">重新生成</button>
    </view>
    <view v-if="plan" class="card">
      <view style="font-weight:700;font-size:32rpx">{{ plan.pathName }}</view>
      <view class="muted">进度 {{ plan.progressPercent }}% · {{ plan.targetRole }}</view>
      <view style="margin-top:12rpx">{{ plan.summary }}</view>
      <view v-for="s in plan.steps || []" :key="s.order" style="margin-top:16rpx">
        <view style="font-weight:600">{{ s.order }}. {{ s.title }}</view>
        <view class="muted">{{ s.reason }}</view>
      </view>
    </view>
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
