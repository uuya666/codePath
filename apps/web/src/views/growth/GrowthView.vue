<template>
  <div class="content-area" style="max-width:900px;margin:0 auto">
    <h1 style="font-family:var(--font-serif)">成长中心</h1>
    <p class="muted">打卡、成长值、能力维度与排行榜</p>
    <p v-if="!auth.token" class="err">请先登录</p>
    <p v-if="error" class="err">{{ error }}</p>

    <template v-if="profile">
      <div class="stats">
        <div class="panel stat"><strong>{{ profile.totalPoints }}</strong><span>成长值</span></div>
        <div class="panel stat"><strong>{{ profile.checkinStreak }}</strong><span>连续打卡</span></div>
        <div class="panel stat">
          <button class="btn" :disabled="profile.checkedInToday || busy" @click="checkin">
            {{ profile.checkedInToday ? '今日已打卡' : '立即打卡' }}
          </button>
        </div>
      </div>

      <h2 style="font-family:var(--font-serif);font-size:1.15rem">能力维度</h2>
      <div v-if="!profile.abilities?.length" class="muted">完成学习 / 刷题 / 面试后会点亮维度</div>
      <div v-for="a in profile.abilities || []" :key="a.dimension" class="ability">
        <span>{{ dimLabel(a.dimension) }}</span>
        <div class="bar"><i :style="{ width: a.score + '%' }"></i></div>
        <strong>{{ a.score }}</strong>
      </div>

      <h2 style="font-family:var(--font-serif);font-size:1.15rem">最近流水</h2>
      <ul class="ledger">
        <li v-for="(r, idx) in profile.recent || []" :key="idx">
          <span>{{ r.remark || r.actionCode }}</span>
          <strong>+{{ r.points }}</strong>
          <span class="muted">{{ r.createdAt }}</span>
        </li>
      </ul>
    </template>

    <h2 style="font-family:var(--font-serif);font-size:1.15rem">排行榜</h2>
    <div class="toolbar">
      <button class="btn ghost" :class="{ on: boardType==='points' }" @click="loadBoard('points')">成长值</button>
      <button class="btn ghost" :class="{ on: boardType==='streak' }" @click="loadBoard('streak')">连续打卡</button>
    </div>
    <table class="table">
      <thead><tr><th>#</th><th>用户</th><th>分数</th></tr></thead>
      <tbody>
        <tr v-for="e in board" :key="e.userId">
          <td>{{ e.rank }}</td>
          <td>{{ e.displayName || e.username }}</td>
          <td>{{ e.score }}</td>
        </tr>
      </tbody>
    </table>
  </div>
</template>

<script setup lang="ts">
import { onMounted, ref } from 'vue'
import { http } from '../../api/http'
import { useAuthStore } from '../../stores/auth'

const auth = useAuthStore()
const profile = ref<any>(null)
const board = ref<any[]>([])
const boardType = ref('points')
const error = ref('')
const busy = ref(false)

function dimLabel(d: string) {
  return ({ knowledge: '知识', coding: '刷题', interview: '面试', community: '社区', consistency: '坚持' } as any)[d] || d
}

async function loadProfile() {
  if (!auth.token) return
  const { data } = await http.get('/growth/me')
  profile.value = data
}

async function loadBoard(type = boardType.value) {
  boardType.value = type
  const { data } = await http.get('/growth/leaderboard', { params: { type, limit: 20 } })
  board.value = data || []
}

async function checkin() {
  busy.value = true
  error.value = ''
  try {
    await http.post('/growth/checkin')
    await loadProfile()
    await loadBoard()
  } catch (e: any) {
    error.value = e?.message || '打卡失败'
  } finally {
    busy.value = false
  }
}

onMounted(async () => {
  try {
    await Promise.all([loadProfile(), loadBoard()])
  } catch (e: any) {
    error.value = e?.message || '加载失败'
  }
})
</script>

<style scoped>
.stats { display: grid; grid-template-columns: repeat(3, 1fr); gap: 0.75rem; margin: 1rem 0; }
.stat { text-align: center; padding: 1rem; }
.stat strong { display: block; font-size: 1.6rem; }
.ability { display: grid; grid-template-columns: 4rem 1fr 2.5rem; gap: 0.5rem; align-items: center; margin: 0.4rem 0; }
.bar { height: 8px; background: #e8ecef; border-radius: 99px; overflow: hidden; }
.bar i { display: block; height: 100%; background: #2f6f5e; }
.ledger { list-style: none; padding: 0; }
.ledger li { display: flex; gap: 0.75rem; padding: 0.35rem 0; border-bottom: 1px solid #eee; }
.btn.on { border-color: #2f6f5e; color: #2f6f5e; }
@media (max-width: 700px) { .stats { grid-template-columns: 1fr; } }
</style>
