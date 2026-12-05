<template>
  <div class="page page--narrow">
    <JudgeTabs />

    <header class="page-head">
      <div>
        <h1>我的提交</h1>
      </div>
      <div class="page-actions">
        <button
          v-if="filtered.length && !batchMode"
          class="btn ghost"
          type="button"
          :disabled="batchDeleting"
          @click="toggleBatch"
        >
          批量删除
        </button>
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
      <BatchBar
        v-if="batchMode && filtered.length"
        :total="filtered.length"
        :selectable="selectableItems.length"
        :selected="checkedIds.length"
        :busy="batchDeleting"
        @select-all="selectAll"
        @delete="removeChecked"
        @exit="toggleBatch"
      />
      <div v-if="filtered.length" class="list">
        <article v-for="s in filtered" :key="s.submissionId" class="panel item">
          <label v-if="batchMode" class="pick" :title="isPending(verdictKey(s)) ? '判题进行中，暂不可删' : ''">
            <input
              v-model="checkedIds"
              type="checkbox"
              :value="s.submissionId"
              :disabled="isPending(verdictKey(s)) || batchDeleting"
              :aria-label="`选择提交 #${s.submissionId}`"
            />
          </label>
          <div class="item-body">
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
              <button
                class="btn ghost sm del"
                type="button"
                :disabled="deletingId === s.submissionId"
                :title="isPending(verdictKey(s)) ? '判题进行中，稍后可删' : `删除提交 #${s.submissionId}`"
                @click="removeSubmission(s)"
              >
                {{ deletingId === s.submissionId ? '删除中…' : '删除' }}
              </button>
            </div>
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
import BatchBar from '../../components/judge/BatchBar.vue'
import { api } from '../../api/client'
import { useAuthStore } from '../../stores/auth'

type VerdictFilter = 'all' | 'ac' | 'fail' | 'pending'

const auth = useAuthStore()
const route = useRoute()
const router = useRouter()
const items = ref<SubmissionSummary[]>([])
const loading = ref(false)
const error = ref('')
/** 正在删除的提交 id，避免同一行连点重复请求 */
const deletingId = ref<number | null>(null)
/** 批量删除：进入批量态才显示勾选框 */
const batchMode = ref(false)
const batchDeleting = ref(false)
const checkedIds = ref<number[]>([])
const verdictRaw = typeof route.query.verdict === 'string' ? route.query.verdict : 'all'
const verdictFilter = ref<VerdictFilter>(
  verdictRaw === 'ac' || verdictRaw === 'fail' || verdictRaw === 'pending' ? verdictRaw : 'all',
)

function setVerdict(v: VerdictFilter) {
  verdictFilter.value = v
  /* 换筛选后列表变了，之前的勾选不再对应得上 */
  checkedIds.value = []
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

async function removeSubmission(s: SubmissionSummary) {
  if (!auth.token || deletingId.value != null) return
  if (isPending(verdictKey(s))) {
    error.value = '这条提交还在判题，稍后再删'
    return
  }
  const label = `#${s.submissionId}（${s.language || '—'}）`
  if (!window.confirm(`确定删除提交 ${label}？删除后不可恢复。`)) return
  deletingId.value = s.submissionId
  error.value = ''
  try {
    await api.deleteSubmission(s.submissionId)
    items.value = items.value.filter((x) => x.submissionId !== s.submissionId)
  } catch (e: any) {
    error.value = e?.message || '删除失败'
  } finally {
    deletingId.value = null
  }
}

async function load() {
  if (!auth.token) {
    items.value = []
    return
  }
  loading.value = true
  error.value = ''
  checkedIds.value = []
  try {
    const data = await api.listSubmissions({ limit: 50 })
    items.value = Array.isArray(data) ? data : []
  } catch (e: any) {
    error.value = e?.message || '加载失败'
  } finally {
    loading.value = false
  }
}

/** 批量态下能勾的：判题中的卡片复选框是禁用的 */
const selectableItems = computed(() => filtered.value.filter((s) => !isPending(verdictKey(s))))

function toggleBatch() {
  batchMode.value = !batchMode.value
  if (!batchMode.value) checkedIds.value = []
}

function selectAll(next: boolean) {
  checkedIds.value = next ? selectableItems.value.map((s) => s.submissionId) : []
}

async function removeChecked() {
  if (!auth.token || batchDeleting.value) return
  const ids = [...checkedIds.value]
  if (!ids.length) return
  if (!window.confirm(`确定删除选中的 ${ids.length} 条提交记录？删除后不可恢复。`)) return
  batchDeleting.value = true
  error.value = ''
  try {
    const res = await api.deleteSubmissions(ids)
    const skipped = new Set(res.skipped || [])
    const gone = new Set(ids.filter((id) => !skipped.has(id)))
    items.value = items.value.filter((x) => !gone.has(x.submissionId))
    checkedIds.value = []
    if (skipped.size) {
      error.value = `${gone.size} 条已删除，${skipped.size} 条判题中的记录被跳过`
    }
    if (!filtered.value.length) batchMode.value = false
  } catch (e: any) {
    error.value = e?.message || '批量删除失败'
  } finally {
    batchDeleting.value = false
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
.item { padding: 14px 16px; display: flex; align-items: flex-start; gap: 12px; }
.item-body { flex: 1 1 auto; min-width: 0; }
.pick {
  flex: none;
  display: flex;
  align-items: center;
  padding-top: 3px;
}
.pick input {
  accent-color: var(--brand);
  width: 15px;
  height: 15px;
  margin: 0;
  cursor: pointer;
}
.pick input:disabled { cursor: not-allowed; opacity: 0.45; }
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
.del:hover:not(:disabled) {
  color: var(--danger);
  border-color: color-mix(in srgb, var(--danger) 32%, var(--line));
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
</style>
