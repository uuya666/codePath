<template>
  <view class="page">
    <view class="page-head">
      <view class="page-head__main">
        <view class="page-title">错题本</view>
        <view class="page-sub">最近做错的题，按更新时间排列</view>
      </view>
      <text v-if="items.length" class="section-note mono">{{ items.length }} 题</text>
    </view>

    <view v-if="!auth.token" class="notice notice--warn">
      <text>登录后可查看错题记录。</text>
      <view class="notice__row">
        <navigator url="/pages/login/login" class="btn btn--sm">去登录</navigator>
      </view>
    </view>

    <view v-if="error" class="notice notice--err">{{ error }}</view>

    <template v-if="auth.token">
      <view v-if="loading" class="empty">加载中…</view>
      <view v-else-if="!items.length" class="empty">暂无错题</view>
      <view v-else class="rows">
        <view v-for="m in items" :key="m.id || m.problemId" class="row">
          <view class="row__main">
            <view class="row__title">{{ m.problemTitle || ('题目 #' + (m.problemId || m.id)) }}</view>
            <view class="row__meta">
              <text class="tag">{{ m.knowledgeNames || '—' }}</text>
              <text v-if="m.updatedAt" class="mistake__time mono">{{ m.updatedAt }}</text>
            </view>
          </view>
        </view>
      </view>
    </template>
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

<style scoped>
.row__meta { display: flex; align-items: center; gap: 8px; flex-wrap: wrap; }
.mistake__time { font-size: 11.5px; color: var(--faint); }
</style>
