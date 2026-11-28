<template>
  <div class="page page--narrow">
    <p class="muted"><RouterLink to="/contests">← 比赛列表</RouterLink></p>
    <p v-if="loading" class="empty">比赛加载中…</p>
    <div v-else-if="notFound" class="panel not-found">
      <h1>比赛不存在</h1>
      <p class="sub">链接可能无效，或比赛尚未发布。</p>
      <RouterLink class="btn ghost" to="/contests">返回比赛列表</RouterLink>
    </div>
    <div v-else-if="error" class="notice notice--err">
      <div class="err-row">
        <span>{{ error }}</span>
        <button class="btn ghost sm" @click="load">重试</button>
      </div>
    </div>
    <template v-else-if="c">
      <header class="page-head">
        <div>
          <span class="eyebrow">{{ c.status }}</span>
          <h1>{{ c.title }}</h1>
          <p class="sub mono">{{ fmt(c.startAt) }} → {{ fmt(c.endAt) }}</p>
        </div>
        <div class="page-actions">
          <button
            v-if="auth.token && !c.registered && c.status !== 'ENDED'"
            class="btn"
            :disabled="busy"
            @click="register"
          >报名</button>
          <span v-else-if="c.registered" class="tag">已报名</span>
          <span v-else-if="!auth.token" class="tag plain">登录后报名</span>
        </div>
      </header>

      <section class="panel">
        <p style="white-space:pre-wrap;margin:0">{{ c.descriptionMd || '暂无说明' }}</p>
        <p class="muted" style="margin:12px 0 0;font-size:12.5px">
          计分：每题 AC 得题面分；罚时 = 首次 AC 距开赛分钟数 + 此前每次非 AC × {{ board?.wrongPenaltyMinutes ?? 20 }} 分钟
        </p>
        <p v-if="(c.freezeMinutesBeforeEnd || 0) > 0" class="muted" style="margin:6px 0 0;font-size:12.5px">
          封榜：结束前 {{ c.freezeMinutesBeforeEnd }} 分钟冻结公开榜
          <template v-if="c.freezeAt">（约 {{ fmt(c.freezeAt) }}）</template>
          ；赛后解封
        </p>
        <p v-if="c.frozen || board?.frozen || liveFrozen" class="notice notice--warn" style="margin-top:12px">
          当前处于封榜窗口，公开榜已冻结；管理员可用实时榜查看
        </p>
        <p v-if="liveHint" class="muted" style="margin:8px 0 0;font-size:12.5px">{{ liveHint }}</p>
      </section>

      <div v-if="balloons.length" class="balloons" aria-live="polite">
        <div v-for="b in balloons" :key="b.key" class="balloon">
          🎈 {{ b.displayName }} 通过 {{ b.problemTitle }}
        </div>
      </div>

      <section class="panel">
        <h2 style="margin-top:0">赛题</h2>
        <p v-if="!c.problems?.length" class="muted">暂无题目</p>
        <ul class="plist">
          <li v-for="p in c.problems || []" :key="p.problemId">
            <RouterLink :to="contestProblemLink(p.slug)">{{ p.title }}</RouterLink>
            <span class="muted"> · {{ p.difficulty }} · {{ p.score }} 分</span>
          </li>
        </ul>
        <p v-if="c.registered && c.status === 'RUNNING'" class="muted" style="margin-top:10px;font-size:12.5px">
          打开题目后提交会自动带上本场 contestId
        </p>
      </section>

      <section class="panel">
        <div class="row">
          <h2 style="margin:0">榜单 {{ board?.frozen ? '（已封榜）' : '' }}</h2>
          <div style="display:flex;gap:8px;flex-wrap:wrap">
            <button class="btn ghost" @click="loadStandings(false)">刷新</button>
            <button class="btn ghost" @click="loadStandings(true)">实时榜(管理员)</button>
          </div>
        </div>
        <p v-if="board?.live" class="muted" style="font-size:12.5px">正在显示管理员实时榜</p>
        <p v-if="board?.ruleHint" class="muted" style="font-size:12.5px">{{ board.ruleHint }}</p>
        <div class="scroll">
          <table class="table" style="margin-top:8px;width:100%;min-width:520px">
            <thead>
              <tr>
                <th>#</th>
                <th>选手</th>
                <th>题数</th>
                <th>得分</th>
                <th>罚时</th>
                <th v-for="col in board?.columns || []" :key="col.problemId" :title="col.title">
                  {{ shortTitle(col) }}
                </th>
              </tr>
            </thead>
            <tbody>
              <tr v-for="s in board?.rows || []" :key="s.userId">
                <td>{{ s.rank }}</td>
                <td>{{ s.displayName || s.username }}</td>
                <td>{{ s.solved }}</td>
                <td>{{ s.score }}</td>
                <td>{{ s.penaltyMinutes }}</td>
                <td v-for="(cell, idx) in s.cells || []" :key="idx" :class="cellClass(cell)">
                  {{ cellLabel(cell) }}
                </td>
              </tr>
            </tbody>
          </table>
        </div>
        <p v-if="!(board?.rows?.length)" class="muted">暂无成绩</p>
      </section>
    </template>
  </div>
</template>

<script setup lang="ts">
import { onMounted, onUnmounted, ref } from 'vue'
import { useRoute } from 'vue-router'
import { http } from '../../api/http'
import { useAuthStore } from '../../stores/auth'

const route = useRoute()
const auth = useAuthStore()
const c = ref<any>(null)
const board = ref<any>(null)
const error = ref('')
const loading = ref(false)
const notFound = ref(false)
const busy = ref(false)
const liveFrozen = ref(false)
const liveHint = ref('')
const balloons = ref<{ key: string; displayName: string; problemTitle: string }[]>([])

let es: EventSource | null = null
let viewingLive = false
let balloonSeq = 0

function fmt(v: string) {
  if (!v) return '-'
  return String(v).replace('T', ' ').slice(0, 16)
}

function contestProblemLink(slug: string) {
  const id = c.value?.id
  return id ? `/problems/${slug}?contestId=${id}` : `/problems/${slug}`
}

function shortTitle(col: any) {
  const t = col?.title || col?.slug || '?'
  return t.length > 4 ? t.slice(0, 4) : t
}

function cellLabel(cell: any) {
  if (!cell || cell.state === 'NONE') return '·'
  if (cell.state === 'TRIED') return `-${cell.attempts || 1}`
  const tries = cell.attempts || 1
  const min = cell.acMinutes ?? 0
  return `${tries}/${min}`
}

function cellClass(cell: any) {
  if (!cell) return ''
  if (cell.state === 'AC') return 'ac'
  if (cell.state === 'TRIED') return 'tried'
  return 'none'
}

function pushBalloon(displayName: string, problemTitle: string) {
  const key = `${Date.now()}-${++balloonSeq}`
  balloons.value = [{ key, displayName, problemTitle }, ...balloons.value].slice(0, 6)
  window.setTimeout(() => {
    balloons.value = balloons.value.filter((b) => b.key !== key)
  }, 8000)
}

function closeSse() {
  if (es) {
    es.close()
    es = null
  }
}

function openSse() {
  closeSse()
  if (!auth.token || typeof EventSource === 'undefined') return
  const slug = route.params.slug
  es = new EventSource(
    `/api/v1/contests/${slug}/events?access_token=${encodeURIComponent(auth.token)}`,
  )
  es.addEventListener('hello', () => {
    liveHint.value = '已连接比赛实时通道'
  })
  es.addEventListener('freeze', (ev) => {
    try {
      const data = JSON.parse((ev as MessageEvent).data)
      liveFrozen.value = !!data.frozen
      if (c.value) {
        c.value = { ...c.value, frozen: !!data.frozen, freezeAt: data.freezeAt || c.value.freezeAt }
      }
      liveHint.value = data.frozen ? '封榜已生效（公开榜冻结）' : '封榜已解除 / 未在封榜窗口'
      if (!viewingLive) void loadStandings(false)
    } catch { /* ignore */ }
  })
  es.addEventListener('balloon', (ev) => {
    try {
      const data = JSON.parse((ev as MessageEvent).data)
      pushBalloon(data.displayName || '选手', data.problemTitle || '题目')
    } catch { /* ignore */ }
  })
  es.addEventListener('standings', () => {
    // 封榜中公开榜不跟实时；管理员看实时榜时刷新
    if (viewingLive || !liveFrozen.value) {
      void loadStandings(viewingLive)
    }
  })
  es.addEventListener('ping', () => {
    /* 心跳保活，忽略 */
  })
  es.onerror = () => {
    liveHint.value = '实时通道断开，可手动刷新榜单'
  }
}

async function load() {
  error.value = ''
  notFound.value = false
  loading.value = true
  try {
    const { data } = await http.get(`/contests/${route.params.slug}`)
    if (!data) {
      notFound.value = true
      c.value = null
      return
    }
    c.value = data
    liveFrozen.value = !!data.frozen
    await loadStandings()
    openSse()
  } catch (e: any) {
    const status = e?.response?.status ?? e?.status
    if (status === 404) {
      notFound.value = true
      c.value = null
    } else {
      error.value = e?.message || '加载失败'
    }
  } finally {
    loading.value = false
  }
}

async function loadStandings(live = false) {
  viewingLive = live
  try {
    const { data } = await http.get(`/contests/${route.params.slug}/standings`, {
      params: { limit: 50, live: live ? 'true' : 'false' },
    })
    board.value = data
    if (data?.frozen != null) liveFrozen.value = !!data.frozen
  } catch {
    board.value = null
  }
}

async function register() {
  busy.value = true
  error.value = ''
  try {
    const { data } = await http.post(`/contests/${route.params.slug}/register`)
    c.value = data
  } catch (e: any) {
    error.value = e?.message || '报名失败'
  } finally {
    busy.value = false
  }
}

onMounted(load)
onUnmounted(closeSse)
</script>

<style scoped>
.not-found {
  padding: 28px 24px;
  text-align: center;
}
.not-found h1 {
  margin: 0 0 8px;
  font-size: 22px;
  letter-spacing: -0.4px;
}
.not-found .sub {
  margin: 0 0 18px;
  font-size: 13.5px;
  color: var(--muted);
}
.err-row {
  display: flex;
  align-items: center;
  justify-content: space-between;
  gap: 12px;
  flex-wrap: wrap;
}
.plist { margin: 0; padding-left: 1.1rem; }
.plist li { margin: 6px 0; }
.row { display: flex; align-items: center; justify-content: space-between; gap: 12px; }
.scroll { overflow-x: auto; }
.table { border-collapse: collapse; font-size: 13px; }
.table th, .table td { text-align: left; padding: 6px 8px; border-bottom: 1px solid var(--line, #e8eaef); }
.table td.ac { color: #1b7a4e; font-weight: 600; font-variant-numeric: tabular-nums; }
.table td.tried { color: #b42318; font-variant-numeric: tabular-nums; }
.table td.none { color: var(--muted, #8d94a3); }
.balloons {
  position: sticky;
  top: 12px;
  z-index: 5;
  display: flex;
  flex-direction: column;
  gap: 8px;
  margin: 0 0 12px;
  pointer-events: none;
}
.balloon {
  align-self: flex-end;
  max-width: min(100%, 360px);
  padding: 8px 12px;
  border-radius: 10px;
  background: color-mix(in srgb, #1b7a4e 12%, #fff);
  border: 1px solid color-mix(in srgb, #1b7a4e 35%, #e8eaef);
  color: #145c3b;
  font-size: 13px;
  box-shadow: 0 6px 18px rgba(20, 30, 50, 0.08);
  animation: float-in 0.35s ease-out;
}
@keyframes float-in {
  from { opacity: 0; transform: translateY(8px) scale(0.98); }
  to { opacity: 1; transform: none; }
}
</style>
