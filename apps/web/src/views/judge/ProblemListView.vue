<template>
  <div class="page">
    <JudgeTabs />

    <header class="page-head">
      <div>
        <h1>题库</h1>
        <p class="sub">已发布题目 · 提交后可看判题状态与错题回流</p>
      </div>
      <div class="page-actions">
        <input
          v-model="q"
          class="input search"
          type="search"
          placeholder="按标题 / slug 筛选"
          aria-label="筛选题目"
          @change="syncQuery"
          @keyup.enter="syncQuery"
        />
        <AppSelect
          v-model="difficulty"
          class="diff-select"
          :options="difficultyOptions"
          aria-label="按难度筛选"
          @change="onDifficultyChange"
        />
        <button class="btn ghost" type="button" @click="load">刷新</button>
      </div>
    </header>

    <section v-if="daily" class="panel daily">
      <div class="daily-body">
        <span class="tag">今日一题 · {{ daily.date || '今天' }}</span>
        <h2>{{ daily.title }}</h2>
        <p class="mono muted">{{ daily.slug }} · {{ diffLabel(daily.difficulty) }}</p>
      </div>
      <RouterLink class="btn" :to="`/problems/${daily.slug}`">开始作答</RouterLink>
    </section>

    <div v-if="auth.token" class="filters">
      <button type="button" class="chip" :class="{ on: progressFilter === 'all' }" @click="setProgress('all')">全部</button>
      <button type="button" class="chip" :class="{ on: progressFilter === 'todo' }" @click="setProgress('todo')">未做</button>
      <button type="button" class="chip" :class="{ on: progressFilter === 'tried' }" @click="setProgress('tried')">做过</button>
      <button type="button" class="chip" :class="{ on: progressFilter === 'solved' }" @click="setProgress('solved')">已通过</button>
    </div>

    <div v-if="error" class="notice notice--err">
      <div class="row">
        <span>{{ error }}</span>
        <button class="btn ghost sm" @click="load">重试</button>
      </div>
    </div>
    <p v-else-if="loading" class="empty">题目加载中…</p>

    <div v-else-if="filtered.length" class="prob-grid">
      <RouterLink
        v-for="p in filtered"
        :key="p.id"
        class="panel is-link pcard"
        :class="{ 'is-daily': daily?.slug === p.slug }"
        :to="`/problems/${p.slug}`"
      >
        <div class="ptop">
          <span class="diff" :data-d="p.difficulty">
            <i class="lvl" aria-hidden="true">
              <i v-for="n in 3" :key="n" :class="{ on: n <= levelOf(p.difficulty) }" />
            </i>
            {{ diffLabel(p.difficulty) }}
          </span>
          <span v-if="daily?.slug === p.slug" class="badge">今日</span>
          <span v-if="attemptOf(p.slug)?.solved" class="badge ok">已通过</span>
          <span v-else-if="attemptOf(p.slug)" class="badge tried">做过</span>
          <span class="slug mono">{{ p.slug }}</span>
        </div>
        <h3>{{ p.title }}</h3>
        <div class="pfoot">
          <span class="tag">{{ attemptFoot(p.slug) }}</span>
          <span class="go">{{ attemptOf(p.slug)?.solved ? '再练一次' : '开始作答' }} <AppIcon name="arrow-right" :size="13" /></span>
        </div>
      </RouterLink>
    </div>
    <p v-else class="empty">
      <template v-if="q.trim() || progressFilter !== 'all' || difficulty">
        没有匹配的题目。
        <button class="btn ghost sm" type="button" @click="clearFilters">清空筛选</button>
      </template>
      <template v-else>
        暂无已发布题目。可先去
        <RouterLink to="/practice">练习沙箱</RouterLink>
        。
      </template>
    </p>
  </div>
</template>

<script setup lang="ts">
import { computed, onMounted, ref, watch } from 'vue'
import { useRoute, useRouter } from 'vue-router'
import AppIcon from '../../components/AppIcon.vue'
import AppSelect from '../../components/AppSelect.vue'
import JudgeTabs from '../../components/judge/JudgeTabs.vue'
import type { ProblemSummary } from '@codepath/api'
import { api } from '../../api/client'
import { http } from '../../api/http'
import { useAuthStore } from '../../stores/auth'

type DailyProblem = ProblemSummary & { date?: string }
type ProblemAttempt = {
  problemId: number
  slug: string
  attempts: number
  solved: boolean
  verdictSummary?: string | null
}
type ProgressFilter = 'all' | 'todo' | 'tried' | 'solved'

const auth = useAuthStore()
const route = useRoute()
const router = useRouter()
const items = ref<ProblemSummary[]>([])
const daily = ref<DailyProblem | null>(null)
const attempts = ref<Record<string, ProblemAttempt>>({})
const difficulty = ref(typeof route.query.difficulty === 'string' ? route.query.difficulty : '')
const difficultyOptions = [
  { value: '', label: '全部难度' },
  { value: 'EASY', label: '简单' },
  { value: 'MEDIUM', label: '中等' },
  { value: 'HARD', label: '困难' },
]
const q = ref(typeof route.query.q === 'string' ? route.query.q : '')
const progressRaw = typeof route.query.progress === 'string' ? route.query.progress : 'all'
const progressFilter = ref<ProgressFilter>(
  progressRaw === 'todo' || progressRaw === 'tried' || progressRaw === 'solved' ? progressRaw : 'all',
)
const loading = ref(false)
const error = ref('')

const filtered = computed(() => {
  const key = q.value.trim().toLowerCase()
  const applyProgress = !!auth.token && progressFilter.value !== 'all'
  return items.value.filter((p) => {
    if (key && !p.title.toLowerCase().includes(key) && !p.slug.toLowerCase().includes(key)) {
      return false
    }
    if (!applyProgress) return true
    const a = attempts.value[p.slug]
    if (progressFilter.value === 'todo') return !a
    if (progressFilter.value === 'tried') return !!a && !a.solved
    if (progressFilter.value === 'solved') return !!a?.solved
    return true
  })
})

function syncQuery() {
  const query: Record<string, string> = {}
  if (difficulty.value) query.difficulty = difficulty.value
  if (progressFilter.value !== 'all') query.progress = progressFilter.value
  const key = q.value.trim()
  if (key) query.q = key
  void router.replace({ query })
}

function onDifficultyChange() {
  syncQuery()
  void load()
}

function setProgress(v: ProgressFilter) {
  progressFilter.value = v
  syncQuery()
}

function clearFilters() {
  q.value = ''
  difficulty.value = ''
  progressFilter.value = 'all'
  syncQuery()
  void load()
}

function levelOf(d?: string) {
  return d === 'EASY' ? 1 : d === 'MEDIUM' ? 2 : d === 'HARD' ? 3 : 0
}
function diffLabel(d?: string) {
  return d === 'EASY' ? '简单' : d === 'MEDIUM' ? '中等' : d === 'HARD' ? '困难' : d || '—'
}

function attemptOf(slug: string) {
  return attempts.value[slug]
}

function attemptFoot(slug: string) {
  const a = attemptOf(slug)
  if (!a) return '在线判题'
  if (a.solved) return `已通过 · ${a.attempts} 次提交`
  return `做过 · ${a.attempts} 次提交`
}

async function load() {
  loading.value = true
  error.value = ''
  try {
    const tasks: Promise<unknown>[] = [
      api.listProblems(difficulty.value || undefined),
      http.get<DailyProblem>('/problems/daily').then((r) => r.data).catch(() => null),
    ]
    if (auth.token) {
      tasks.push(http.get<ProblemAttempt[]>('/problems/progress').then((r) => r.data).catch(() => []))
    }
    const [list, day, prog] = await Promise.all(tasks)
    items.value = list as ProblemSummary[]
    daily.value = (day as DailyProblem | null)?.slug ? (day as DailyProblem) : null
    const map: Record<string, ProblemAttempt> = {}
    if (auth.token && Array.isArray(prog)) {
      for (const a of prog as ProblemAttempt[]) {
        if (a?.slug) map[a.slug] = a
      }
    }
    attempts.value = map
  } catch (e: any) {
    error.value = e?.message || '题库加载失败'
  } finally {
    loading.value = false
  }
}

watch(
  () => [route.query.difficulty, route.query.progress, route.query.q] as const,
  ([d, p, queryQ]) => {
    const nextDiff = typeof d === 'string' ? d : ''
    const nextProg: ProgressFilter =
      p === 'todo' || p === 'tried' || p === 'solved' ? p : 'all'
    const nextQ = typeof queryQ === 'string' ? queryQ : ''
    const needReload = nextDiff !== difficulty.value
    difficulty.value = nextDiff
    progressFilter.value = nextProg
    q.value = nextQ
    if (needReload) void load()
  },
)

watch(
  () => auth.token,
  (token, prev) => {
    if (!!token === !!prev) return
    if (!token) {
      attempts.value = {}
      if (progressFilter.value !== 'all') {
        progressFilter.value = 'all'
        syncQuery()
      }
    }
    void load()
  },
)

onMounted(load)
</script>

<style scoped>
.page-actions .diff-select { width: auto; min-width: 132px; }
.page-actions .search { width: 200px; }

.filters {
  display: flex;
  flex-wrap: wrap;
  gap: 8px;
  margin: 0 0 16px;
}
.chip {
  border: 1px solid var(--line);
  background: var(--panel);
  color: var(--ink2);
  border-radius: 999px;
  padding: 5px 12px;
  font-size: 12.5px;
  cursor: pointer;
  transition: border-color 160ms var(--ease), background 160ms var(--ease), color 160ms var(--ease);
}
.chip:hover { border-color: var(--link-hover-border); color: var(--ink); }
.chip.on {
  border-color: var(--solid-border);
  background: var(--solid-bg);
  color: var(--solid-ink);
}

.daily {
  display: flex;
  align-items: center;
  justify-content: space-between;
  gap: 16px;
  flex-wrap: wrap;
  padding: 16px 18px;
  margin-bottom: 18px;
}
.daily-body h2 {
  margin: 6px 0 4px;
  font-size: 17px;
  letter-spacing: -0.3px;
}
.daily-body .muted { margin: 0; font-size: 12px; }

.prob-grid {
  display: grid;
  grid-template-columns: repeat(auto-fill, minmax(288px, 1fr));
  gap: 14px;
}
.pcard {
  display: flex;
  flex-direction: column;
  padding: 16px 17px 14px;
  text-decoration: none;
  color: inherit;
}
.pcard.is-daily {
  border-color: color-mix(in srgb, var(--brand, #3b82f6) 35%, var(--line));
  box-shadow: 0 0 0 1px color-mix(in srgb, var(--brand, #3b82f6) 18%, transparent);
}
.ptop {
  display: flex;
  align-items: center;
  justify-content: space-between;
  gap: 10px;
  margin-bottom: 12px;
}
.diff {
  display: inline-flex;
  align-items: center;
  gap: 7px;
  font-size: 11.5px;
  color: var(--ink2);
}
.badge {
  flex: none;
  font-size: 10.5px;
  font-weight: 600;
  letter-spacing: 0.04em;
  color: var(--brand-ink, #1d4ed8);
  background: color-mix(in srgb, var(--brand, #3b82f6) 12%, transparent);
  border-radius: 999px;
  padding: 2px 7px;
}
.badge.ok {
  color: var(--ok);
  background: color-mix(in srgb, var(--ok) 12%, transparent);
}
.badge.tried {
  color: var(--warn);
  background: color-mix(in srgb, var(--warn) 14%, transparent);
}
.lvl { display: inline-flex; align-items: center; gap: 2px; }
.lvl i {
  width: 3px;
  height: 9px;
  border-radius: 1px;
  background: var(--line);
}
.lvl i.on { background: var(--muted); }
.slug {
  margin-left: auto;
  font-size: 11px;
  color: var(--faint);
  white-space: nowrap;
  overflow: hidden;
  text-overflow: ellipsis;
}
.pcard h3 {
  margin: 0 0 16px;
  font-size: 15px;
  font-weight: 600;
  letter-spacing: -0.2px;
  color: var(--ink);
  line-height: 1.45;
}
.pfoot {
  display: flex;
  align-items: center;
  justify-content: space-between;
  gap: 10px;
  margin-top: auto;
  padding-top: 11px;
  border-top: 1px solid var(--line-soft);
}
.go {
  display: inline-flex;
  align-items: center;
  gap: 4px;
  font-size: 12.5px;
  color: var(--muted);
  transition: color 180ms var(--ease), transform 180ms var(--ease);
}
.pcard:hover .go { color: var(--ink); transform: translateX(2px); }

.row { display: flex; align-items: center; justify-content: space-between; gap: 12px; }

@media (max-width: 680px) {
  .prob-grid { grid-template-columns: minmax(0, 1fr); }
  .page-actions { width: 100%; }
  .page-actions .search,
  .page-actions .diff-select { flex: 1; min-width: 0; width: auto; }
}
</style>
