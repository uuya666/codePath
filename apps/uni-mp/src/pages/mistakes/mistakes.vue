<template>
  <view class="page-pad">
    <view class="title">错题本</view>
    <view class="muted" style="margin:0 24rpx">最近错题</view>
    <view v-if="!auth.token" class="err" style="margin:16rpx 24rpx">
      请先登录 ·
      <navigator url="/pages/login/login" style="display:inline;color:#2f6f5e">去登录</navigator>
    </view>
    <view v-if="error" class="err" style="margin:16rpx 24rpx">{{ error }}</view>
    <view v-else-if="loading" class="muted" style="margin:16rpx 24rpx">加载中…</view>
    <view v-for="m in items" :key="m.id || m.problemId" class="card">
      <view style="font-weight:600">{{ m.problemTitle || ('题目 #' + (m.problemId || m.id)) }}</view>
      <view class="muted">{{ m.knowledgeNames || '—' }} · {{ m.updatedAt || '' }}</view>
    </view>
    <view v-if="auth.token && !loading && !items.length" class="muted" style="margin:16rpx 24rpx">暂无错题</view>
  </view>
</template>

<script setup lang="ts">
import { onMounted, ref } from 'vue'
import { http } from '../../utils/http'
import { useAuthStore } from '../../stores/auth'

const auth = useAuthStore()
const items = ref<any[]>([])
const loading = ref(false)
const error = ref('')

async function load() {
  if (!auth.token) return
  loading.value = true
  error.value = ''
  try {
    const { data } = await http.get('/mistakes')
    items.value = Array.isArray(data) ? data : ((data as any)?.items || [])
  } catch (e: any) {
    error.value = e?.message || '加载失败'
  } finally {
    loading.value = false
  }
}

onMounted(load)
</script>
