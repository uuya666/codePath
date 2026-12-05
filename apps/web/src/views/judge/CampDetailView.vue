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

      <section class="panel assets">
        <div class="section-head">
          <h2>项目物料（可选获取）</h2>
          <span class="tag plain">{{ assets.length }} 项</span>
        </div>
        <p class="muted asset-tip">
          提供接口文档、基础框架，以及前端 / 后端 / 数据库等实战代码。可在线预览、单包下载；勾选所需模块后一键打包为可运行工程脚手架（ZIP），按需组合、不强绑整包。
        </p>
        <p v-if="assetsLoading" class="empty">物料加载中…</p>
        <p v-else-if="!assets.length" class="empty">本营暂无物料包。</p>
        <div v-else class="asset-list">
          <label v-for="a in assets" :key="a.id" class="asset-item" :class="{ claimed: a.claimed }">
            <input
              type="checkbox"
              :value="a.id"
              :disabled="!auth.token || assetBusy"
              v-model="selectedAssetIds"
            />
            <div class="asset-body">
              <div class="asset-top">
                <b>{{ a.title }}</b>
                <span class="tag">{{ assetKindLabel(a.kind) }}</span>
                <span v-if="a.claimed" class="tag ok">已获取</span>
              </div>
              <p class="asset-sum">{{ a.summary }}</p>
            </div>
            <div class="asset-ops">
              <button
                class="btn ghost sm"
                type="button"
                :disabled="assetBusy || previewBusy"
                @click.prevent="openPreview(a)"
              >预览</button>
              <button
                class="btn ghost sm"
                type="button"
                :disabled="!auth.token || assetBusy"
                @click.prevent="downloadAsset(a)"
              >下载</button>
            </div>
          </label>
        </div>
        <div class="asset-acts">
          <RouterLink
            v-if="!auth.token"
            class="btn"
            :to="{ path: '/login', query: { redirect: route.fullPath } }"
          >登录后获取</RouterLink>
          <template v-else>
            <button class="btn ghost sm" type="button" :disabled="assetBusy" @click="selectAllAssets">全选</button>
            <button class="btn ghost sm" type="button" :disabled="assetBusy" @click="selectedAssetIds = []">清空</button>
            <button
              class="btn ghost"
              type="button"
              :disabled="assetBusy || !selectedAssetIds.length"
              @click="claimSelected"
            >{{ assetBusy ? '处理中…' : `获取所选（${selectedAssetIds.length}）` }}</button>
            <button
              class="btn"
              type="button"
              :disabled="assetBusy || !selectedAssetIds.length"
              @click="downloadBundle"
            >{{ assetBusy ? '处理中…' : `打包下载 ZIP（${selectedAssetIds.length}）` }}</button>
          </template>
        </div>
        <p v-if="assetMsg" class="notice notice--ok">{{ assetMsg }}</p>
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
            <!-- guideMd 可能是完整 Markdown 方案（AI 营首阶段），按 Markdown 渲染而非纯文本 -->
            <div v-if="t.guideMd" class="guide md-body" v-html="renderMarkdown(t.guideMd)"></div>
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

    <div v-if="previewAsset" class="modal-mask" @click.self="closePreview">
      <div class="modal panel" role="dialog" aria-modal="true" :aria-label="previewAsset.title">
        <div class="section-head">
          <h2>{{ previewAsset.title }}</h2>
          <button class="btn ghost sm" type="button" @click="closePreview">关闭</button>
        </div>
        <p v-if="previewAsset.summary" class="muted modal-sum">{{ previewAsset.summary }}</p>
        <div class="md-body" v-html="previewHtml"></div>
        <div class="asset-acts modal-acts">
          <button
            class="btn"
            type="button"
            :disabled="!auth.token || assetBusy"
            @click="downloadAsset(previewAsset)"
          >下载 Markdown</button>
          <span v-if="!auth.token" class="hint">
            <RouterLink :to="{ path: '/login', query: { redirect: route.fullPath } }">登录</RouterLink>
            后可下载 / 打包
          </span>
        </div>
      </div>
    </div>
  </div>
</template>

<script setup lang="ts">
import { computed, nextTick, onMounted, onUnmounted, ref, watch } from 'vue'
import { useRoute, useRouter } from 'vue-router'
import AppIcon from '../../components/AppIcon.vue'
import JudgeTabs from '../../components/judge/JudgeTabs.vue'
import { http } from '../../api/http'
import { useAuthStore } from '../../stores/auth'
import { renderMarkdown } from '../../utils/markdown'
import type { CampAsset, CampDetail, CampStage, CampTask } from '../../types/camp'

const auth = useAuthStore()
const route = useRoute()
const router = useRouter()
const camp = ref<CampDetail | null>(null)
const loading = ref(false)
const error = ref('')
const busy = ref(false)
const busyId = ref<number | null>(null)
const linkCopied = ref(false)
const editing = ref(false)
const editTitle = ref('')
const editSummary = ref('')
const assets = ref<CampAsset[]>([])
const assetsLoading = ref(false)
const assetBusy = ref(false)
const selectedAssetIds = ref<number[]>([])
const assetMsg = ref('')
const previewAsset = ref<any | null>(null)
const previewHtml = ref('')
const previewBusy = ref(false)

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
  if (c === 'erp') return 'ERP'
  if (c === 'wms') return 'WMS'
  if (c === 'ai-service') return 'AI 客服'
  if (c === 'o2o') return '外卖'
  if (c === 'crm') return 'CRM'
  return c || '综合'
}

function assetKindLabel(k?: string) {
  if (k === 'API_DOC') return '接口文档'
  if (k === 'FRAMEWORK') return '基础框架'
  if (k === 'FRONTEND') return '前端'
  if (k === 'BACKEND') return '后端'
  if (k === 'DATABASE') return '数据库'
  return k || '物料'
}

function typeLabel(t?: string) {
  if (t === 'PROBLEM') return '刷题'
  if (t === 'LESSON') return '阅读'
  if (t === 'GUIDE') return '复盘'
  return t || '任务'
}

function stageDoneCount(stage: CampStage) {
  return (stage?.tasks || []).filter((t) => t.done).length
}

function stagePercent(stage: CampStage) {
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

function taskHref(t: CampTask) {
  if (t.taskType === 'PROBLEM' && t.problemAvailable && t.problemSlug) return problemTo(t.problemSlug)
  if (t.taskType === 'LESSON' && t.courseSlug && t.lessonSlug) return lessonTo(t.courseSlug, t.lessonSlug)
  if (t.taskType === 'GUIDE') return '/community'
  return null
}

async function loadAssets(slug: string) {
  assetsLoading.value = true
  assetMsg.value = ''
  try {
    const { data } = await http.get(`/camps/${encodeURIComponent(slug)}/assets`)
    assets.value = Array.isArray(data) ? data : []
    selectedAssetIds.value = selectedAssetIds.value.filter((id) =>
      assets.value.some((a) => a.id === id),
    )
  } catch {
    assets.value = []
  } finally {
    assetsLoading.value = false
  }
}

function selectAllAssets() {
  selectedAssetIds.value = assets.value.map((a) => a.id)
}

async function claimSelected() {
  if (!auth.token || !camp.value?.slug || !selectedAssetIds.value.length) return
  assetBusy.value = true
  assetMsg.value = ''
  error.value = ''
  try {
    const { data } = await http.post(
      `/camps/${encodeURIComponent(camp.value.slug)}/assets/claim`,
      { assetIds: selectedAssetIds.value },
    )
    assets.value = Array.isArray(data) ? data : []
    assetMsg.value = `已获取 ${selectedAssetIds.value.length} 项物料`
    selectedAssetIds.value = []
  } catch (e: any) {
    error.value = e?.message || '获取失败'
  } finally {
    assetBusy.value = false
  }
}

async function downloadAsset(a: { id: number; filename?: string; title?: string }) {
  if (!auth.token || !camp.value?.slug || !a?.id) return
  assetBusy.value = true
  assetMsg.value = ''
  error.value = ''
  try {
    const resp = await http.get(
      `/camps/${encodeURIComponent(camp.value.slug)}/assets/${a.id}/download`,
      { responseType: 'blob' },
    )
    const blob = resp.data instanceof Blob
      ? resp.data
      : new Blob([String(resp.data ?? '')], { type: 'text/markdown;charset=utf-8' })
    await assertNotJsonError(blob)
    const url = URL.createObjectURL(blob)
    const link = document.createElement('a')
    link.href = url
    link.download = a.filename || `${a.title || 'asset'}.md`
    link.click()
    URL.revokeObjectURL(url)
    await loadAssets(camp.value.slug)
    assetMsg.value = `已下载「${a.title || a.filename || '物料'}」`
  } catch (e: any) {
    error.value = e?.message || '下载失败'
  } finally {
    assetBusy.value = false
  }
}

async function assertNotJsonError(blob: Blob) {
  if (!blob.type.includes('application/json')) return
  let body: any = null
  try { body = JSON.parse(await blob.text()) } catch { return }
  if (body && typeof body.code === 'number' && body.code !== 0) {
    throw new Error(body.message || '请求失败')
  }
}

async function openPreview(a: { id: number }) {
  if (!camp.value?.slug || !a?.id) return
  previewBusy.value = true
  error.value = ''
  try {
    const { data } = await http.get(
      `/camps/${encodeURIComponent(camp.value.slug)}/assets/${a.id}/content`,
    )
    previewAsset.value = data
    previewHtml.value = renderMarkdown(String(data?.contentMd ?? ''))
  } catch (e: any) {
    error.value = e?.message || '预览失败'
  } finally {
    previewBusy.value = false
  }
}

function closePreview() {
  previewAsset.value = null
  previewHtml.value = ''
}

async function downloadBundle() {
  if (!auth.token || !camp.value?.slug || !selectedAssetIds.value.length) return
  assetBusy.value = true
  assetMsg.value = ''
  error.value = ''
  const count = selectedAssetIds.value.length
  try {
    const resp = await http.get(`/camps/${encodeURIComponent(camp.value.slug)}/assets/bundle`, {
      params: { ids: selectedAssetIds.value.join(',') },
      responseType: 'blob',
    })
    const blob = resp.data instanceof Blob
      ? resp.data
      : new Blob([resp.data], { type: 'application/zip' })
    await assertNotJsonError(blob)
    const url = URL.createObjectURL(blob)
    const link = document.createElement('a')
    link.href = url
    link.download = `${camp.value.slug}-scaffold.zip`
    link.click()
    URL.revokeObjectURL(url)
    await loadAssets(camp.value.slug)
    assetMsg.value = `已打包 ${count} 项物料为可运行脚手架，解压后按 README 启动`
  } catch (e: any) {
    error.value = e?.message || '打包失败'
  } finally {
    assetBusy.value = false
  }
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
    await loadAssets(slug)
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

.assets { padding: 16px 18px; margin-bottom: 18px; }
.section-head {
  display: flex;
  align-items: center;
  justify-content: space-between;
  gap: 10px;
  margin-bottom: 6px;
}
.section-head h2 {
  margin: 0;
  font-size: 16px;
  font-weight: 650;
}
.asset-tip { margin: 0 0 12px; font-size: 13px; line-height: 1.55; }
.asset-list { display: grid; gap: 8px; margin-bottom: 12px; }
.asset-item {
  display: grid;
  grid-template-columns: auto 1fr auto;
  gap: 10px;
  align-items: start;
  padding: 10px 12px;
  border: 1px solid var(--line);
  border-radius: 10px;
  background: var(--surface-soft);
  cursor: pointer;
}
.asset-item.claimed {
  border-color: color-mix(in srgb, var(--ok) 28%, var(--line));
}
.asset-top {
  display: flex;
  flex-wrap: wrap;
  gap: 6px;
  align-items: center;
  margin-bottom: 4px;
}
.asset-sum {
  margin: 0;
  font-size: 12.5px;
  color: var(--muted);
  line-height: 1.5;
}
.asset-acts {
  display: flex;
  flex-wrap: wrap;
  gap: 8px;
  align-items: center;
}
.btn.sm { font-size: 12.5px; padding: 4px 10px; }
.notice {
  margin: 10px 0 0;
  font-size: 13px;
}
.notice--ok { color: var(--ok); }
.tag.plain {
  font-size: 11.5px;
  color: var(--muted);
  border: 1px solid var(--line);
  border-radius: 999px;
  padding: 2px 8px;
}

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
/* 任务说明内的 Markdown 标题/列表沿用弹窗排版，但整体字号跟随 .guide */
.guide.md-body :deep(h1) { font-size: 15px; margin: 4px 0 8px; }
.guide.md-body :deep(h2) { font-size: 14px; margin: 12px 0 6px; }
.guide.md-body :deep(h3) { font-size: 13px; margin: 10px 0 4px; }
.guide.md-body :deep(h4) { font-size: 13px; margin: 8px 0 4px; }
.guide.md-body :deep(.md-code) { max-height: 260px; overflow: auto; }
.acts { display: flex; flex-wrap: wrap; gap: 8px; align-items: center; }
.hint { font-size: 12.5px; color: var(--faint); }
.row { display: flex; align-items: center; justify-content: space-between; gap: 12px; }

.asset-ops { display: flex; gap: 6px; flex-wrap: wrap; justify-content: flex-end; }

.modal-mask {
  position: fixed;
  inset: 0;
  z-index: 80;
  display: flex;
  align-items: center;
  justify-content: center;
  padding: 20px;
  background: color-mix(in srgb, #0b1020 45%, transparent);
  backdrop-filter: blur(2px);
}
.modal {
  width: min(860px, 100%);
  max-height: 86vh;
  display: flex;
  flex-direction: column;
  padding: 16px 18px;
}
.modal-sum { margin: 0 0 10px; font-size: 13px; }
.modal-acts { margin-top: 12px; }
.md-body {
  overflow: auto;
  min-height: 0;
  font-size: 13.5px;
  line-height: 1.7;
  color: var(--ink2);
  padding-right: 4px;
}
.md-body :deep(h1) { font-size: 18px; margin: 4px 0 10px; color: var(--ink); }
.md-body :deep(h2) { font-size: 15.5px; margin: 18px 0 8px; color: var(--ink); }
.md-body :deep(h3) { font-size: 14px; margin: 14px 0 6px; color: var(--ink); }
.md-body :deep(h4) { font-size: 13.5px; margin: 12px 0 6px; color: var(--ink); }
.md-body :deep(p) { margin: 6px 0; }
.md-body :deep(ul), .md-body :deep(ol) { margin: 6px 0; padding-left: 22px; }
.md-body :deep(li) { margin: 3px 0; }
.md-body :deep(hr) { border: none; border-top: 1px solid var(--line); margin: 14px 0; }
.md-body :deep(blockquote) {
  margin: 8px 0;
  padding: 6px 12px;
  border-left: 3px solid color-mix(in srgb, var(--brand, #1677ff) 45%, var(--line));
  background: var(--surface-soft);
  border-radius: 0 8px 8px 0;
  color: var(--muted);
}
.md-body :deep(code) {
  font-family: ui-monospace, SFMono-Regular, Consolas, monospace;
  font-size: 12.5px;
  background: var(--surface-soft);
  border: 1px solid var(--line-soft);
  border-radius: 5px;
  padding: 1px 5px;
}
.md-body :deep(.md-code) {
  margin: 8px 0;
  padding: 10px 12px;
  overflow: auto;
  background: var(--surface-soft);
  border: 1px solid var(--line);
  border-radius: 8px;
}
.md-body :deep(.md-code code) {
  background: none;
  border: none;
  padding: 0;
  font-size: 12.5px;
  line-height: 1.6;
  white-space: pre;
}
.md-body :deep(.md-table-wrap) { overflow-x: auto; margin: 8px 0; }
.md-body :deep(.md-table) { border-collapse: collapse; width: 100%; font-size: 12.5px; }
.md-body :deep(.md-table th), .md-body :deep(.md-table td) {
  border: 1px solid var(--line);
  padding: 5px 10px;
  text-align: left;
}
.md-body :deep(.md-table th) { background: var(--surface-soft); color: var(--ink); font-weight: 600; }
.md-body :deep(a) { color: var(--brand, #1677ff); }

@media (max-width: 680px) {
  .prow { grid-template-columns: repeat(2, minmax(0, 1fr)); }
  .modal { max-height: 92vh; }
}
</style>
