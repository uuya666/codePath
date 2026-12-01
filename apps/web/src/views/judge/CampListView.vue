<template>
  <div class="page">
    <JudgeTabs />

    <header class="page-head">
      <div>
        <h1>项目集训营</h1>
        <p class="sub">按项目阶段推进：读章节、做题、复盘。也可用 AI 按目标生成专属营。</p>
      </div>
      <div class="page-actions">
        <a class="btn" href="#ai-camp">AI 生成项目</a>
        <RouterLink class="btn ghost" to="/problems">题目列表</RouterLink>
        <RouterLink class="btn ghost" to="/practice">练习沙箱</RouterLink>
        <button class="btn ghost" type="button" :disabled="loading" @click="load">刷新</button>
      </div>
    </header>

    <section id="ai-camp" class="panel craft">
      <div class="section-head craft-head">
        <button class="craft-toggle" type="button" :aria-expanded="craftOpen" @click="craftOpen = !craftOpen">
          <h2>AI 生成项目</h2>
          <AppIcon :name="craftOpen ? 'chevron-up' : 'chevron-down'" :size="16" />
        </button>
        <span class="tag plain">{{ genBusy ? '生成中…' : `个人营 ${mineCount}/20` }}</span>
      </div>
      <template v-if="craftOpen">
        <p v-if="!auth.token" class="notice notice--warn">
          请先
          <RouterLink :to="{ path: '/login', query: { redirect: '/camps#ai-camp' } }">登录</RouterLink>
          后生成专属集训营（仅自己可见）。
        </p>
        <div v-else class="fields craft-fields">
          <label class="field wide">
            <span>项目目标</span>
            <input
              ref="goalInput"
              class="input"
              v-model="gen.goal"
              placeholder="如：两周内过完 Java 后端笔试热身题"
              @change="persistGen"
              @keydown.enter.prevent="runGenerate"
            />
          </label>
          <label class="field">
            <span>目标岗位</span>
            <input
              class="input"
              v-model="gen.targetRole"
              placeholder="如：Java 后端"
              @change="persistGen"
              @keydown.enter.prevent="runGenerate"
            />
          </label>
          <label class="field">
            <span>难度</span>
            <AppSelect v-model="gen.difficulty" :options="diffOptions" aria-label="难度" @change="persistGen" />
          </label>
          <label class="field">
            <span>侧重点</span>
            <AppSelect v-model="gen.focus" :options="focusOptions" aria-label="侧重点" @change="persistGen" />
          </label>
          <label class="field">
            <span>预估时长（小时）</span>
            <input
              class="input"
              type="number"
              min="2"
              max="40"
              v-model.number="gen.estimatedHours"
              @change="persistGen"
              @keydown.enter.prevent="runGenerate"
            />
          </label>
          <div class="craft-foot">
            <button
              class="btn"
              type="button"
              :disabled="genBusy || !gen.goal.trim() || mineCount >= 20"
              @click="runGenerate"
            >{{ genBusy ? '生成中…' : '生成并创建集训营' }}</button>
            <span class="muted tip-inline">从现有题库/章节选题；模型不可用时自动模板降级。回车也可生成。</span>
          </div>
        </div>
        <div v-if="genTips.length" class="gen-tips">
          <span v-if="genTemplate" class="tag">模板降级</span>
          <ul>
            <li v-for="(t, i) in genTips" :key="'tip'+i">{{ t }}</li>
          </ul>
        </div>
      </template>
    </section>

    <div v-if="error" class="notice notice--err">
      <div class="row">
        <span>{{ error }}</span>
        <button class="btn ghost sm" type="button" @click="error = ''">知道了</button>
      </div>
    </div>
    <p v-if="ok" class="notice notice--ok">{{ ok }}</p>

    <div class="filters">
      <button type="button" class="chip" :class="{ on: filter === 'all' }" @click="setFilter('all')">全部</button>
      <button type="button" class="chip" :class="{ on: filter === 'official' }" @click="setFilter('official')">官方</button>
      <button type="button" class="chip" :class="{ on: filter === 'mine' }" @click="setFilter('mine')">我的 AI</button>
      <button type="button" class="chip" :class="{ on: filter === 'active' }" @click="setFilter('active')">进行中</button>
    </div>

    <p v-if="loading" class="empty">集训营加载中…</p>

    <div v-else-if="visibleCamps.length" class="camp-grid">
      <article v-for="c in visibleCamps" :key="c.id" class="panel ccard">
        <RouterLink class="stretch" :to="`/camps/${c.slug}`" :aria-label="`打开 ${c.title}`" />
        <div class="ctop">
          <span class="diff" :data-d="c.difficulty">{{ diffLabel(c.difficulty) }}</span>
          <span class="tag">{{ categoryLabel(c.category) }}</span>
          <span v-if="c.source === 'AI'" class="badge ai">AI</span>
          <span v-if="c.mine" class="badge">我的</span>
          <span v-if="c.templateResult" class="badge">模板</span>
          <span v-if="c.started" class="badge">进行中</span>
          <span v-if="c.progressPercent >= 100" class="badge ok">已完成</span>
        </div>
        <h2>{{ c.title }}</h2>
        <p class="desc">{{ c.summary }}</p>
        <div class="bar" aria-hidden="true">
          <i :style="{ width: `${c.progressPercent || 0}%` }" />
        </div>
        <div class="cfoot">
          <span class="meta">
            {{ c.problemDone || 0 }}/{{ c.problemTotal || 0 }} 题 ·
            {{ c.taskDone || 0 }}/{{ c.taskTotal || 0 }} 任务 ·
            约 {{ c.estimatedHours || '—' }}h
          </span>
          <span class="go">进入营 <AppIcon name="arrow-right" :size="13" /></span>
        </div>
        <div v-if="c.mine" class="card-acts">
          <button class="btn ghost sm" type="button" :disabled="deleting === c.slug" @click.stop="removeCamp(c)">
            {{ deleting === c.slug ? '删除中…' : '删除' }}
          </button>
        </div>
      </article>
    </div>
    <p v-else-if="!loading" class="empty">
      <template v-if="filter !== 'all' && camps.length">
        当前筛选下没有集训营。
        <button class="linkish" type="button" @click="setFilter('all')">看全部</button>
      </template>
      <template v-else>
        暂无集训营。
        <a href="#ai-camp">用 AI 生成一个</a>
        ，或去
        <RouterLink to="/problems">题库</RouterLink>
        。
      </template>
    </p>
  </div>
</template>

<script setup lang="ts">
import { computed, nextTick, onMounted, reactive, ref, watch } from 'vue'
import { useRoute, useRouter } from 'vue-router'
import AppIcon from '../../components/AppIcon.vue'
import AppSelect from '../../components/AppSelect.vue'
import JudgeTabs from '../../components/judge/JudgeTabs.vue'
import { http } from '../../api/http'
import { useAuthStore } from '../../stores/auth'

type CampFilter = 'all' | 'official' | 'mine' | 'active'
const GEN_KEY = 'codepath.camp.generateForm'
const auth = useAuthStore()
const route = useRoute()
const router = useRouter()
const camps = ref<any[]>([])
const loading = ref(false)
const error = ref('')
const ok = ref('')
const genBusy = ref(false)
const deleting = ref<string | null>(null)
const genTips = ref<string[]>([])
const genTemplate = ref(false)
const filter = ref<CampFilter>(parseFilter(route.query.filter))
const goalInput = ref<HTMLInputElement | null>(null)
const craftOpen = ref(typeof window !== 'undefined' && window.location.hash === '#ai-camp')

function parseFilter(raw: unknown): CampFilter {
  const v = typeof raw === 'string' ? raw : ''
  return v === 'official' || v === 'mine' || v === 'active' ? v : 'all'
}

function setFilter(next: CampFilter) {
  filter.value = next
  void router.replace({ query: next === 'all' ? {} : { filter: next } })
}

const saved = (() => {
  try {
    const raw = localStorage.getItem(GEN_KEY)
    return raw ? JSON.parse(raw) : null
  } catch {
    return null
  }
})()

const gen = reactive({
  goal: saved?.goal || '两周内完成 Java 后端笔试热身',
  targetRole: saved?.targetRole || 'Java 后端',
  difficulty: saved?.difficulty || 'MEDIUM',
  focus: saved?.focus || '后端实践',
  estimatedHours: saved?.estimatedHours || 12,
})

const diffOptions = [
  { value: 'EASY', label: '简单' },
  { value: 'MEDIUM', label: '中等' },
  { value: 'HARD', label: '困难' },
]

const focusOptions = [
  { value: '后端实践', label: '后端实践' },
  { value: '算法笔试', label: '算法笔试' },
  { value: '入门基础', label: '入门基础' },
  { value: '前端基础', label: '前端基础' },
  { value: '综合实践', label: '综合实践' },
]

const mineCount = computed(() => camps.value.filter((c) => c.mine).length)

function sortCamps(list: any[]) {
  return [...list].sort((a, b) => {
    const am = a.mine ? 1 : 0
    const bm = b.mine ? 1 : 0
    if (am !== bm) return bm - am
    const aa = a.started && (a.progressPercent || 0) < 100 ? 1 : 0
    const ba = b.started && (b.progressPercent || 0) < 100 ? 1 : 0
    if (aa !== ba) return ba - aa
    const ap = a.progressPercent || 0
    const bp = b.progressPercent || 0
    if (ap !== bp) return bp - ap
    return String(a.title || '').localeCompare(String(b.title || ''), 'zh')
  })
}

const visibleCamps = computed(() => {
  let list = camps.value
  if (filter.value === 'official') list = list.filter((c) => !c.mine && c.source !== 'AI')
  else if (filter.value === 'mine') list = list.filter((c) => c.mine)
  else if (filter.value === 'active') list = list.filter((c) => c.started && (c.progressPercent || 0) < 100)
  return sortCamps(list)
})

function diffLabel(d?: string) {
  return d === 'EASY' ? '简单' : d === 'MEDIUM' ? '中等' : d === 'HARD' ? '困难' : d || '—'
}

function categoryLabel(c?: string) {
  if (c === 'basics') return '入门'
  if (c === 'algorithm') return '算法'
  if (c === 'backend') return '后端'
  if (c === 'frontend') return '前端'
  return c || '综合'
}

function persistGen() {
  try {
    localStorage.setItem(GEN_KEY, JSON.stringify({ ...gen }))
  } catch {
    /* ignore */
  }
}

function flashOk(msg: string) {
  ok.value = msg
  window.setTimeout(() => {
    if (ok.value === msg) ok.value = ''
  }, 2400)
}

async function load() {
  loading.value = true
  error.value = ''
  try {
    const { data } = await http.get('/camps')
    camps.value = Array.isArray(data) ? data : []
  } catch (e: any) {
    error.value = e?.message || '加载失败'
  } finally {
    loading.value = false
  }
}

async function prefillRole() {
  if (!auth.token || (saved?.targetRole && saved.targetRole !== 'Java 后端')) return
  try {
    const { data } = await http.get('/auth/me')
    if (data?.targetRole) gen.targetRole = data.targetRole
    persistGen()
  } catch {
    /* ignore */
  }
}

async function runGenerate() {
  if (!auth.token || !gen.goal.trim()) return
  if (mineCount.value >= 20) {
    error.value = '个人集训营已达上限（20），请先删除不用的营'
    return
  }
  genBusy.value = true
  error.value = ''
  ok.value = ''
  genTips.value = []
  persistGen()
  try {
    const { data } = await http.post(
      '/camps/generate',
      {
        goal: gen.goal.trim(),
        targetRole: gen.targetRole.trim(),
        difficulty: gen.difficulty,
        focus: gen.focus,
        estimatedHours: gen.estimatedHours,
      },
      { timeout: 90000 },
    )
    genTips.value = Array.isArray(data?.tips) ? data.tips : []
    genTemplate.value = !!data?.templateResult
    const slug = data?.camp?.slug
    flashOk(data?.templateResult ? '已用模板生成集训营' : '集训营已生成')
    await load()
    if (slug) await router.push(`/camps/${slug}`)
  } catch (e: any) {
    error.value = e?.message || '生成失败'
  } finally {
    genBusy.value = false
  }
}

async function removeCamp(c: any) {
  if (!c?.slug || !c.mine) return
  if (!window.confirm(`确定删除「${c.title}」？进度将一并清除。`)) return
  deleting.value = c.slug
  error.value = ''
  try {
    await http.delete(`/camps/${encodeURIComponent(c.slug)}`)
    flashOk('已删除')
    await load()
  } catch (e: any) {
    error.value = e?.message || '删除失败'
  } finally {
    deleting.value = null
  }
}

watch(
  () => route.query.filter,
  (v) => {
    filter.value = parseFilter(v)
  },
)

onMounted(async () => {
  await load()
  if (!camps.value.length) craftOpen.value = true
  await prefillRole()
  if (window.location.hash === '#ai-camp') {
    craftOpen.value = true
    await nextTick()
    document.getElementById('ai-camp')?.scrollIntoView({ behavior: 'smooth', block: 'start' })
    goalInput.value?.focus()
  }
})
</script>

<style scoped>
.craft { padding: 18px 20px 20px; margin-bottom: 18px; }
.craft-head { align-items: center; }
.craft-toggle {
  appearance: none;
  border: 0;
  background: transparent;
  padding: 0;
  margin: 0;
  display: inline-flex;
  align-items: center;
  gap: 8px;
  cursor: pointer;
  color: inherit;
  text-align: left;
}
.craft-toggle h2 { margin: 0; }
.craft-fields {
  display: grid;
  grid-template-columns: repeat(2, minmax(0, 1fr));
  gap: 12px;
}
.field > span { font-size: 12.5px; font-weight: 600; color: var(--ink2); }
.field.wide { grid-column: 1 / -1; }
.craft-foot {
  grid-column: 1 / -1;
  display: flex;
  align-items: center;
  gap: 12px;
  flex-wrap: wrap;
}
.tip-inline { font-size: 12.5px; }
.gen-tips {
  margin-top: 14px;
  padding-top: 12px;
  border-top: 1px solid var(--line-soft);
}
.gen-tips ul {
  margin: 8px 0 0;
  padding-left: 1.1rem;
  font-size: 12.8px;
  color: var(--muted);
  line-height: 1.65;
}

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
}
.chip:hover { border-color: var(--link-hover-border, var(--line)); color: var(--ink); }
.chip.on {
  border-color: color-mix(in srgb, var(--brand) 35%, var(--line));
  background: color-mix(in srgb, var(--brand) 10%, transparent);
  color: var(--brand-ink, var(--ink));
  font-weight: 600;
}

.camp-grid {
  display: grid;
  grid-template-columns: repeat(auto-fill, minmax(280px, 1fr));
  gap: 14px;
}
.ccard {
  position: relative;
  padding: 18px 18px 16px;
  display: grid;
  gap: 8px;
  transition: border-color 180ms var(--ease), box-shadow 180ms var(--ease), transform 180ms var(--ease);
}
.ccard:hover {
  border-color: var(--link-hover-border, var(--line));
  box-shadow: var(--shadow-md);
  transform: translateY(-2px);
}
.stretch {
  position: absolute;
  inset: 0;
  z-index: 1;
  border-radius: inherit;
}
.ctop {
  display: flex;
  align-items: center;
  gap: 8px;
  flex-wrap: wrap;
}
.diff {
  font-size: 11.5px;
  font-weight: 650;
  padding: 2px 8px;
  border-radius: 999px;
  border: 1px solid var(--line);
  color: var(--ink2);
}
.diff[data-d='EASY'] {
  color: var(--ok);
  border-color: color-mix(in srgb, var(--ok) 30%, var(--line));
  background: color-mix(in srgb, var(--ok) 10%, transparent);
}
.diff[data-d='MEDIUM'] {
  color: #b7791f;
  border-color: color-mix(in srgb, #b7791f 28%, var(--line));
  background: color-mix(in srgb, #b7791f 8%, transparent);
}
.diff[data-d='HARD'] {
  color: var(--danger);
  border-color: color-mix(in srgb, var(--danger) 28%, var(--line));
  background: color-mix(in srgb, var(--danger) 8%, transparent);
}
.badge {
  font-size: 11px;
  font-weight: 650;
  padding: 2px 8px;
  border-radius: 999px;
  border: 1px solid var(--line);
  color: var(--ink2);
  background: var(--surface-soft);
}
.badge.ai {
  color: var(--brand-ink, var(--brand));
  border-color: color-mix(in srgb, var(--brand) 30%, var(--line));
  background: color-mix(in srgb, var(--brand) 10%, transparent);
}
.badge.ok {
  color: var(--ok);
  border-color: color-mix(in srgb, var(--ok) 30%, var(--line));
  background: color-mix(in srgb, var(--ok) 10%, transparent);
}
.ccard h2 {
  margin: 0;
  font-size: 17px;
  letter-spacing: -0.3px;
  color: var(--ink);
}
.desc {
  margin: 0;
  font-size: 13px;
  line-height: 1.65;
  color: var(--muted);
  display: -webkit-box;
  -webkit-line-clamp: 3;
  -webkit-box-orient: vertical;
  overflow: hidden;
  min-height: 3.9em;
}
.bar {
  height: 6px;
  border-radius: 99px;
  background: var(--line-soft);
  overflow: hidden;
  margin-top: 4px;
}
.bar i {
  display: block;
  height: 100%;
  border-radius: 99px;
  background: var(--brand, #1677ff);
  transition: width 320ms var(--ease);
}
.cfoot {
  display: flex;
  align-items: center;
  justify-content: space-between;
  gap: 10px;
  flex-wrap: wrap;
  margin-top: 2px;
}
.meta { font-size: 12px; color: var(--faint); }
.go {
  display: inline-flex;
  align-items: center;
  gap: 4px;
  font-size: 12.5px;
  color: var(--brand-ink, var(--brand));
  font-weight: 600;
}
.card-acts {
  position: relative;
  z-index: 2;
  display: flex;
  gap: 8px;
}
.row { display: flex; align-items: center; justify-content: space-between; gap: 12px; }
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
.linkish:hover { text-decoration: underline; }

@media (max-width: 720px) {
  .craft-fields { grid-template-columns: minmax(0, 1fr); }
}
</style>
