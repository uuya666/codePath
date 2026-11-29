<template>
  <div class="learn-layout">
    <aside class="sidebar" :class="{ open: drawerOpen }">
      <RouterLink class="back" to="/learn">
        <AppIcon name="arrow-left" :size="13" />
        全部课程
      </RouterLink>
      <h2 class="course">{{ lesson?.courseTitle || '课程目录' }}</h2>

      <div v-if="catalogError" class="notice notice--err catalog-err">
        <div class="row">
          <span>{{ catalogError }}</span>
          <button class="linkish" @click="reload">重试</button>
        </div>
      </div>
      <template v-else>
        <div v-for="ch in lesson?.catalog || []" :key="ch.id" class="grp">
          <div class="grp-t">{{ ch.title }}</div>
          <RouterLink
            v-for="item in ch.lessons"
            :key="item.id"
            class="nav-item lesson-item"
            :class="{ current: item.current, done: item.completed }"
            :to="`/learn/${courseSlug}/${item.slug}`"
            @click="drawerOpen = false"
          >{{ item.title }}</RouterLink>
        </div>
      </template>
    </aside>

    <section class="reader-body">
      <button class="btn ghost sm drawer-toggle" type="button" @click="drawerOpen = !drawerOpen">目录</button>

      <p v-if="loading" class="empty">正文加载中…</p>
      <div v-else-if="notFound" class="panel not-found">
        <h1>章节不存在</h1>
        <p class="sub">课程或章节链接可能无效，或尚未发布。</p>
        <RouterLink class="btn ghost" to="/learn">返回学习站</RouterLink>
      </div>
      <div v-else-if="error" class="notice notice--err">
        <div class="row">
          <span>{{ error }}</span>
          <button class="btn ghost sm" @click="reload">重试</button>
        </div>
      </div>

      <template v-else-if="lesson">
        <header class="lesson-head">
          <div class="head-row">
            <span class="tag">{{ lesson.courseSlug }} · v{{ lesson.contentVersion }}</span>
            <button class="linkish" type="button" @click="copyLink">
              {{ linkCopied ? '已复制链接' : '复制本页链接' }}
            </button>
          </div>
          <h1>{{ lesson.title }}</h1>
          <p class="meta">{{ lesson.courseSummary }}</p>
          <p class="src">
            参考资料：
            <a :href="lesson.sourceUrl" target="_blank" rel="noopener noreferrer" @click="warnExternal">官方 / 已核验来源</a>
            <span class="dot" aria-hidden="true">·</span>{{ lesson.licenseInfo }}
          </p>
        </header>

        <div class="prose">
          <template v-for="block in lesson.blocks" :key="block.id">
            <p v-if="block.blockType === 'PARAGRAPH'" class="para">{{ block.bodyMd }}</p>
            <div v-else-if="block.blockType === 'TIP'" class="tip">
              <strong>{{ block.title || '提示' }}</strong>
              <div>{{ block.bodyMd }}</div>
            </div>
            <div v-else-if="block.blockType === 'CODE'" class="code-block">
              <header>
                <span>{{ block.language || 'code' }} · {{ block.title || '实例' }}</span>
                <button class="linkish" type="button" @click="copyCode(block.id, block.bodyMd || '')">
                  {{ copiedBlockId === block.id ? '已复制' : '复制' }}
                </button>
              </header>
              <pre><code>{{ block.bodyMd }}</code></pre>
            </div>
            <div v-else-if="block.blockType === 'TABLE'" v-html="simpleTable(block.bodyMd || '')" />
            <p v-else-if="block.blockType === 'LINK'">
              <a :href="block.externalUrl" target="_blank" rel="noopener noreferrer" @click="warnExternal">{{ block.title || block.bodyMd }}</a>
              <span class="muted"> （将离开本站）</span>
            </p>
          </template>
        </div>

        <section class="assist">
          <div class="section-head">
            <h2>目录内问答</h2>
            <span class="muted">只检索已发布课程资料，缺资料时会提示「资料未覆盖」</span>
          </div>
          <div class="ask-box">
            <textarea
              class="textarea"
              v-model="question"
              rows="3"
              placeholder="针对本节内容提问，例如：这段代码的边界条件是什么？"
            />
            <div class="ask-actions">
              <button class="btn" type="button" :disabled="asking || !question.trim()" @click="ask">
                {{ asking ? '检索中…' : '提问' }}
              </button>
              <span v-if="!auth.token" class="muted">登录后可用</span>
            </div>
            <p v-if="askError" class="err">{{ askError }}</p>
            <div v-if="askResult" class="ask-result">
              <div v-if="askResult.templateResult" class="degrade">模板降级结果 · 非实时模型推理</div>
              <p class="muted" style="margin:0 0 8px;font-size:12px">
                检索：{{ retrievalLabel(askResult.retrievalBackend) }}
              </p>
              <p class="answer" :class="{ uncovered: !askResult.covered }">{{ askResult.answer }}</p>
              <div v-if="askResult.citations?.length" class="cites">
                <div class="cite-label">引用来源</div>
                <blockquote v-for="(c, i) in askResult.citations" :key="i">
                  <strong>{{ c.lessonTitle }}</strong>
                  <span class="muted"> · v{{ c.contentVersion }}</span>
                  <p>{{ c.excerpt }}</p>
                </blockquote>
              </div>
            </div>
          </div>
        </section>

        <section class="assist notes">
          <div class="section-head">
            <h2>阅读笔记</h2>
            <span class="muted">仅自己可见</span>
          </div>
          <div class="ask-box">
            <textarea class="textarea" v-model="noteDraft" rows="3" placeholder="记下本节要点、疑问或代码片段…" />
            <div class="ask-actions">
              <button class="btn" type="button" :disabled="noteBusy || !noteDraft.trim()" @click="saveNote">
                {{ editingNoteId ? '更新笔记' : '保存笔记' }}
              </button>
              <button v-if="editingNoteId" class="btn ghost" type="button" @click="cancelEdit">取消编辑</button>
            </div>
            <p v-if="noteError" class="err">{{ noteError }}</p>
            <ul v-if="notes.length" class="note-list">
              <li v-for="n in notes" :key="n.id">
                <p>{{ n.bodyMd }}</p>
                <div class="note-meta">
                  <span class="muted">{{ n.updatedAt }}</span>
                  <button class="linkish" type="button" @click="editNote(n)">编辑</button>
                  <button class="linkish" type="button" @click="removeNote(n.id)">删除</button>
                </div>
              </li>
            </ul>
            <p v-else-if="auth.token && !noteBusy" class="muted">暂无笔记</p>
          </div>
        </section>

        <section v-if="lesson.relatedProblems?.length" class="related">
          <div class="section-head">
            <h2>关联题目</h2>
            <RouterLink class="more" to="/problems">
              全部题目
              <AppIcon name="arrow-right" :size="14" />
            </RouterLink>
          </div>
          <div class="related-grid">
            <RouterLink
              v-for="p in lesson.relatedProblems"
              :key="p.id"
              class="panel is-link rel"
              :to="`/problems/${p.slug}`"
            >
              <b>{{ p.title }}</b>
              <span class="mono">{{ p.slug }}</span>
            </RouterLink>
          </div>
        </section>

        <div class="pager">
          <RouterLink
            v-if="lesson.prevLessonSlug"
            class="btn ghost"
            :to="`/learn/${courseSlug}/${lesson.prevLessonSlug}`"
          >
            <AppIcon name="arrow-left" :size="13" />
            上一节
          </RouterLink>
          <RouterLink
            v-if="lesson.nextLessonSlug"
            class="btn ghost"
            :to="`/learn/${courseSlug}/${lesson.nextLessonSlug}`"
          >
            下一节
            <AppIcon name="arrow-right" :size="14" />
          </RouterLink>
          <button class="btn done-btn" type="button" :disabled="completing || lesson.completed" @click="markDone">
            {{ lesson.completed ? '本节已完成' : (completing ? '保存中…' : '完成本节') }}
          </button>
        </div>
      </template>
    </section>
  </div>
</template>

<script setup lang="ts">
import { computed, ref, watch } from 'vue'
import AppIcon from '../../components/AppIcon.vue'
import { useRoute } from 'vue-router'
import {
  askLesson,
  completeLesson,
  createLessonNote,
  deleteLessonNote,
  fetchLesson,
  fetchLessonNotes,
  updateLessonNote,
  type LessonAskResult,
  type LessonDetail,
  type LessonNote,
} from '../../api/content'
import { useAuthStore } from '../../stores/auth'

const route = useRoute()
const auth = useAuthStore()
const lesson = ref<LessonDetail | null>(null)
const loading = ref(false)
const notFound = ref(false)
const error = ref('')
const catalogError = ref('')
const completing = ref(false)
const drawerOpen = ref(false)

function isNotFoundError(e: any) {
  const status = e?.response?.status ?? e?.status
  if (status === 404) return true
  const msg = String(e?.message || '')
  return /不存在|未找到|not\s*found/i.test(msg)
}

const question = ref('')
const asking = ref(false)
const askError = ref('')
const askResult = ref<LessonAskResult | null>(null)

const notes = ref<LessonNote[]>([])
const noteDraft = ref('')
const editingNoteId = ref<number | null>(null)
const noteBusy = ref(false)
const noteError = ref('')

const courseSlug = computed(() => String(route.params.courseSlug))
const lessonSlug = computed(() => String(route.params.lessonSlug))

function warnExternal(e: Event) {
  if (!confirm('即将离开 CodePath，打开外部链接。是否继续？')) {
    e.preventDefault()
  }
}

function retrievalLabel(backend?: string) {
  if (!backend) return '关键词 LIKE'
  if (backend === 'elasticsearch' || backend === 'elasticsearch-hybrid') return 'Elasticsearch（关键词+knn）'
  if (backend.startsWith('vector:')) {
    const p = backend.slice('vector:'.length)
    return p === 'local_hash' ? '向量（本地哈希）' : `向量（${p}）`
  }
  if (backend === 'like') return '关键词 LIKE'
  return backend
}

const linkCopied = ref(false)
const copiedBlockId = ref<string | number | null>(null)

async function copyCode(id: string | number, text: string) {
  try {
    await navigator.clipboard.writeText(text)
    copiedBlockId.value = id
    window.setTimeout(() => {
      if (copiedBlockId.value === id) copiedBlockId.value = null
    }, 1600)
  } catch {
    error.value = '复制失败，请手动选择代码'
  }
}

async function copyLink() {
  try {
    await navigator.clipboard.writeText(window.location.href)
    linkCopied.value = true
    window.setTimeout(() => {
      linkCopied.value = false
    }, 1600)
  } catch {
    error.value = '复制链接失败'
  }
}

function simpleTable(md: string) {
  // 极简 markdown 表格；正式环境应使用消毒后的渲染器
  const lines = md.trim().split('\n').filter((l) => l.includes('|'))
  if (lines.length < 2) return `<p>${md}</p>`
  const rows = lines.filter((l) => !/^\|\s*-+/.test(l))
  const html = rows.map((row, idx) => {
    const cells = row.split('|').filter(Boolean).map((c) => c.trim())
    const tag = idx === 0 ? 'th' : 'td'
    return `<tr>${cells.map((c) => `<${tag}>${c}</${tag}>`).join('')}</tr>`
  }).join('')
  return `<table>${html}</table>`
}

async function reload() {
  loading.value = true
  error.value = ''
  notFound.value = false
  catalogError.value = ''
  lesson.value = null
  askResult.value = null
  askError.value = ''
  question.value = ''
  cancelEdit()
  try {
    const data = await fetchLesson(courseSlug.value, lessonSlug.value)
    if (!data) {
      notFound.value = true
      catalogError.value = '目录不可用'
      return
    }
    lesson.value = data
    await loadNotes()
  } catch (e: any) {
    if (isNotFoundError(e)) {
      notFound.value = true
      catalogError.value = '目录不可用'
    } else {
      error.value = e?.message || '正文加载失败'
      catalogError.value = '目录加载失败'
    }
  } finally {
    loading.value = false
  }
}

async function loadNotes() {
  notes.value = []
  noteError.value = ''
  if (!auth.token || !lesson.value) return
  try {
    notes.value = await fetchLessonNotes(lesson.value.id)
  } catch (e: any) {
    noteError.value = e?.message || '笔记加载失败'
  }
}

async function ask() {
  if (!auth.token) {
    askError.value = '请先登录'
    return
  }
  if (!lesson.value || !question.value.trim()) return
  asking.value = true
  askError.value = ''
  askResult.value = null
  try {
    askResult.value = await askLesson(lesson.value.id, question.value.trim())
  } catch (e: any) {
    askError.value = e?.message || '提问失败'
  } finally {
    asking.value = false
  }
}

async function saveNote() {
  if (!auth.token) {
    noteError.value = '请先登录'
    return
  }
  if (!lesson.value || !noteDraft.value.trim()) return
  noteBusy.value = true
  noteError.value = ''
  try {
    if (editingNoteId.value) {
      await updateLessonNote(editingNoteId.value, noteDraft.value.trim())
    } else {
      await createLessonNote(lesson.value.id, noteDraft.value.trim())
    }
    cancelEdit()
    await loadNotes()
  } catch (e: any) {
    noteError.value = e?.message || '保存失败'
  } finally {
    noteBusy.value = false
  }
}

function editNote(n: LessonNote) {
  editingNoteId.value = n.id
  noteDraft.value = n.bodyMd
}

function cancelEdit() {
  editingNoteId.value = null
  noteDraft.value = ''
}

async function removeNote(id: number) {
  if (!confirm('删除这条笔记？')) return
  noteBusy.value = true
  noteError.value = ''
  try {
    await deleteLessonNote(id)
    if (editingNoteId.value === id) cancelEdit()
    await loadNotes()
  } catch (e: any) {
    noteError.value = e?.message || '删除失败'
  } finally {
    noteBusy.value = false
  }
}

async function markDone() {
  if (!auth.token) {
    error.value = '请先登录后再标记完成'
    return
  }
  if (!lesson.value) return
  completing.value = true
  try {
    await completeLesson(lesson.value.id)
    await reload()
  } catch (e: any) {
    error.value = e?.message || '进度保存失败'
  } finally {
    completing.value = false
  }
}

watch(() => [courseSlug.value, lessonSlug.value], reload, { immediate: true })
watch(
  () => lesson.value?.title,
  (title) => {
    if (title) document.title = `${title} · CodePath`
  },
)
</script>

<style scoped>
.not-found {
  padding: 28px 24px;
  text-align: center;
  max-width: 420px;
  margin: 24px auto;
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

.back {
  display: inline-flex;
  align-items: center;
  gap: 4px;
  padding: 0 10px;
  margin-bottom: 14px;
  font-size: 12.5px;
  color: var(--muted);
}
.back:hover { color: var(--ink); }

.sidebar .course {
  margin: 0 0 12px;
  padding: 0 10px;
  font-size: 13px;
  font-weight: 650;
  letter-spacing: -0.1px;
  text-transform: none;
  color: var(--ink);
  line-height: 1.45;
}
.grp { margin-bottom: 14px; }
.grp-t {
  padding: 0 10px;
  margin: 0 0 4px;
  font-size: 11px;
  letter-spacing: 0.03em;
  color: var(--faint);
}
.catalog-err { margin: 0 10px; }

.lesson-head { margin-bottom: 26px; }
.lesson-head .head-row {
  display: flex;
  align-items: center;
  justify-content: space-between;
  gap: 12px;
  flex-wrap: wrap;
  margin-bottom: 8px;
}
.lesson-head h1 {
  margin: 12px 0 10px;
  font-size: 31px;
  line-height: 1.24;
  letter-spacing: -1px;
  font-weight: 700;
}
.lesson-head .meta {
  margin: 0 0 12px;
  max-width: 42em;
  font-size: 13.8px;
  line-height: 1.78;
  color: var(--muted);
}
.lesson-head .src {
  margin: 0;
  font-size: 12px;
  color: var(--faint);
}
.lesson-head .src a { color: var(--ink2); text-decoration: underline; text-decoration-color: var(--line); text-underline-offset: 2px; }
.lesson-head .src a:hover { color: var(--brand-ink); }
.lesson-head .src .dot { margin: 0 6px; }

.para { white-space: pre-wrap; }

.pager .done-btn { margin-left: auto; }
.related { margin-top: 34px; }
.related-grid { display: grid; grid-template-columns: repeat(2, minmax(0, 1fr)); gap: 10px; }

.assist { margin-top: 34px; }
.assist .section-head {
  display: flex;
  align-items: baseline;
  gap: 12px;
  flex-wrap: wrap;
  margin-bottom: 12px;
}
.assist .section-head h2 {
  margin: 0;
  font-size: 1.05rem;
  font-family: var(--font-serif, Georgia, serif);
}
.ask-box {
  border: 1px solid var(--line);
  border-radius: 12px;
  padding: 14px;
  background: var(--panel, #fff);
}
.ask-box .textarea {
  width: 100%;
  box-sizing: border-box;
  resize: vertical;
  min-height: 72px;
}
.ask-actions {
  display: flex;
  align-items: center;
  gap: 10px;
  margin-top: 10px;
}
.ask-result { margin-top: 14px; }
.ask-result .degrade {
  margin-bottom: 8px;
  padding: 8px 10px;
  border-radius: 8px;
  background: var(--warn-soft-bg);
  border: 1px solid #e0c48a;
  color: #5c4518;
  font-size: 12.5px;
}
.ask-result .answer {
  margin: 0;
  white-space: pre-wrap;
  line-height: 1.7;
}
.ask-result .answer.uncovered { color: #8a5a00; }
.cites { margin-top: 12px; }
.cite-label {
  font-size: 12px;
  color: var(--muted);
  margin-bottom: 6px;
}
.cites blockquote {
  margin: 0 0 8px;
  padding: 10px 12px;
  border-left: 3px solid var(--brand, #0f6a6a);
  background: rgba(15, 106, 106, 0.04);
  border-radius: 0 8px 8px 0;
}
.cites blockquote p {
  margin: 6px 0 0;
  font-size: 13px;
  color: var(--ink2, #334);
  white-space: pre-wrap;
}
.note-list {
  list-style: none;
  margin: 14px 0 0;
  padding: 0;
  display: grid;
  gap: 10px;
}
.note-list li {
  padding: 10px 12px;
  border: 1px solid var(--line);
  border-radius: 10px;
}
.note-list li p {
  margin: 0;
  white-space: pre-wrap;
  line-height: 1.6;
}
.note-meta {
  display: flex;
  gap: 10px;
  align-items: center;
  margin-top: 8px;
  font-size: 12px;
}
.err { color: #b42318; margin: 8px 0 0; }
.rel { padding: 12px 14px; }
.rel b {
  display: block;
  font-size: 13.5px;
  font-weight: 600;
  color: var(--ink);
  overflow: hidden;
  text-overflow: ellipsis;
  white-space: nowrap;
}
.rel span { font-size: 11.5px; color: var(--muted); }

@media (max-width: 900px) {
  .back { margin-bottom: 10px; }
  .lesson-head h1 { font-size: 26px; letter-spacing: -0.8px; }
}
@media (max-width: 680px) {
  .related-grid { grid-template-columns: minmax(0, 1fr); }
  .lesson-head h1 { font-size: 23px; }
}
</style>
