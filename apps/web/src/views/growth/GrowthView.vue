<template>
  <div class="page page--narrow">
    <header class="page-head">
      <div>
        <span class="eyebrow"><i class="pip" aria-hidden="true" />成长 · 打卡与榜单</span>
        <h1>成长中心</h1>
        <p class="sub">打卡、成长值、能力维度与排行榜</p>
      </div>
      <div v-if="profile" class="page-actions">
        <button class="btn" :disabled="profile.checkedInToday || busy" @click="checkin">
          {{ profile.checkedInToday ? '今日已打卡' : (busy ? '打卡中…' : '立即打卡') }}
        </button>
      </div>
    </header>

    <div v-if="!auth.token" class="notice notice--warn">
      请先
      <RouterLink :to="{ path: '/login', query: { redirect: '/growth' } }">登录</RouterLink>
      后查看个人成长数据
    </div>
    <div v-if="error" class="notice notice--err">{{ error }}</div>
    <p v-if="loadingProfile && auth.token" class="empty">成长数据加载中…</p>

    <template v-else-if="profile">
      <div class="kpis kpis--3">
        <div class="kpi">
          <b>{{ fmt(profile.totalPoints) }}</b>
          <span>成长值</span>
        </div>
        <div class="kpi">
          <b>{{ profile.checkinStreak }}</b>
          <span>连续打卡 · 天</span>
        </div>
        <div class="kpi">
          <b>{{ profile.abilities?.length || 0 }}</b>
          <span>已点亮能力维度</span>
        </div>
      </div>

      <section class="block">
        <div class="section-head">
          <h2>能力维度</h2>
          <span class="tag plain">满分 100</span>
        </div>
        <p v-if="!profile.abilities?.length" class="empty">完成学习 / 刷题 / 面试后会点亮维度</p>
        <div v-else class="abilities">
          <div v-for="a in profile.abilities || []" :key="a.dimension" class="ability">
            <span class="lb">{{ dimLabel(a.dimension) }}</span>
            <div class="bar"><i :style="{ width: Math.max(0, Math.min(100, a.score)) + '%' }" /></div>
            <b class="mono">{{ a.score }}</b>
          </div>
        </div>
      </section>

      <section class="block">
        <div class="section-head">
          <h2>最近流水</h2>
          <span class="tag plain">{{ profile.recent?.length || 0 }} 条</span>
        </div>
        <div v-if="profile.recent?.length" class="rows">
          <div v-for="(r, idx) in profile.recent || []" :key="idx" class="row-item">
            <span>{{ r.remark || r.actionCode }}</span>
            <span class="mono muted date">{{ r.createdAt }}</span>
            <span class="n">+{{ r.points }}</span>
          </div>
        </div>
        <p v-else class="empty">还没有成长记录</p>
      </section>
    </template>

    <section class="block">
      <div class="section-head">
        <h2>排行榜</h2>
        <div class="seg">
          <button :disabled="loadingBoard" :class="{ on: boardType === 'points' }" @click="setBoard('points')">成长值</button>
          <button :disabled="loadingBoard" :class="{ on: boardType === 'streak' }" @click="setBoard('streak')">连续打卡</button>
        </div>
      </div>
      <div class="panel table-wrap">
        <p v-if="loadingBoard" class="empty board-loading">榜单加载中…</p>
        <table v-else class="table">
          <thead>
            <tr><th>#</th><th>用户</th><th class="right">分数</th></tr>
          </thead>
          <tbody>
            <tr v-for="e in board" :key="e.userId">
              <td class="mono rank">{{ e.rank }}</td>
              <td>{{ e.displayName || e.username }}</td>
              <td class="mono right">{{ fmt(e.score) }}</td>
            </tr>
            <tr v-if="!board.length">
              <td colspan="3" class="empty">暂无榜单数据</td>
            </tr>
          </tbody>
        </table>
      </div>
    </section>
  </div>
</template>

<script setup lang="ts">
import { onMounted, ref, watch } from 'vue'
import { useRoute, useRouter } from 'vue-router'
import { http } from '../../api/http'
import { useAuthStore } from '../../stores/auth'

const auth = useAuthStore()
const route = useRoute()
const router = useRouter()
const profile = ref<any>(null)
const board = ref<any[]>([])
const boardRaw = typeof route.query.board === 'string' ? route.query.board : 'points'
const boardType = ref(boardRaw === 'streak' ? 'streak' : 'points')
const error = ref('')
const busy = ref(false)
const loadingProfile = ref(false)
const loadingBoard = ref(false)

function setBoard(type: string) {
  boardType.value = type
  void router.replace({ query: type === 'points' ? {} : { board: type } })
  void loadBoard(type)
}

function dimLabel(d: string) {
  return ({ knowledge: '知识', coding: '刷题', interview: '面试', community: '社区', consistency: '坚持' } as any)[d] || d
}

/* 数字统一走同一条格式化路径，与首页数据条一致 */
function fmt(v: unknown) {
  return typeof v === 'number' && Number.isFinite(v) ? v.toLocaleString('en-US') : '—'
}

async function loadProfile() {
  if (!auth.token) return
  loadingProfile.value = true
  try {
    const { data } = await http.get('/growth/me')
    profile.value = data
  } finally {
    loadingProfile.value = false
  }
}

async function loadBoard(type = boardType.value) {
  boardType.value = type
  loadingBoard.value = true
  try {
    const { data } = await http.get('/growth/leaderboard', { params: { type, limit: 20 } })
    board.value = data || []
  } finally {
    loadingBoard.value = false
  }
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

watch(
  () => route.query.board,
  (v) => {
    const next = v === 'streak' ? 'streak' : 'points'
    if (next === boardType.value) return
    void loadBoard(next)
  },
)

onMounted(async () => {
  try {
    await Promise.all([loadProfile(), loadBoard(boardType.value)])
  } catch (e: any) {
    error.value = e?.message || '加载失败'
  }
})
</script>

<style scoped>
.block { margin-top: 34px; }
.abilities { display: grid; gap: 12px; }
.ability {
  display: grid;
  grid-template-columns: 4.5rem minmax(0, 1fr) 2.2rem;
  align-items: center;
  gap: 12px;
}
.ability .lb { font-size: 12.8px; color: var(--ink2); }
.ability .bar {
  height: 6px;
  border-radius: 99px;
  background: var(--line-soft);
  overflow: hidden;
}
.ability .bar i {
  display: block;
  height: 100%;
  border-radius: 99px;
  background: #39404e;
  transition: width 400ms var(--ease);
}
.ability b { font-size: 12px; font-weight: 500; color: var(--ink); text-align: right; }

.row-item .date { margin-left: auto; font-size: 11.5px; }
.row-item .n { margin-left: 0; }

.seg {
  display: inline-flex;
  gap: 2px;
  padding: 3px;
  border: 1px solid var(--line);
  border-radius: 9px;
  background: var(--surface-input);
}
.seg button {
  appearance: none;
  border: 0;
  background: transparent;
  height: 26px;
  padding: 0 11px;
  border-radius: 7px;
  font-size: 12.5px;
  color: var(--muted);
  cursor: pointer;
  transition: background 160ms var(--ease), color 160ms var(--ease);
}
.seg button:hover { color: var(--ink); }
.seg button.on { background: var(--select-bg); color: var(--select-ink); box-shadow: inset 0 0 0 1px var(--select-border); }

.board-loading { margin: 0; padding: 22px 16px; text-align: center; }
.table .right { text-align: right; }
.table .rank { color: var(--faint); width: 56px; }
.table td.empty { text-align: center; }
.seg button:disabled { opacity: 0.55; cursor: not-allowed; }

@media (max-width: 680px) {
  .ability { grid-template-columns: 3.6rem minmax(0, 1fr) 2rem; gap: 10px; }
  .table th, .table td { padding: 10px 12px; }
  .page-actions { width: auto; }
}
</style>
