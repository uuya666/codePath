<template>
  <div>
    <h1>成长</h1>
    <p v-if="!auth.token" class="err">请先到「我的」登录</p>
    <p v-if="error" class="err">{{ error }}</p>
    <div v-if="profile" class="card">
      <p>成长值 <strong>{{ profile.totalPoints }}</strong></p>
      <p>连续打卡 <strong>{{ profile.checkinStreak }}</strong> 天</p>
      <button class="btn" :disabled="profile.checkedInToday || busy" @click="checkin">
        {{ profile.checkedInToday ? '今日已打卡' : '立即打卡' }}
      </button>
    </div>
    <h2>排行榜</h2>
    <div v-for="e in board" :key="e.userId" class="card">
      #{{ e.rank }} {{ e.displayName || e.username }} · {{ e.score }}
    </div>
  </div>
</template>

<script setup lang="ts">
import { onMounted, ref } from 'vue'
import { http } from '../api'
import { useAuthStore } from '../store'

const auth = useAuthStore()
const profile = ref<any>(null)
const board = ref<any[]>([])
const error = ref('')
const busy = ref(false)

async function load() {
  error.value = ''
  try {
    const b = await http.get('/growth/leaderboard', { params: { limit: 10 } })
    board.value = b.data || []
    if (auth.token) {
      const p = await http.get('/growth/me')
      profile.value = p.data
    }
  } catch (e: any) {
    error.value = e?.message || '加载失败'
  }
}

async function checkin() {
  busy.value = true
  try {
    await http.post('/growth/checkin')
    await load()
  } catch (e: any) {
    error.value = e?.message || '打卡失败'
  } finally {
    busy.value = false
  }
}

onMounted(load)
</script>
