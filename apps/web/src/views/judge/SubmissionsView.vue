<template>
  <div class="page page--narrow">
    <JudgeTabs />

    <header class="page-head">
      <div>
        <h1>我的提交</h1>
        <p class="sub">跨题目查看最近判题结果，可回看详情或重练</p>
      </div>
      <div class="page-actions">
        <button class="btn ghost" type="button" :disabled="loading" @click="load">
          {{ loading ? '加载中…' : '刷新' }}
        </button>
      </div>
    </header>

    <p v-if="!auth.token" class="notice notice--warn">
      请先
      <RouterLink :to="{ path: '/login', query: { redirect: '/submissions' } }">登录</RouterLink>
      后查看提交记录
    </p>
    <div v-if="error" class="notice notice--err">
      <div class="row">
        <span>{{ error }}</span>
        <button class="btn ghost sm" type="button" @click="load">重试</button>
      </div>
    </div>
    <p v-else-if="loading && auth.token" class="empty">提交记录加载中…</p>

    <template v-else-if="auth.token && items.length">
      <div class="filters">
        <button type="button" class="chip" :class="{ on: verdictFilter === 'all' }" @click="setVerdict('all')">全部</button>
        <button type="button" class="chip" :class="{ on: verdictFilter === 'ac' }" @click="setVerdict('ac')">通过</button>
        <button type="button" class="chip" :class="{ on: verdictFilter === 'fail' }" @click="setVerdict('fail')">未通过</button>
        <button type="button" class="chip" :class="{ on: verdictFilter === 'pending' }" @click="setVerdict('pending')">判题中</button>
      </div>
      <div v-if="filtered.length" class="list">
        <article v-for="s in filtered" :key="s.submissionId" class="panel item">
          <div class="top">
            <div>
              <h2>
                <RouterLink :to="problemLink(s)">{{ s.problemTitle || s.problemSlug }}</RouterLink>
              </h2>
              <p class="meta mono">
                #{{ s.submissionId }} · {{ s.language || '—' }} · {{ s.createdAt || '—' }}
              </p>
            </div>
            <span class="verdict" :data-v="verdictKey(s)">{{ verdictLabel(s) }}</span>
          </div>
          <div class="actions">
            <RouterLink class="btn sm" :to="problemLink(s)">查看结果</RouterLink>
            <RouterLink class="btn ghost sm" :to="`/problems/${s.problemSlug}`">重练此题</RouterLink>
          </div>
        </article>
      </div>
      <p v-else class="empty">
        没有匹配的提交记录。
        <button class="linkish" type="button" @click="setVerdict('all')">查看全部</button>
        或去
        <RouterLink to="/problems">题库</RouterLink>
        。
      </p>
    </template>
    <p v-else-if="auth.token && !error" class="empty">
      还没有提交。
      <RouterLink to="/problems">去题库</RouterLink>
      或
      <RouterLink to="/practice">练习沙箱</RouterLink>
      先写一段。
    </p>
  </div>
</template>

<script setup lang="ts">
import { computed, onMounted, ref, watch } from 'vue'
import { useRoute, useRouter } from 'vue-router'
import type { SubmissionSummary } from '@codepath/api'
import JudgeTabs from '../../components/judge/JudgeTabs.vue'
import { api } from '../../api/client'
import { useAuthStore } from '../../stores/auth'

type VerdictFilter = 'all' | 'ac' | 'fail' | 'pending'

const auth = useAuthStore()
const route = useRoute()
const router = useRouter()
const items = ref<SubmissionSummary[]>([])
const loading = ref(false)
const error = ref('')
const verdictRaw = typeof route.query.verdict === 'string' ? route.query.verdict : 'all'
const verdictFilter = ref<VerdictFilter>(
  verdictRaw === 'ac' || verdictRaw === 'fail' || verdictRaw === 'pending' ? verdictRaw : 'all',
)

function setVerdict(v: VerdictFilter) {
  verdictFilter.value = v
  void router.replace({ query: v === 'all' ? {} : { verdict: v } })
}

function problemLink(s: SubmissionSummary) {
  const q = s.submissionId ? `?submissionId=${s.submissionId}` : ''
  return `/problems/${s.problemSlug}${q}`
}

function verdictKey(s: SubmissionSummary) {
  return (s.verdictSummary || s.status || '').toUpperCase()
}

function isPending(v: string) {
  return v === 'PENDING' || v === 'RUNNING' || v === 'QUEUED'
}

function isFail(v: string) {
  return v === 'WA' || v === 'TLE' || v === 'MLE' || v === 'RE' || v === 'CE' || v === 'SYSTEM_ERROR'
}

const filtered = computed(() => {
  if (verdictFilter.value === 'all') return items.value
  return items.value.filter((s) => {
    const v = verdictKey(s)
    if (verdictFilter.value === 'ac') return v === 'AC'
    if (verdictFilter.value === 'pending') return isPending(v)
    if (verdictFilter.value === 'fail') return isFail(v)
    return true
  })
})

function verdictLabel(s: SubmissionSummary) {
  const v = verdictKey(s)
  if (v === 'AC') return '通过'
  if (v === 'WA') return '答案错误'
  if (v === 'TLE') return '超时'
  if (v === 'MLE') return '超内存'
  if (v === 'RE') return '运行错误'
  if (v === 'CE') return '编译错误'
  if (isPending(v)) return '判题中'
  if (v === 'SYSTEM_ERROR' || v === 'COMPLETED') return s.verdictSummary || s.status || '—'
  return s.verdictSummary || s.status || '—'
}

async function load() {
  if (!auth.token) {
    items.value = []
    return
  }
  loading.value = true
  error.value = ''
  try {
    const data = await api.listSubmissions({ limit: 50 })
    items.value = Array.isArray(data) ? data : []
  } catch (e: any) {
    error.value = e?.message || '加载失败'
  } finally {
    loading.value = false
  }
}

watch(
  () => route.query.verdict,
  (v) => {
    const next: VerdictFilter =
      v === 'ac' || v === 'fail' || v === 'pending' ? v : 'all'
    verdictFilter.value = next
  },
)

onMounted(load)
</script>

<style scoped>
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
  font-weight: 550;
  cursor: pointer;
  transition: border-color 160ms var(--ease), background 160ms var(--ease), color 160ms var(--ease);
}
.chip:hover { border-color: var(--link-hover-border, var(--line)); }
.chip.on {
  color: var(--brand-ink, var(--ink));
  border-color: color-mix(in srgb, var(--brand, #1677ff) 35%, var(--line));
  background: color-mix(in srgb, var(--brand, #1677ff) 10%, transparent);
}
.empty a {
  color: var(--brand);
  text-decoration: none;
}
.empty a:hover { text-decoration: underline; }
.list { display: grid; gap: 10px; }
.item { padding: 14px 16px; }
.top {
  display: flex;
  align-items: flex-start;
  justify-content: space-between;
  gap: 12px;
  flex-wrap: wrap;
}
.top h2 {
  margin: 0 0 4px;
  font-size: 15px;
  font-weight: 600;
  letter-spacing: -0.2px;
}
.top h2 a { color: var(--ink); text-decoration: none; }
.top h2 a:hover { color: var(--brand-ink); }
.meta { margin: 0; font-size: 11.5px; color: var(--faint); }
.verdict {
  flex: none;
  font-size: 11.5px;
  font-weight: 650;
  border-radius: 999px;
  padding: 3px 9px;
  border: 1px solid var(--line);
  color: var(--ink2);
  background: var(--surface-soft);
}
.verdict[data-v="AC"] {
  color: var(--ok);
  border-color: color-mix(in srgb, var(--ok) 30%, var(--line));
  background: color-mix(in srgb, var(--ok) 10%, transparent);
}
.verdict[data-v="WA"],
.verdict[data-v="RE"],
.verdict[data-v="CE"],
.verdict[data-v="TLE"],
.verdict[data-v="MLE"] {
  color: var(--danger);
  border-color: color-mix(in srgb, var(--danger) 28%, var(--line));
  background: color-mix(in srgb, var(--danger) 8%, transparent);
}
.actions { display: flex; gap: 8px; flex-wrap: wrap; margin-top: 12px; }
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
</style>
