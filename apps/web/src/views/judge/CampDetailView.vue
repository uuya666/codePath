<template>
  <div class="page page--narrow">
    <JudgeTabs />

    <RouterLink class="crumb" to="/camps">
      <AppIcon name="arrow-left" :size="14" />
      项目集训营
    </RouterLink>

    <div v-if="error" class="notice notice--err">
      <div class="row">
        <span>{{ error }}</span>
        <button class="btn ghost sm" type="button" @click="() => load()">重试</button>
      </div>
    </div>
    <p v-else-if="loading" class="empty">集训营加载中…</p>

    <template v-else-if="camp">
      <header class="page-head">
        <div>
          <div class="tags">
            <span class="diff" :data-d="camp.difficulty">{{ diffLabel(camp.difficulty) }}</span>
            <span class="tag">{{ categoryLabel(camp.category) }}</span>
            <span v-if="camp.source === 'AI'" class="tag">AI 生成</span>
            <span v-if="camp.templateResult" class="tag">模板降级</span>
            <span v-if="camp.mine" class="tag">仅自己可见</span>
            <span v-if="camp.progressPercent >= 100" class="tag ok">已完成</span>
            <span v-else-if="camp.started" class="tag">进行中</span>
          </div>
          <h1 v-if="!editing">{{ camp.title }}</h1>
          <input
            v-else
            class="input edit-title"
            v-model="editTitle"
            maxlength="120"
            aria-label="集训营标题"
          />
          <p v-if="!editing" class="sub">{{ camp.summary }}</p>
          <textarea
            v-else
            class="textarea edit-summary"
            v-model="editSummary"
            rows="3"
            maxlength="500"
            aria-label="集训营简介"
          />
        </div>
        <div class="page-actions">
          <button
            v-if="auth.token && nextTask && !editing"
            class="btn"
            type="button"
            :disabled="busy"
            @click="goNext"
          >{{ camp.started ? '继续下一任务' : '开始本营' }}</button>
          <button
            v-else-if="auth.token && camp.progressPercent >= 100 && !editing"
            class="btn ghost"
            type="button"
            disabled
          >已全部完成</button>
          <RouterLink
            v-else-if="!auth.token"
            class="btn"
            :to="{ path: '/login', query: { redirect: route.fullPath } }"
          >登录后同步进度</RouterLink>
          <template v-if="camp.mine && editing">
            <button class="btn" type="button" :disabled="busy" @click="saveMeta">保存</button>
            <button class="btn ghost" type="button" :disabled="busy" @click="cancelEdit">取消</button>
          </template>
          <button
            v-else-if="camp.mine"
            class="btn ghost"
            type="button"
            :disabled="busy"
            @click="startEdit"
          >重命名</button>
          <button v-if="!editing" class="btn ghost" type="button" @click="copyLink">
            {{ linkCopied ? '已复制' : '复制链接' }}
          </button>
          <button
            v-if="camp.mine && !editing"
            class="btn ghost"
            type="button"
            :disabled="busy"
            @click="removeCamp"
          >删除</button>
          <RouterLink v-if="!editing" class="btn ghost" to="/problems">题库</RouterLink>
        </div>
      </header>

      <section class="panel progress">
        <div class="prow">
          <div>
            <b>{{ camp.progressPercent || 0 }}%</b>
            <span class="muted">总进度</span>
          </div>
          <div>
            <b>{{ camp.problemDone || 0 }}/{{ camp.problemTotal || 0 }}</b>
            <span class="muted">题目 AC</span>
          </div>
          <div>
            <b>{{ camp.taskDone || 0 }}/{{ camp.taskTotal || 0 }}</b>
            <span class="muted">任务</span>
          </div>
          <div>
            <b>{{ camp.estimatedHours || '—' }}h</b>
            <span class="muted">预估</span>
          </div>
        </div>
        <div class="bar" aria-hidden="true">
          <i :style="{ width: `${camp.progressPercent || 0}%` }" />
        </div>
        <p v-if="nextTask" class="next-hint">
          下一任务：<b>{{ nextTask.title }}</b>
          <span class="muted">· {{ typeLabel(nextTask.taskType) }}</span>
        </p>
      </section>

      <section v-for="(stage, si) in camp.stages || []" :key="stage.id" class="stage">
        <div class="section-head">
          <h2>阶段 {{ si + 1 }} · {{ stage.title }}</h2>
          <span class="tag plain">{{ stageDoneCount(stage) }}/{{ stage.tasks?.length || 0 }} · {{ stagePercent(stage) }}%</span>
        </div>
        <p v-if="stage.summary" class="stage-sum muted">{{ stage.summary }}</p>
        <div class="stage-bar" aria-hidden="true"><i :style="{ width: `${stagePercent(stage)}%` }" /></div>
        <div class="tasks">
          <article
            v-for="t in stage.tasks || []"
            :key="t.id"
            class="panel task"
            :class="{ done: t.done, next: nextTask?.id === t.id }"
          >
            <div class="ttop">
              <span class="ttype">{{ typeLabel(t.taskType) }}</span>
              <span v-if="t.required" class="req">必修</span>
              <span v-else class="req opt">选修</span>
              <span v-if="nextTask?.id === t.id && !t.done" class="badge nextb">下一步</span>
              <span v-if="t.done" class="badge ok">已完成</span>
              <span
                v-else-if="t.taskType === 'PROBLEM' && !t.problemAvailable"
                class="badge"
              >题目不可用</span>
            </div>
            <h3>{{ t.title }}</h3>
            <p v-if="t.guideMd" class="guide">{{ t.guideMd }}</p>
            <div class="acts">
              <RouterLink
                v-if="t.taskType === 'PROBLEM' && t.problemAvailable && t.problemSlug"
                class="btn sm"
                :to="problemTo(t.problemSlug)"
              >{{ t.done ? '再练一次' : '去做题' }}</RouterLink>
              <RouterLink
                v-else-if="t.taskType === 'LESSON' && t.courseSlug && t.lessonSlug"
                class="btn sm"
                :to="lessonTo(t.courseSlug, t.lessonSlug)"
              >去阅读</RouterLink>
              <RouterLink
                v-else-if="t.taskType === 'GUIDE'"
                class="btn ghost sm"
                to="/community"
              >去社区</RouterLink>
              <button
                v-if="(t.taskType === 'LESSON' || t.taskType === 'GUIDE') && !t.done"
                class="btn ghost sm"
                type="button"
                :disabled="!auth.token || busyId === t.id"
                @click="completeTask(t.id)"
              >{{ busyId === t.id ? '标记中…' : '标记完成' }}</button>
              <button
                v-if="(t.taskType === 'LESSON' || t.taskType === 'GUIDE') && t.done"
                class="btn ghost sm"
                type="button"
                :disabled="!auth.token || busyId === t.id"
                @click="uncompleteTask(t.id)"
              >{{ busyId === t.id ? '撤销中…' : '撤销完成' }}</button>
              <span v-if="!auth.token && (t.taskType === 'LESSON' || t.taskType === 'GUIDE')" class="hint">
                <RouterLink :to="{ path: '/login', query: { redirect: route.fullPath } }">登录</RouterLink>
                后可标记
              </span>
            </div>
          </article>
        </div>
      </section>
    </template>

    <p v-else class="empty">
      集训营不存在。返回
      <RouterLink to="/camps">列表</RouterLink>
      。
    </p>
  </div>
</template>

<script setup lang="ts">
import { computed, nextTick, onMounted, onUnmounted, ref, watch } from 'vue'
import { useRoute, useRouter } from 'vue-router'
import AppIcon from '../../components/AppIcon.vue'
import JudgeTabs from '../../components/judge/JudgeTabs.vue'
import { http } from '../../api/http'
import { useAuthStore } from '../../stores/auth'

const auth = useAuthStore()
const route = useRoute()
const router = useRouter()
const camp = ref<any>(null)
const loading = ref(false)
const error = ref('')
const busy = ref(false)
const busyId = ref<number | null>(null)
const linkCopied = ref(false)
const editing = ref(false)
const editTitle = ref('')
const editSummary = ref('')

const nextTask = computed(() => {
  for (const stage of camp.value?.stages || []) {
    for (const t of stage.tasks || []) {
      if (!t.done) return t
    }
  }
  return null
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

function typeLabel(t?: string) {
  if (t === 'PROBLEM') return '刷题'
  if (t === 'LESSON') return '阅读'
  if (t === 'GUIDE') return '复盘'
  return t || '任务'
}

function stageDoneCount(stage: any) {
  return (stage?.tasks || []).filter((t: any) => t.done).length
}

function stagePercent(stage: any) {
  const total = stage?.tasks?.length || 0
  if (!total) return 0
  return Math.round((100 * stageDoneCount(stage)) / total)
}

function startEdit() {
  editTitle.value = camp.value?.title || ''
  editSummary.value = camp.value?.summary || ''
  editing.value = true
}

function cancelEdit() {
  editing.value = false
}

async function saveMeta() {
  if (!camp.value?.slug || !editTitle.value.trim()) return
  busy.value = true
  error.value = ''
  try {
    const { data } = await http.put(`/camps/${encodeURIComponent(camp.value.slug)}`, {
      title: editTitle.value.trim(),
      summary: editSummary.value.trim(),
    })
    camp.value = data
    editing.value = false
    if (data?.title) document.title = `${data.title} · CodePath`
  } catch (e: any) {
    error.value = e?.message || '保存失败'
  } finally {
    busy.value = false
  }
}

function campSlug() {
  return String(camp.value?.slug || route.params.slug || '')
}

function problemTo(slug: string) {
  return { path: `/problems/${slug}`, query: { fromCamp: campSlug() } }
}

function lessonTo(courseSlug: string, lessonSlug: string) {
  return { path: `/learn/${courseSlug}/${lessonSlug}`, query: { fromCamp: campSlug() } }
}

function taskHref(t: any) {
  if (t.taskType === 'PROBLEM' && t.problemAvailable && t.problemSlug) return problemTo(t.problemSlug)
  if (t.taskType === 'LESSON' && t.courseSlug && t.lessonSlug) return lessonTo(t.courseSlug, t.lessonSlug)
  if (t.taskType === 'GUIDE') return '/community'
  return null
}

async function load(quiet = false) {
  const slug = String(route.params.slug || '')
  if (!slug) return
  if (!quiet) {
    loading.value = true
    camp.value = null
  }
  error.value = ''
  try {
    const { data } = await http.get(`/camps/${encodeURIComponent(slug)}`)
    camp.value = data
    if (data?.title) document.title = `${data.title} · CodePath`
    if (!quiet) await scrollToNext()
  } catch (e: any) {
    error.value = e?.message || '加载失败'
  } finally {
    loading.value = false
  }
}

async function goNext() {
  if (!auth.token || !camp.value?.slug) return
  busy.value = true
  error.value = ''
  try {
    if (!camp.value.started) {
      await http.post(`/camps/${encodeURIComponent(camp.value.slug)}/start`)
      await load(true)
    }
    const t = nextTask.value
    if (!t) return
    const href = taskHref(t)
    if (href) await router.push(href)
    else if (t.taskType === 'LESSON' || t.taskType === 'GUIDE') await completeTask(t.id)
  } catch (e: any) {
    error.value = e?.message || '操作失败'
  } finally {
    busy.value = false
  }
}

async function completeTask(taskId: number) {
  if (!auth.token || !camp.value?.slug) return
  busyId.value = taskId
  error.value = ''
  try {
    const { data } = await http.post(
      `/camps/${encodeURIComponent(camp.value.slug)}/tasks/${taskId}/complete`,
    )
    camp.value = data
    await scrollToNext()
  } catch (e: any) {
    error.value = e?.message || '标记失败'
  } finally {
    busyId.value = null
  }
}

async function uncompleteTask(taskId: number) {
  if (!auth.token || !camp.value?.slug) return
  busyId.value = taskId
  error.value = ''
  try {
    const { data } = await http.post(
      `/camps/${encodeURIComponent(camp.value.slug)}/tasks/${taskId}/uncomplete`,
    )
    camp.value = data
  } catch (e: any) {
    error.value = e?.message || '撤销失败'
  } finally {
    busyId.value = null
  }
}

async function scrollToNext() {
  await nextTick()
  const el = document.querySelector('.task.next')
  el?.scrollIntoView({ behavior: 'smooth', block: 'center' })
}

function onVisible() {
  if (document.visibilityState === 'visible' && camp.value?.slug) {
    void load(true)
  }
}

async function copyLink() {
  try {
    await navigator.clipboard.writeText(window.location.href)
    linkCopied.value = true
    window.setTimeout(() => { linkCopied.value = false }, 1600)
  } catch {
    error.value = '复制失败'
  }
}

async function removeCamp() {
  if (!camp.value?.mine || !camp.value?.slug) return
  if (!window.confirm(`确定删除「${camp.value.title}」？进度将一并清除。`)) return
  busy.value = true
  error.value = ''
  try {
    await http.delete(`/camps/${encodeURIComponent(camp.value.slug)}`)
    await router.replace('/camps')
  } catch (e: any) {
    error.value = e?.message || '删除失败'
  } finally {
    busy.value = false
  }
}

watch(() => route.params.slug, () => load())
onMounted(() => {
  void load()
  document.addEventListener('visibilitychange', onVisible)
})
onUnmounted(() => {
  document.removeEventListener('visibilitychange', onVisible)
})
</script>

<style scoped>
.crumb {
  display: inline-flex;
  align-items: center;
  gap: 6px;
  margin: 0 0 14px;
  font-size: 13px;
  color: var(--muted);
  text-decoration: none;
}
.crumb:hover { color: var(--ink); }
.tags { display: flex; flex-wrap: wrap; gap: 8px; margin-bottom: 8px; }
.diff {
  font-size: 11.5px;
  font-weight: 650;
  padding: 2px 8px;
  border-radius: 999px;
  border: 1px solid var(--line);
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
.tag.ok {
  color: var(--ok);
  border-color: color-mix(in srgb, var(--ok) 30%, var(--line));
  background: color-mix(in srgb, var(--ok) 10%, transparent);
}

.progress { padding: 16px 18px; margin-bottom: 18px; }
.prow {
  display: grid;
  grid-template-columns: repeat(4, minmax(0, 1fr));
  gap: 12px;
  margin-bottom: 12px;
}
.prow > div { display: grid; gap: 2px; }
.prow b { font-size: 18px; letter-spacing: -0.4px; color: var(--ink); }
.prow .muted { font-size: 11.5px; color: var(--faint); }
.bar {
  height: 7px;
  border-radius: 99px;
  background: var(--line-soft);
  overflow: hidden;
}
.bar i {
  display: block;
  height: 100%;
  border-radius: 99px;
  background: var(--brand, #1677ff);
  transition: width 320ms var(--ease);
}
.next-hint {
  margin: 12px 0 0;
  font-size: 13px;
  color: var(--ink2);
}
.next-hint .muted { margin-left: 6px; color: var(--faint); }

.stage { margin-bottom: 22px; }
.stage-sum { margin: -4px 0 10px; font-size: 13px; }
.stage-bar {
  height: 5px;
  border-radius: 99px;
  background: var(--line-soft);
  overflow: hidden;
  margin: 0 0 12px;
}
.stage-bar i {
  display: block;
  height: 100%;
  border-radius: 99px;
  background: color-mix(in srgb, var(--brand, #1677ff) 75%, #94a3b8);
  transition: width 280ms var(--ease);
}
.edit-title {
  font-size: 22px;
  font-weight: 700;
  letter-spacing: -0.4px;
  margin: 0 0 8px;
}
.edit-summary { margin: 0 0 4px; }
.tasks { display: grid; gap: 10px; }
.task { padding: 14px 16px; }
.task.done { opacity: 0.92; }
.task.next {
  box-shadow: inset 0 0 0 1px color-mix(in srgb, var(--brand) 35%, var(--line));
}
.ttop { display: flex; align-items: center; gap: 8px; flex-wrap: wrap; margin-bottom: 6px; }
.ttype {
  font-size: 11.5px;
  font-weight: 650;
  padding: 2px 8px;
  border-radius: 999px;
  border: 1px solid var(--line);
  color: var(--ink2);
  background: var(--surface-soft);
}
.req { font-size: 11px; color: var(--muted); }
.req.opt { color: var(--faint); }
.badge {
  font-size: 11px;
  font-weight: 650;
  padding: 2px 8px;
  border-radius: 999px;
  border: 1px solid var(--line);
  color: var(--ink2);
}
.badge.ok {
  color: var(--ok);
  border-color: color-mix(in srgb, var(--ok) 30%, var(--line));
  background: color-mix(in srgb, var(--ok) 10%, transparent);
}
.badge.nextb {
  color: var(--brand-ink, var(--brand));
  border-color: color-mix(in srgb, var(--brand) 30%, var(--line));
  background: color-mix(in srgb, var(--brand) 10%, transparent);
}
.task h3 {
  margin: 0 0 6px;
  font-size: 15px;
  font-weight: 600;
  color: var(--ink);
}
.guide {
  margin: 0 0 10px;
  font-size: 13px;
  line-height: 1.65;
  color: var(--muted);
}
.acts { display: flex; flex-wrap: wrap; gap: 8px; align-items: center; }
.hint { font-size: 12.5px; color: var(--faint); }
.row { display: flex; align-items: center; justify-content: space-between; gap: 12px; }

@media (max-width: 680px) {
  .prow { grid-template-columns: repeat(2, minmax(0, 1fr)); }
}
</style>
