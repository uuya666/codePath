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
      <nav v-else class="catalog-menu" aria-label="课程目录">
        <div v-for="ch in lesson?.catalog || []" :key="ch.id" class="grp">
          <div class="grp-t">{{ ch.title }}</div>
          <RouterLink
            v-for="item in ch.lessons"
            :key="item.id"
            class="nav-item lesson-item"
            :class="{ current: item.current, done: item.completed }"
            :to="`/learn/${courseSlug}/${item.slug}`"
            :aria-current="item.current ? 'page' : undefined"
            @click="drawerOpen = false"
          >{{ item.title }}</RouterLink>
        </div>
      </nav>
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
        <nav class="crumb" aria-label="位置">
          <RouterLink to="/learn" class="crumb-link">学习站</RouterLink>
          <span class="crumb-sep" aria-hidden="true">/</span>
          <span class="crumb-cur">{{ lesson.courseTitle }}</span>
          <RouterLink
            v-if="lesson.nextLessonSlug"
            class="crumb-next"
            :to="`/learn/${courseSlug}/${lesson.nextLessonSlug}`"
          >
            {{ nextLessonTitle || '下一节' }}
            <AppIcon name="arrow-right" :size="14" />
          </RouterLink>
        </nav>

        <header class="lesson-head">
          <div class="head-tools">
            <button
              class="tool-btn"
              type="button"
              title="阅读笔记"
              aria-label="打开阅读笔记"
              @click="openPanel('notes')"
            >
              <AppIcon name="notebook" :size="16" />
            </button>
            <button
              class="tool-btn"
              type="button"
              title="目录内问答"
              aria-label="打开目录内问答"
              @click="openPanel('ask')"
            >
              <AppIcon name="two-triangles" :size="16" />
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
              <pre><code v-html="highlightCode(block.bodyMd || '', block.language)" /></pre>
            </div>
            <figure v-else-if="block.blockType === 'FIGURE'" class="dg-fig">
              <p class="dg-fig__hint">图示较宽，可左右滑动查看</p>
              <div class="dg-fig__canvas" v-html="diagramSvg(block.bodyMd)" />
              <figcaption v-if="block.title">{{ block.title }}</figcaption>
            </figure>
            <div v-else-if="block.blockType === 'TABLE'" v-html="simpleTable(block.bodyMd || '')" />
            <p v-else-if="block.blockType === 'LINK'">
              <a :href="block.externalUrl" target="_blank" rel="noopener noreferrer" @click="warnExternal">{{ block.title || block.bodyMd }}</a>
              <span class="muted"> （将离开本站）</span>
            </p>
          </template>
        </div>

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
              <span>{{ p.slug }}</span>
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

        <Teleport to="body">
          <Transition name="cp-panel">
            <div v-if="activePanel" class="cp-modal" @click.self="closePanel">
              <div
                class="cp-dialog"
                role="dialog"
                aria-modal="true"
                :aria-label="activePanel === 'ask' ? '目录内问答' : '阅读笔记'"
              >
                <header class="cp-dialog-head">
                  <div class="cp-dialog-title">
                    <h2>
                      <AppIcon :name="activePanel === 'ask' ? 'two-triangles' : 'notebook'" :size="17" />
                      {{ activePanel === 'ask' ? '目录内问答' : '阅读笔记' }}
                    </h2>
                    <p class="muted">
                      {{ activePanel === 'ask'
                        ? '只检索已发布课程资料，缺资料时会提示「资料未覆盖」'
                        : '仅自己可见，随课程保存' }}
                    </p>
                  </div>
                  <button class="cp-close" type="button" aria-label="关闭窗口" @click="closePanel">
                    <AppIcon name="close" :size="16" />
                  </button>
                </header>

                <div class="cp-dialog-body">
                  <div v-if="activePanel === 'ask'" class="ask-box">
                    <textarea
                      ref="askInput"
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

                  <div v-else class="ask-box">
                    <textarea
                      ref="noteInput"
                      class="textarea"
                      v-model="noteDraft"
                      rows="3"
                      placeholder="记下本节要点、疑问或代码片段…"
                    />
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
                </div>
              </div>
            </div>
          </Transition>
        </Teleport>
      </template>
    </section>
  </div>
</template>

<script setup lang="ts">
import { computed, nextTick, onBeforeUnmount, onMounted, ref, watch } from 'vue'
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
import { diagramSvg } from '../../utils/lessonDiagrams'

const route = useRoute()
const auth = useAuthStore()
const lesson = ref<LessonDetail | null>(null)
const loading = ref(false)
const notFound = ref(false)
const error = ref('')
const catalogError = ref('')
const completing = ref(false)
const drawerOpen = ref(false)

type PanelKey = 'ask' | 'notes'
const activePanel = ref<PanelKey | null>(null)
const askInput = ref<HTMLTextAreaElement | null>(null)
const noteInput = ref<HTMLTextAreaElement | null>(null)

function openPanel(key: PanelKey) {
  activePanel.value = key
  nextTick(() => {
    const el = key === 'ask' ? askInput.value : noteInput.value
    el?.focus()
  })
}

function closePanel() {
  activePanel.value = null
}

function onWindowKeydown(e: KeyboardEvent) {
  if (e.key === 'Escape' && activePanel.value) closePanel()
}

watch(activePanel, (panel) => {
  document.body.style.overflow = panel ? 'hidden' : ''
})

onMounted(() => window.addEventListener('keydown', onWindowKeydown))
onBeforeUnmount(() => {
  window.removeEventListener('keydown', onWindowKeydown)
  document.body.style.overflow = ''
})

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

const nextLessonTitle = computed(() => {
  const next = lesson.value?.nextLessonSlug
  if (!next) return ''
  for (const chapter of lesson.value?.catalog || []) {
    const hit = chapter.lessons.find((l) => l.slug === next)
    if (hit) return hit.title
  }
  return ''
})

function escapeHtml(text: string) {
  return text.replace(/&/g, '&amp;').replace(/</g, '&lt;').replace(/>/g, '&gt;')
}

/**
 * 极简语法着色：只处理注释、字符串、关键字、数字四类 token。
 * 先转义再正则替换，输出仅含固定的 span 标签，不引入第三方高亮库。
 */
function highlightCode(code: string, lang?: string) {
  const escaped = escapeHtml(code)
  const key = (lang || '').toLowerCase()
  if (!['java', 'bash', 'shell', 'sh', 'sql', 'js', 'javascript', 'ts', 'typescript', 'python', 'py', 'yaml', 'yml', 'dockerfile', 'docker', 'json', 'html'].includes(key)) {
    return escaped
  }
  // 注释前缀按语言分组：SQL 双横线、井号类、HTML 注释、双斜杠类
  const hashComment = ['bash', 'shell', 'sh', 'python', 'py', 'yaml', 'yml', 'dockerfile', 'docker'].includes(key)
  const commentPattern =
    key === 'html'
      ? '<!--[\\s\\S]*?-->'
      : key === 'sql'
        ? '--[^\\n]*'
        : hashComment
          ? '#[^\\n]*'
          : '\\/\\/[^\\n]*'
  const keywordSource =
    'public|private|protected|class|interface|enum|static|final|void|new|return|if|else|for|while|do|switch|case|break|continue|try|catch|finally|throw|throws|extends|implements|this|super|import|package|abstract|synchronized|volatile|transient|instanceof|SELECT|FROM|WHERE|JOIN|GROUP|ORDER|BY|INSERT|UPDATE|DELETE|CREATE|TABLE|package|echo|java|jcmd|jmap|jar|def|elif|None|True|False|with|as|yield|lambda|and|or|not|in|is|pass|raise|except|from|global|nonlocal|assert|async|await|del' +
    // JS：声明与字面量关键字（小写，Java/Python 代码里同样成立，不影响可读性）
    '|const|let|function|typeof|export|default|of|undefined|null|true|false|delete' +
    // SQL：MySQL 常用关键字与类型（全大写，避免误伤其它语言的标识符）
    '|ALTER|DROP|UNION|ALL|DISTINCT|HAVING|LIMIT|OFFSET|NULL|LIKE|IN|BETWEEN|VALUES|SET|INTO|ON|AS|ASC|DESC|AND|OR|NOT|IS|EXISTS|CASE|WHEN|THEN|END|BEGIN|COMMIT|ROLLBACK|TRUNCATE|RENAME|MODIFY|COLUMN|INDEX|PRIMARY|UNIQUE|DEFAULT|AUTO_INCREMENT|ENGINE|CONSTRAINT|FOREIGN|REFERENCES|VIEW|TEMPORARY|REPLACE|IGNORE|EXPLAIN|SHOW|USE|DATABASE|GRANT|REVOKE|ANALYZE|KILL|ALGORITHM|LOCK|PARTITION|OVER|COALESCE|CURRENT_TIMESTAMP|INT|BIGINT|TINYINT|SMALLINT|VARCHAR|CHAR|TEXT|DECIMAL|DATETIME|TIMESTAMP|FLOAT|DOUBLE|BLOB|JSON'
  const re = new RegExp(
    `(${commentPattern})|("(?:[^"\\\\]|\\\\.)*"|'(?:[^'\\\\]|\\\\.)*')|\\b(${keywordSource})\\b|\\b(\\d+(?:\\.\\d+)?)\\b`,
    'g',
  )
  return escaped.replace(re, (match, comment, str, keyword, num) => {
    if (comment) return `<span class="tk-c">${comment}</span>`
    if (str) return `<span class="tk-s">${str}</span>`
    if (keyword) return `<span class="tk-k">${keyword}</span>`
    if (num) return `<span class="tk-n">${num}</span>`
    return match
  })
}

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

function simpleTable(md: string) {
  // 极简 markdown 表格；正式环境应使用消毒后的渲染器
  // 1) 兼容历史上被写成字面量 \n 的表格（V59 已修数据，这里兜底）
  const normalized = (md || '').replace(/\\r\\n|\\n/g, '\n').replace(/\r/g, '\n')
  const lines = normalized.split('\n').map((l) => l.trim()).filter(Boolean)
  const rowsRaw = lines.filter((l) => l.includes('|'))
  // 2) 表格后面的说明文字不能丢：单独渲染成一段
  const notes = lines.filter((l) => !l.includes('|'))
  if (rowsRaw.length < 2) {
    const fallback = [...rowsRaw, ...notes].join(' ')
    return `<p>${escapeHtml(fallback || normalized)}</p>`
  }
  const rows = rowsRaw.filter((l) => !/^\|\s*:?-+/.test(l))
  const html = rows
    .map((row, idx) => {
      const cells = row.split('|').map((c) => c.trim())
      if (cells[0] === '') cells.shift()
      if (cells[cells.length - 1] === '') cells.pop()
      const tag = idx === 0 ? 'th' : 'td'
      return `<tr>${cells.map((c) => `<${tag}>${escapeHtml(c)}</${tag}>`).join('')}</tr>`
    })
    .join('')
  const note = notes.length ? `<p class="tbl-note">${escapeHtml(notes.join(' '))}</p>` : ''
  return `<div class="table-wrap"><table>${html}</table></div>${note}`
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
  activePanel.value = null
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

/* —— 阅读窗口：表面色、边框、文字全部取主题令牌，浅色/深色都跟随全局配色 —— */
.reader-body {
  margin-top: 20px;
  padding: 22px 28px 34px;
  background: var(--panel);
  border: 1px solid var(--line);
  border-radius: 18px;
  box-shadow: var(--shadow-lg);
  color: var(--ink);
}

.crumb {
  display: flex;
  align-items: center;
  gap: 8px;
  flex-wrap: wrap;
  padding-bottom: 12px;
  margin-bottom: 16px;
  border-bottom: 1px solid var(--line);
  font-size: 12.5px;
  color: var(--muted);
}
.crumb-link { color: var(--muted); text-decoration: none; }
.crumb-link:hover { color: var(--brand-ink); }
.crumb-sep { color: var(--faint); }
.crumb-cur { color: var(--ink2); }
.crumb-next {
  margin-left: auto;
  display: inline-flex;
  align-items: center;
  gap: 4px;
  color: var(--brand-ink);
  font-weight: 600;
  text-decoration: none;
}
.crumb-next:hover { color: var(--brand); }

/* 按钮、正文链接、提示块直接用全局 .btn / .prose 样式，不再在课时页覆盖配色 */
.code-block :deep(.tk-k) { color: #e2a03f; }
.code-block :deep(.tk-s) { color: #9ecb8a; }
.code-block :deep(.tk-c) { color: #767e8b; font-style: italic; }
.code-block :deep(.tk-n) { color: #d7a6e6; }

.back {
  display: inline-flex;
  align-items: center;
  gap: 4px;
  padding: 0 12px;
  margin-bottom: 12px;
  font-size: 12.5px;
  color: var(--muted);
}
.back:hover { color: var(--ink); }

/* —— 目录菜单：课程名作菜单标题，章节名作分组标签，课时为整行菜单项 —— */
.sidebar .course {
  margin: 0 0 6px;
  padding: 0 12px;
  font-size: 16px;
  font-weight: 700;
  letter-spacing: -0.3px;
  text-transform: none;
  color: var(--ink);
  line-height: 1.45;
}
.catalog-menu {
  display: flex;
  flex-direction: column;
  padding: 6px 0 12px;
}
.grp { margin-top: 18px; }
.grp:first-child { margin-top: 14px; }
.grp-t {
  padding: 0 12px;
  margin: 0 0 7px;
  font-size: 11.5px;
  font-weight: 500;
  letter-spacing: 0.02em;
  color: var(--faint);
}
.catalog-menu .lesson-item {
  padding: 10px 12px;
  margin-bottom: 2px;
  border-radius: 10px;
  font-size: 14.5px;
  font-weight: 500;
  line-height: 1.5;
  color: var(--ink2);
}
.catalog-menu .lesson-item:hover {
  background: var(--line-soft);
  color: var(--ink);
}
.catalog-menu .lesson-item.current,
.catalog-menu .lesson-item.current:hover {
  background: var(--ink);
  color: var(--on-ink);
  font-weight: 600;
}
.catalog-menu .lesson-item:focus-visible {
  outline: 2px solid var(--brand);
  outline-offset: 2px;
}
.catalog-err { margin: 0 10px; }

.lesson-head { margin-bottom: 26px; }
.head-tools {
  display: flex;
  align-items: center;
  gap: 6px;
  margin-bottom: 2px;
}
.tool-btn {
  display: inline-flex;
  align-items: center;
  justify-content: center;
  width: 30px;
  height: 30px;
  padding: 0;
  border: 1px solid var(--line);
  border-radius: 9px;
  background: var(--panel);
  color: var(--ink2);
  cursor: pointer;
  transition: color 0.15s ease, border-color 0.15s ease, background 0.15s ease, transform 0.15s ease;
}
.tool-btn:hover {
  color: var(--brand-ink);
  border-color: var(--brand);
  background: var(--brand-soft);
}
.tool-btn:active { transform: scale(0.95); }
.tool-btn:focus-visible {
  outline: 2px solid var(--brand);
  outline-offset: 2px;
}
.lesson-head h1 {
  margin: 16px 0 10px;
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

/* 问答 / 笔记弹窗 */
.cp-modal {
  position: fixed;
  inset: 0;
  z-index: 200;
  display: flex;
  align-items: center;
  justify-content: center;
  padding: 24px;
  background: rgba(12, 15, 22, 0.45);
  backdrop-filter: blur(4px);
}
.cp-dialog {
  width: min(660px, 100%);
  max-height: min(82vh, 760px);
  display: flex;
  flex-direction: column;
  background: var(--panel);
  border: 1px solid var(--line);
  border-radius: 16px;
  box-shadow: var(--shadow-lg);
  color: var(--ink);
  overflow: hidden;
}
.cp-dialog-head {
  display: flex;
  align-items: flex-start;
  justify-content: space-between;
  gap: 16px;
  padding: 18px 20px 14px;
  border-bottom: 1px solid var(--line);
}
.cp-dialog-title { min-width: 0; }
.cp-dialog-title h2 {
  display: flex;
  align-items: center;
  gap: 8px;
  margin: 0 0 4px;
  font-size: 1.05rem;
  font-family: var(--font-serif, Georgia, serif);
}
/* 标题图标压成辅助色，不和 serif 标题抢注意力 */
.cp-dialog-title h2 :deep(.app-icon) { color: var(--muted); }
.cp-dialog-title .muted {
  margin: 0;
  font-size: 12px;
  line-height: 1.5;
  color: var(--muted);
}
.cp-close {
  flex: none;
  display: inline-flex;
  align-items: center;
  justify-content: center;
  width: 30px;
  height: 30px;
  padding: 0;
  border: 1px solid transparent;
  border-radius: 9px;
  background: transparent;
  color: var(--muted);
  cursor: pointer;
  transition: background 0.15s ease, color 0.15s ease;
}
.cp-close:hover {
  background: var(--ghost-hover);
  color: var(--ink);
}
.cp-close:focus-visible {
  outline: 2px solid var(--brand);
  outline-offset: 2px;
}
.cp-dialog-body {
  padding: 16px 20px 20px;
  overflow-y: auto;
}
.cp-dialog-body .ask-box { border: none; padding: 0; background: transparent; }
.cp-dialog .textarea:focus,
.reader-body .textarea:focus {
  border-color: var(--focus-border);
  box-shadow: 0 0 0 3px var(--focus-ring);
}
.cp-dialog .note-list li { border-color: var(--line); }
.cp-dialog .note-list li p { color: var(--ink2); }
.cp-dialog .cites blockquote {
  background: var(--brand-soft);
  border-left-color: var(--brand);
}
.cp-dialog .cites blockquote p { color: var(--ink2); }
.cp-dialog .degrade {
  background: var(--warn-soft-bg);
  border-color: var(--warn);
  color: var(--warn);
}
.cp-dialog .answer { color: var(--ink2); }
.cp-dialog .answer.uncovered { color: var(--warn); }
.cp-dialog .err { color: var(--danger); }

.cp-panel-enter-active,
.cp-panel-leave-active { transition: opacity 0.18s ease; }
.cp-panel-enter-from,
.cp-panel-leave-to { opacity: 0; }
.cp-panel-enter-active .cp-dialog,
.cp-panel-leave-active .cp-dialog { transition: transform 0.18s ease; }
.cp-panel-enter-from .cp-dialog { transform: translateY(8px) scale(0.985); }
.ask-box {
  border: 1px solid var(--line);
  border-radius: 12px;
  padding: 14px;
  background: var(--panel);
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
  border: 1px solid var(--warn);
  color: var(--warn);
  font-size: 12.5px;
}
.ask-result .answer {
  margin: 0;
  white-space: pre-wrap;
  line-height: 1.7;
}
.ask-result .answer.uncovered { color: var(--warn); }
.cites { margin-top: 12px; }
.cite-label {
  font-size: 12px;
  color: var(--muted);
  margin-bottom: 6px;
}
.cites blockquote {
  margin: 0 0 8px;
  padding: 10px 12px;
  border-left: 3px solid var(--brand);
  background: var(--brand-soft);
  border-radius: 0 8px 8px 0;
}
.cites blockquote p {
  margin: 6px 0 0;
  font-size: 13px;
  color: var(--ink2);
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
.err { color: var(--danger); margin: 8px 0 0; }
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
  .reader-body { padding: 20px 20px 28px; }
}
@media (max-width: 680px) {
  .related-grid { grid-template-columns: minmax(0, 1fr); }
  .lesson-head h1 { font-size: 23px; }
  .reader-body { margin-top: 8px; padding: 16px 14px 24px; border-radius: 14px; }
  .crumb { font-size: 12px; }
  .cp-modal { padding: 12px; }
  .cp-dialog { max-height: 88vh; }
  .cp-dialog-head { padding: 16px 16px 12px; }
  .cp-dialog-body { padding: 14px 16px 16px; }
}

@media (prefers-reduced-motion: reduce) {
  .cp-panel-enter-active,
  .cp-panel-leave-active,
  .cp-panel-enter-active .cp-dialog,
  .cp-panel-leave-active .cp-dialog { transition: none; }
}
</style>
