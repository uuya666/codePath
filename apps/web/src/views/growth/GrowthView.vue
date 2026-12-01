<template>
  <div class="page page--narrow">
    <header class="page-head">
      <div>
        <h1>打卡日历</h1>
        <p class="sub">每日打卡累积连续天数与成长值，下方可看近 12 周热力。</p>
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
      后查看打卡与榜单
    </div>
    <div v-if="error" class="notice notice--err">{{ error }}</div>
    <div v-if="okMsg" class="notice notice--ok">{{ okMsg }}</div>
    <p v-if="loadingProfile && auth.token" class="empty">打卡数据加载中…</p>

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
          <h2>近 12 周</h2>
          <span class="tag plain">{{ checkinCount }} 天已打卡</span>
        </div>
        <div class="cal panel" role="img" :aria-label="`近12周打卡热力图，共 ${checkinCount} 天`">
          <div class="cal-months" aria-hidden="true">
            <span
              v-for="m in monthLabels"
              :key="m.key"
              class="cal-month"
              :style="{ gridColumn: `${m.col} / span ${m.span}` }"
            >{{ m.label }}</span>
          </div>
          <div class="cal-body">
            <div class="cal-dows" aria-hidden="true">
              <span>一</span><span>三</span><span>五</span>
            </div>
            <div class="cal-grid">
              <button
                v-for="cell in calendarCells"
                :key="cell.date"
                type="button"
                class="cal-cell"
                :class="{ on: cell.checked, today: cell.isToday, future: cell.future }"
                :title="cell.title"
                :disabled="cell.future"
                :aria-label="cell.title"
                @click="onCellClick(cell)"
              />
            </div>
          </div>
          <div class="cal-legend" aria-hidden="true">
            <span>少</span>
            <i class="cal-cell" /><i class="cal-cell on" />
            <span>多</span>
          </div>
        </div>
      </section>

      <section class="block">
        <div class="section-head">
          <h2>能力维度</h2>
          <span class="tag plain">满分 100</span>
        </div>
        <p v-if="!profile.abilities?.length" class="empty">
          完成
          <RouterLink to="/learn">学习</RouterLink>
          /
          <RouterLink to="/problems">刷题</RouterLink>
          /
          <RouterLink to="/interview">面试</RouterLink>
          后会点亮维度
        </p>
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
        <p v-else class="empty">
          还没有成长记录。先
          <button class="linkish" type="button" :disabled="profile.checkedInToday || busy" @click="checkin">
            {{ profile.checkedInToday ? '今日已打卡' : '打卡' }}
          </button>
          或去
          <RouterLink to="/practice">练习沙箱</RouterLink>
          。
        </p>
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
              <td colspan="3" class="empty">
                暂无榜单数据。去
                <RouterLink to="/practice">练习</RouterLink>
                或
                <RouterLink to="/learn">学习</RouterLink>
                攒分。
              </td>
            </tr>
          </tbody>
        </table>
      </div>
    </section>
  </div>
</template>

<script setup lang="ts">
import { computed, onMounted, ref, watch } from 'vue'
import { useRoute, useRouter } from 'vue-router'
import { http } from '../../api/http'
import { useAuthStore } from '../../stores/auth'

type CalCell = {
  date: string
  checked: boolean
  isToday: boolean
  future: boolean
  title: string
}

const auth = useAuthStore()
const route = useRoute()
const router = useRouter()
const profile = ref<any>(null)
const board = ref<any[]>([])
const boardRaw = typeof route.query.board === 'string' ? route.query.board : 'points'
const boardType = ref(boardRaw === 'streak' ? 'streak' : 'points')
const error = ref('')
const okMsg = ref('')
const busy = ref(false)
const loadingProfile = ref(false)
const loadingBoard = ref(false)
let okTimer: number | undefined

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

function padDate(d: Date) {
  const y = d.getFullYear()
  const m = String(d.getMonth() + 1).padStart(2, '0')
  const day = String(d.getDate()).padStart(2, '0')
  return `${y}-${m}-${day}`
}

function startOfDay(d: Date) {
  return new Date(d.getFullYear(), d.getMonth(), d.getDate())
}

/** 对齐到周一，便于按周列排布 */
function startOfWeekMon(d: Date) {
  const x = startOfDay(d)
  const dow = (x.getDay() + 6) % 7 // Mon=0
  x.setDate(x.getDate() - dow)
  return x
}

const checkinSet = computed(() => new Set<string>(profile.value?.checkinDays || []))
const checkinCount = computed(() => checkinSet.value.size)

const calendarCells = computed<CalCell[]>(() => {
  const today = startOfDay(new Date())
  const thisMon = startOfWeekMon(today)
  const startMon = new Date(thisMon)
  startMon.setDate(startMon.getDate() - 7 * 11) // 共 12 周
  const last = new Date(thisMon)
  last.setDate(last.getDate() + 6)
  const cells: CalCell[] = []
  const cursor = new Date(startMon)
  while (cursor <= last) {
    const iso = padDate(cursor)
    const future = cursor > today
    const checked = checkinSet.value.has(iso)
    const isToday = iso === padDate(today)
    let title = iso
    if (future) title += ' · 未到'
    else if (checked) title += ' · 已打卡'
    else if (isToday) title += ' · 今日未打卡'
    else title += ' · 未打卡'
    cells.push({ date: iso, checked, isToday, future, title })
    cursor.setDate(cursor.getDate() + 1)
  }
  return cells
})

const monthLabels = computed(() => {
  const cells = calendarCells.value
  if (!cells.length) return [] as { key: string; label: string; col: number; span: number }[]
  const labels: { key: string; label: string; col: number; span: number }[] = []
  let week = 0
  for (let i = 0; i < cells.length; i += 7) {
    week += 1
    const d = cells[i].date
    const month = Number(d.slice(5, 7))
    const label = `${month}月`
    const prev = labels[labels.length - 1]
    if (prev && prev.label === label) {
      prev.span += 1
    } else {
      labels.push({ key: `${d}-${week}`, label, col: week, span: 1 })
    }
  }
  return labels
})

function onCellClick(cell: CalCell) {
  if (cell.future || busy.value || !profile.value) return
  if (cell.isToday && !profile.value.checkedInToday) {
    void checkin()
  }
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

function flashOk(msg: string) {
  okMsg.value = msg
  if (okTimer) window.clearTimeout(okTimer)
  okTimer = window.setTimeout(() => {
    okMsg.value = ''
  }, 3200)
}

async function checkin() {
  busy.value = true
  error.value = ''
  try {
    const { data } = await http.post<{ points?: number; streak?: number; checkinDate?: string }>(
      '/growth/checkin',
    )
    await loadProfile()
    await loadBoard()
    const pts = data?.points
    const streak = data?.streak
    flashOk(
      typeof pts === 'number'
        ? `打卡成功 · +${pts} 成长值${typeof streak === 'number' ? ` · 连续 ${streak} 天` : ''}`
        : '打卡成功',
    )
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
.notice--ok {
  margin: 0 0 14px;
  padding: 10px 12px;
  border-radius: 10px;
  border: 1px solid color-mix(in srgb, #1f8a5b 28%, var(--line));
  background: color-mix(in srgb, #1f8a5b 10%, var(--panel));
  color: #1f8a5b;
  font-size: 13px;
}
.block { margin-top: 34px; }
.cal {
  padding: 16px 16px 12px;
  overflow-x: auto;
}
.cal-months {
  display: grid;
  grid-template-columns: repeat(12, minmax(12px, 1fr));
  gap: 3px;
  margin: 0 0 6px 22px;
  min-width: 220px;
  font-size: 11px;
  color: var(--faint);
}
.cal-month {
  white-space: nowrap;
  overflow: hidden;
  text-overflow: clip;
}
.cal-body {
  display: grid;
  grid-template-columns: 18px minmax(0, 1fr);
  gap: 6px;
  align-items: start;
  min-width: 240px;
}
.cal-dows {
  display: grid;
  grid-template-rows: repeat(7, 12px);
  gap: 3px;
  font-size: 10px;
  color: var(--faint);
  padding-top: 0;
}
.cal-dows span:nth-child(1) { grid-row: 1; }
.cal-dows span:nth-child(2) { grid-row: 3; }
.cal-dows span:nth-child(3) { grid-row: 5; }
.cal-grid {
  display: grid;
  grid-auto-flow: column;
  grid-template-rows: repeat(7, 12px);
  grid-auto-columns: 12px;
  gap: 3px;
}
.cal-cell {
  width: 12px;
  height: 12px;
  padding: 0;
  border: 1px solid color-mix(in srgb, var(--line) 70%, transparent);
  border-radius: 3px;
  background: var(--surface-soft);
  cursor: default;
}
button.cal-cell:not(:disabled) { cursor: pointer; }
button.cal-cell:not(:disabled):hover {
  outline: 1px solid color-mix(in srgb, var(--brand) 45%, transparent);
  outline-offset: 1px;
}
.cal-cell.on {
  background: color-mix(in srgb, var(--brand) 72%, #1f8a5b);
  border-color: transparent;
}
.cal-cell.today:not(.on) {
  box-shadow: inset 0 0 0 1px var(--brand);
}
.cal-cell.future {
  opacity: 0.35;
  cursor: not-allowed;
}
.cal-legend {
  display: flex;
  align-items: center;
  justify-content: flex-end;
  gap: 6px;
  margin-top: 10px;
  font-size: 11px;
  color: var(--faint);
}
.cal-legend .cal-cell { pointer-events: none; }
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
.linkish {
  appearance: none;
  border: 0;
  padding: 0;
  margin: 0;
  background: transparent;
  color: var(--brand);
  font: inherit;
  cursor: pointer;
}
.linkish:hover:not(:disabled) { text-decoration: underline; }
.linkish:disabled { opacity: 0.65; cursor: not-allowed; }

@media (max-width: 680px) {
  .ability { grid-template-columns: 3.6rem minmax(0, 1fr) 2rem; gap: 10px; }
  .table th, .table td { padding: 10px 12px; }
  .page-actions { width: auto; }
}
</style>
