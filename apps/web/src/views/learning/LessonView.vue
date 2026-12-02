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
            v-if="fromCamp"
            class="crumb-next"
            :to="`/camps/${fromCamp}`"
          >
            返回集训营
            <AppIcon name="arrow-left" :size="14" />
          </RouterLink>
          <RouterLink
            v-else-if="lesson.nextLessonSlug"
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
              :aria-label="activePanel === 'notes' ? '关闭阅读笔记' : '打开阅读笔记'"
              :aria-pressed="activePanel === 'notes'"
              :class="{ on: activePanel === 'notes' }"
              @click="togglePanel('notes')"
            >
              <AppIcon name="notebook" :size="16" />
            </button>
            <button
              class="tool-btn"
              type="button"
              title="目录内问答"
              :aria-label="activePanel === 'ask' ? '关闭目录内问答' : '打开目录内问答'"
              :aria-pressed="activePanel === 'ask'"
              :class="{ on: activePanel === 'ask' }"
              @click="togglePanel('ask')"
            >
              <AppIcon name="star6" :size="16" />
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
            <section
              v-if="activePanel"
              class="cp-window"
              :class="{ 'is-dragging': panelDragging, 'is-resizing': panelResizing }"
              :style="panelStyle"
              role="dialog"
              aria-modal="false"
              :aria-label="activePanel === 'ask' ? '目录内问答' : '阅读笔记'"
              tabindex="-1"
            >
              <header class="cp-window__head" @pointerdown="onDragStart">
                <div class="cp-window__title">
                  <AppIcon :name="activePanel === 'ask' ? 'star6' : 'notebook'" :size="14" />
                  {{ activePanel === 'ask' ? '目录问答' : '阅读笔记' }}
                </div>
                <div class="cp-window__actions" @pointerdown.stop>
                  <button
                    class="cp-win-btn"
                    type="button"
                    aria-label="关闭窗口"
                    title="关闭"
                    @click.stop="closePanel"
                  >
                    <AppIcon name="close" :size="15" />
                  </button>
                </div>
              </header>

              <div class="cp-window__body">
                <template v-if="activePanel === 'ask'">
                  <div v-if="!askResult && !askError && !asking" class="cp-empty">
                    <div class="cp-empty__icon" aria-hidden="true">
                      <AppIcon name="star6" :size="28" :stroke="1.6" />
                    </div>
                    <h2>想了解本节哪一点？</h2>
                  </div>
                  <div v-else class="cp-thread">
                    <div v-if="lastAsked && (askResult || asking || askError)" class="cp-bubble cp-bubble--user">
                      {{ lastAsked }}
                    </div>
                    <div v-if="asking" class="cp-bubble cp-bubble--ai is-pending">
                      <span class="cp-dots" aria-hidden="true"><i /><i /><i /></span>
                      正在检索本节资料…
                    </div>
                    <div v-else-if="askError" class="cp-bubble cp-bubble--ai is-err">{{ askError }}</div>
                    <div v-else-if="askResult" class="cp-bubble cp-bubble--ai">
                      <div v-if="askResult.templateResult" class="degrade">模板降级结果 · 非实时模型推理</div>
                      <p class="cp-meta">检索：{{ retrievalLabel(askResult.retrievalBackend) }}</p>
                      <p class="answer" :class="{ uncovered: !askResult.covered }">{{ askResult.answer }}</p>
                      <div v-if="askResult.citations?.length" class="cites">
                        <div class="cite-label">引用来源</div>
                        <blockquote v-for="(c, i) in askResult.citations" :key="i">
                          <strong>{{ c.lessonTitle }}</strong>
                          <span class="muted"> · {{ c.contentVersion }}</span>
                          <p>{{ c.excerpt }}</p>
                        </blockquote>
                      </div>
                    </div>
                  </div>
                </template>

                <template v-else>
                  <div v-if="!notes.length && auth.token && !noteBusy" class="cp-empty">
                    <div class="cp-empty__icon" aria-hidden="true">
                      <AppIcon name="notebook" :size="26" />
                    </div>
                    <h2>记下这一节</h2>
                    <p>仅自己可见，随课程保存</p>
                  </div>
                  <div v-else-if="!auth.token" class="cp-empty">
                    <div class="cp-empty__icon" aria-hidden="true">
                      <AppIcon name="notebook" :size="26" />
                    </div>
                    <h2>登录后保存笔记</h2>
                    <p>笔记只属于你，不会公开</p>
                  </div>
                  <ul v-else class="note-list">
                    <li v-for="n in notes" :key="n.id">
                      <p>{{ n.bodyMd }}</p>
                      <div class="note-meta">
                        <span class="muted">{{ n.updatedAt }}</span>
                        <button class="linkish" type="button" @click="editNote(n)">编辑</button>
                        <button class="linkish" type="button" @click="removeNote(n.id)">删除</button>
                      </div>
                    </li>
                  </ul>
                  <p v-if="noteError" class="err">{{ noteError }}</p>
                </template>
              </div>

              <footer class="cp-window__foot">
                <div class="cp-composer">
                  <textarea
                    v-if="activePanel === 'ask'"
                    ref="askInput"
                    class="cp-composer__input"
                    v-model="question"
                    rows="2"
                    placeholder="随便问…"
                    @keydown="onAskKeydown"
                  />
                  <textarea
                    v-else
                    ref="noteInput"
                    class="cp-composer__input"
                    v-model="noteDraft"
                    rows="2"
                    placeholder="记下这一节…"
                    @keydown="onNoteKeydown"
                  />
                  <div class="cp-composer__bar">
                    <div class="cp-composer__left">
                      <!-- 问答面板不放这枚 chip：「仅检索本节资料」是固定行为，不是可选项，占位只会挤掉输入区 -->
                      <span v-if="activePanel !== 'ask'" class="cp-chip">
                        <AppIcon name="plus" :size="13" />
                        {{ editingNoteId ? '编辑中' : '新建笔记' }}
                      </span>
                      <button
                        v-if="activePanel === 'notes' && editingNoteId"
                        class="cp-chip ghost"
                        type="button"
                        @click="cancelEdit"
                      >取消</button>
                      <span v-if="!auth.token" class="cp-hint">登录后可用</span>
                    </div>
                    <div class="cp-composer__right">
                      <span class="cp-model">{{ modelLabel }}</span>
                      <button
                        v-if="activePanel === 'ask'"
                        class="cp-send"
                        type="button"
                        :disabled="asking || !question.trim()"
                        :aria-label="asking ? '检索中' : '发送提问'"
                        @click="ask"
                      >
                        <AppIcon name="send" :size="15" :stroke="2.4" />
                      </button>
                      <button
                        v-else
                        class="cp-send"
                        type="button"
                        :disabled="noteBusy || !noteDraft.trim()"
                        :aria-label="editingNoteId ? '更新笔记' : '保存笔记'"
                        @click="saveNote"
                      >
                        <AppIcon name="send" :size="15" :stroke="2.4" />
                      </button>
                    </div>
                  </div>
                </div>
              </footer>

              <div
                v-for="edge in panelEdges"
                :key="edge"
                class="cp-edge"
                :class="`cp-edge--${edge}`"
                aria-hidden="true"
                @pointerdown="onResizeStart(edge, $event)"
              />
            </section>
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
import { useSettingsStore } from '../../stores/settings'

const route = useRoute()
const auth = useAuthStore()
const settings = useSettingsStore()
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

const PANEL_MIN_W = 340
const PANEL_MIN_H = 280
const PANEL_DEFAULT_W = 560
const PANEL_DEFAULT_H = 620

const panelX = ref(0)
const panelY = ref(0)
const panelW = ref(PANEL_DEFAULT_W)
const panelH = ref(PANEL_DEFAULT_H)
const panelDragging = ref(false)
const panelResizing = ref(false)
const panelPlaced = ref(false)

const panelStyle = computed(() => ({
  left: `${panelX.value}px`,
  top: `${panelY.value}px`,
  width: `${panelW.value}px`,
  height: `${panelH.value}px`,
}))

const modelLabel = computed(() => {
  if (settings.ai?.usable && settings.ai.model) return settings.ai.model
  if (settings.ai?.model) return `${settings.ai.model} · 模板`
  return '模板降级'
})

function clampPanel() {
  const maxW = Math.max(PANEL_MIN_W, window.innerWidth - 16)
  const maxH = Math.max(PANEL_MIN_H, window.innerHeight - 16)
  panelW.value = Math.min(Math.max(panelW.value, PANEL_MIN_W), maxW)
  panelH.value = Math.min(Math.max(panelH.value, PANEL_MIN_H), maxH)
  const w = panelW.value
  const h = panelH.value
  panelX.value = Math.min(Math.max(8, panelX.value), Math.max(8, window.innerWidth - w - 8))
  panelY.value = Math.min(Math.max(8, panelY.value), Math.max(8, window.innerHeight - h - 8))
}

function placePanelDefault() {
  const w = Math.min(PANEL_DEFAULT_W, window.innerWidth - 24)
  const h = Math.min(PANEL_DEFAULT_H, window.innerHeight - 24)
  panelW.value = w
  panelH.value = h
  panelX.value = Math.max(8, Math.round(window.innerWidth - w - 24))
  panelY.value = Math.max(8, Math.round(window.innerHeight - h - 24))
  panelPlaced.value = true
  clampPanel()
}

function openPanel(key: PanelKey) {
  const wasClosed = !activePanel.value
  activePanel.value = key
  if (wasClosed || !panelPlaced.value) placePanelDefault()
  if (auth.token && !settings.ai) {
    void settings.loadAiModel().catch(() => undefined)
  }
  nextTick(() => {
    const el = key === 'ask' ? askInput.value : noteInput.value
    el?.focus()
  })
}

function togglePanel(key: PanelKey) {
  if (activePanel.value === key) {
    closePanel()
    return
  }
  openPanel(key)
}

function closePanel() {
  activePanel.value = null
  panelDragging.value = false
  panelResizing.value = false
}

function onDragStart(e: PointerEvent) {
  if (e.button !== 0) return
  const target = e.target as HTMLElement | null
  if (target?.closest('button, a, input, textarea')) return
  e.preventDefault()
  const startX = e.clientX
  const startY = e.clientY
  const originX = panelX.value
  const originY = panelY.value
  panelDragging.value = true
  const onMove = (ev: PointerEvent) => {
    panelX.value = originX + (ev.clientX - startX)
    panelY.value = originY + (ev.clientY - startY)
    clampPanel()
  }
  const onUp = () => {
    panelDragging.value = false
    window.removeEventListener('pointermove', onMove)
    window.removeEventListener('pointerup', onUp)
  }
  window.addEventListener('pointermove', onMove)
  window.addEventListener('pointerup', onUp)
}

type PanelEdge = 'n' | 's' | 'e' | 'w' | 'ne' | 'nw' | 'se' | 'sw'
const panelEdges: PanelEdge[] = ['n', 's', 'e', 'w', 'ne', 'nw', 'se', 'sw']

function onResizeStart(edge: PanelEdge, e: PointerEvent) {
  if (e.button !== 0) return
  e.preventDefault()
  e.stopPropagation()
  const startX = e.clientX
  const startY = e.clientY
  const originX = panelX.value
  const originY = panelY.value
  const originW = panelW.value
  const originH = panelH.value
  const moveX = edge.includes('e') || edge.includes('w')
  const moveY = edge.includes('n') || edge.includes('s')
  panelResizing.value = true
  const onMove = (ev: PointerEvent) => {
    const dx = ev.clientX - startX
    const dy = ev.clientY - startY
    let nextX = originX
    let nextY = originY
    let nextW = originW
    let nextH = originH
    if (moveX) {
      if (edge.includes('e')) {
        nextW = originW + dx
      } else {
        nextW = originW - dx
        nextX = originX + dx
      }
    }
    if (moveY) {
      if (edge.includes('s')) {
        nextH = originH + dy
      } else {
        nextH = originH - dy
        nextY = originY + dy
      }
    }
    if (nextW < PANEL_MIN_W) {
      if (edge.includes('w')) nextX = originX + originW - PANEL_MIN_W
      nextW = PANEL_MIN_W
    }
    if (nextH < PANEL_MIN_H) {
      if (edge.includes('n')) nextY = originY + originH - PANEL_MIN_H
      nextH = PANEL_MIN_H
    }
    panelX.value = nextX
    panelY.value = nextY
    panelW.value = nextW
    panelH.value = nextH
    clampPanel()
  }
  const onUp = () => {
    panelResizing.value = false
    window.removeEventListener('pointermove', onMove)
    window.removeEventListener('pointerup', onUp)
  }
  window.addEventListener('pointermove', onMove)
  window.addEventListener('pointerup', onUp)
}

function onAskKeydown(e: KeyboardEvent) {
  if (e.key === 'Enter' && !e.shiftKey) {
    e.preventDefault()
    void ask()
  }
}

function onNoteKeydown(e: KeyboardEvent) {
  if (e.key === 'Enter' && (e.metaKey || e.ctrlKey)) {
    e.preventDefault()
    void saveNote()
  }
}

function onWindowKeydown(e: KeyboardEvent) {
  if (e.key === 'Escape' && activePanel.value) closePanel()
}

function onViewportResize() {
  if (activePanel.value) clampPanel()
}

onMounted(() => {
  window.addEventListener('keydown', onWindowKeydown)
  window.addEventListener('resize', onViewportResize)
})
onBeforeUnmount(() => {
  window.removeEventListener('keydown', onWindowKeydown)
  window.removeEventListener('resize', onViewportResize)
})

function isNotFoundError(e: any) {
  const status = e?.response?.status ?? e?.status
  if (status === 404) return true
  const msg = String(e?.message || '')
  return /不存在|未找到|not\s*found/i.test(msg)
}

const question = ref('')
const lastAsked = ref('')
const asking = ref(false)
const askError = ref('')
const askResult = ref<LessonAskResult | null>(null)

const notes = ref<LessonNote[]>([])
const noteDraft = ref('')
const editingNoteId = ref<number | null>(null)
const noteBusy = ref(false)
const noteError = ref('')

const courseSlug = computed(() => String(route.params.courseSlug))
/* 从集训营进入时带 fromCamp，面包屑给一条「返回集训营」的退路 */
const fromCamp = computed(() =>
  typeof route.query.fromCamp === 'string' && route.query.fromCamp.trim()
    ? route.query.fromCamp.trim()
    : '',
)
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
  lastAsked.value = ''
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
    lastAsked.value = question.value.trim()
    return
  }
  if (!lesson.value || !question.value.trim()) return
  const q = question.value.trim()
  lastAsked.value = q
  asking.value = true
  askError.value = ''
  askResult.value = null
  try {
    askResult.value = await askLesson(lesson.value.id, q)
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
.tool-btn.on {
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

/* 问答 / 笔记：可拖动浮动窗口 */
.cp-window {
  position: fixed;
  z-index: 200;
  display: flex;
  flex-direction: column;
  overflow: hidden;
  min-width: 340px;
  border: 1px solid var(--line);
  border-radius: 16px;
  background: var(--panel);
  color: var(--ink);
  box-shadow:
    var(--shadow-lg),
    0 28px 64px -36px rgba(10, 12, 20, 0.5);
  outline: none;
  touch-action: none;
}
.cp-window.is-dragging,
.cp-window.is-resizing {
  user-select: none;
}
.cp-window__head {
  flex: none;
  display: flex;
  align-items: center;
  justify-content: space-between;
  gap: 12px;
  padding: 10px 10px 10px 14px;
  border-bottom: 1px solid var(--line);
  cursor: grab;
  user-select: none;
}
.cp-window.is-dragging .cp-window__head {
  cursor: grabbing;
}
.cp-window__title {
  display: inline-flex;
  align-items: center;
  gap: 8px;
  min-width: 0;
  color: var(--ink);
  font-size: 14px;
  font-weight: 600;
  pointer-events: auto;
}
.cp-window__actions {
  display: inline-flex;
  align-items: center;
  gap: 4px;
  flex: none;
}
.cp-win-btn {
  flex: none;
  display: inline-flex;
  align-items: center;
  justify-content: center;
  width: 30px;
  height: 30px;
  padding: 0;
  border: 1px solid transparent;
  border-radius: 8px;
  background: transparent;
  color: var(--muted);
  cursor: pointer;
}
.cp-win-btn:hover {
  background: var(--surface-chip);
  color: var(--ink);
  border-color: var(--line);
}
.cp-win-btn:focus-visible {
  outline: 2px solid var(--focus-border);
  outline-offset: 2px;
}
.cp-edge {
  position: absolute;
  z-index: 3;
  touch-action: none;
}
.cp-edge--n,
.cp-edge--s {
  left: 10px;
  right: 10px;
  height: 8px;
}
.cp-edge--e,
.cp-edge--w {
  top: 10px;
  bottom: 10px;
  width: 8px;
}
.cp-edge--n { top: -3px; cursor: ns-resize; }
.cp-edge--s { bottom: -3px; cursor: ns-resize; }
.cp-edge--e { right: -3px; cursor: ew-resize; }
.cp-edge--w { left: -3px; cursor: ew-resize; }
.cp-edge--ne,
.cp-edge--nw,
.cp-edge--se,
.cp-edge--sw {
  width: 14px;
  height: 14px;
}
.cp-edge--ne { top: -4px; right: -4px; cursor: nesw-resize; }
.cp-edge--nw { top: -4px; left: -4px; cursor: nwse-resize; }
.cp-edge--se { bottom: -4px; right: -4px; cursor: nwse-resize; }
.cp-edge--sw { bottom: -4px; left: -4px; cursor: nesw-resize; }

.cp-window__body {
  flex: 1 1 auto;
  min-height: 0;
  overflow-y: auto;
  padding: 18px 18px 12px;
  display: flex;
  flex-direction: column;
  background: color-mix(in srgb, var(--bg) 55%, var(--panel));
}

.cp-empty {
  margin: auto;
  text-align: center;
  max-width: 320px;
  padding: 28px 8px 36px;
}
.cp-empty__icon {
  width: 52px;
  height: 52px;
  margin: 0 auto 14px;
  border-radius: 14px;
  display: grid;
  place-items: center;
  color: var(--faint);
  background: var(--surface-soft);
  border: 1px solid var(--line);
}
.cp-empty h2 {
  margin: 0;
  font-size: 1.2rem;
  font-weight: 600;
  letter-spacing: -0.03em;
  color: var(--ink);
  font-family: var(--font-sans);
}
.cp-empty p {
  margin: 8px 0 0;
  font-size: 13px;
  line-height: 1.55;
  color: var(--muted);
}

.cp-thread {
  display: grid;
  gap: 12px;
  width: 100%;
}
.cp-bubble {
  border-radius: 14px;
  padding: 12px 14px;
  line-height: 1.65;
  font-size: 14px;
  white-space: pre-wrap;
}
.cp-bubble--user {
  justify-self: end;
  max-width: 88%;
  background: var(--solid-bg, var(--ink));
  color: var(--solid-ink, #fff);
  border: 1px solid var(--solid-border, transparent);
}
.cp-bubble--ai {
  justify-self: stretch;
  background: var(--panel);
  border: 1px solid var(--line);
  color: var(--ink2);
}
.cp-bubble--ai.is-pending {
  display: flex;
  align-items: center;
  gap: 10px;
  color: var(--muted);
}
.cp-bubble--ai.is-err {
  color: var(--danger);
  border-color: color-mix(in srgb, var(--danger) 35%, var(--line));
}
.cp-meta {
  margin: 0 0 8px;
  font-size: 12px;
  color: var(--muted);
}
.cp-bubble .degrade {
  margin-bottom: 8px;
  padding: 8px 10px;
  border-radius: 8px;
  background: var(--warn-soft-bg);
  border: 1px solid var(--warn);
  color: var(--warn);
  font-size: 12.5px;
}
.cp-bubble .answer {
  margin: 0;
  white-space: pre-wrap;
  line-height: 1.7;
  color: var(--ink2);
}
.cp-bubble .answer.uncovered { color: var(--warn); }

.cp-dots { display: inline-flex; gap: 4px; }
.cp-dots i {
  width: 5px;
  height: 5px;
  border-radius: 50%;
  background: var(--muted);
  animation: cp-dot 1s ease-in-out infinite;
}
.cp-dots i:nth-child(2) { animation-delay: 0.15s; }
.cp-dots i:nth-child(3) { animation-delay: 0.3s; }
@keyframes cp-dot {
  0%, 80%, 100% { opacity: 0.35; transform: translateY(0); }
  40% { opacity: 1; transform: translateY(-2px); }
}

.cp-window__foot {
  flex: none;
  padding: 10px 12px 12px;
  border-top: 1px solid var(--line);
  background: var(--panel);
}
.cp-composer {
  display: grid;
  gap: 6px;
  padding: 12px 12px 10px;
  border-radius: 14px;
  background: var(--surface-soft);
  border: 1px solid var(--line);
}
.cp-composer__input {
  width: 100%;
  box-sizing: border-box;
  min-height: 48px;
  max-height: 120px;
  resize: none;
  border: 0;
  outline: none;
  background: transparent;
  color: var(--ink);
  font: inherit;
  font-size: 14.5px;
  line-height: 1.5;
  padding: 0 2px;
}
.cp-composer__input::placeholder { color: var(--faint); }
.cp-composer__bar {
  display: flex;
  align-items: center;
  justify-content: space-between;
  gap: 10px;
}
.cp-composer__left,
.cp-composer__right {
  display: flex;
  align-items: center;
  gap: 8px;
  min-width: 0;
}
.cp-chip {
  display: inline-flex;
  align-items: center;
  gap: 6px;
  height: 28px;
  padding: 0 8px;
  border-radius: 999px;
  border: 1px solid transparent;
  background: transparent;
  color: var(--muted);
  font-size: 12.5px;
}
.cp-chip.ghost {
  cursor: pointer;
  border-color: var(--line);
}
.cp-chip.ghost:hover {
  background: var(--surface-chip);
  color: var(--ink);
}
.cp-hint { font-size: 12.5px; color: var(--faint); }
.cp-model {
  font-size: 12.5px;
  color: var(--muted);
  max-width: 140px;
  overflow: hidden;
  text-overflow: ellipsis;
  white-space: nowrap;
}
.cp-send {
  width: 32px;
  height: 32px;
  border-radius: 999px;
  border: 1px solid var(--solid-border, transparent);
  background: var(--solid-bg, var(--ink));
  color: var(--solid-ink, #fff);
  display: grid;
  place-items: center;
  cursor: pointer;
  flex: none;
}
.cp-send:hover:not(:disabled) {
  background: var(--solid-bg-hover, var(--brand-ink));
}
.cp-send:disabled {
  opacity: 0.38;
  cursor: not-allowed;
}
.cp-send:focus-visible {
  outline: 2px solid var(--focus-border);
  outline-offset: 2px;
}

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
  margin: 0;
  padding: 0;
  display: grid;
  gap: 10px;
}
.note-list li {
  padding: 12px 14px;
  border: 1px solid var(--line);
  border-radius: 12px;
  background: var(--panel);
}
.note-list li p {
  margin: 0;
  white-space: pre-wrap;
  line-height: 1.6;
  color: var(--ink2);
}
.note-meta {
  display: flex;
  gap: 10px;
  align-items: center;
  margin-top: 8px;
  font-size: 12px;
}
.err { color: var(--danger); margin: 8px 0 0; }

.cp-panel-enter-active,
.cp-panel-leave-active { transition: opacity 0.18s ease; }
.cp-panel-enter-from,
.cp-panel-leave-to { opacity: 0; }
.cp-panel-enter-active .cp-window,
.cp-panel-leave-active .cp-window { transition: transform 0.2s ease, opacity 0.2s ease; }
.cp-panel-enter-from .cp-window,
.cp-panel-leave-to .cp-window { transform: translateY(10px) scale(0.985); opacity: 0; }

html[data-theme="dark"] .cp-window {
  background: var(--panel);
}
html[data-theme="dark"] .cp-window__body {
  background: color-mix(in srgb, var(--bg) 70%, var(--panel));
}
html[data-theme="dark"] .cp-bubble--ai,
html[data-theme="dark"] .note-list li {
  background: transparent;
  backdrop-filter: blur(10px) saturate(1.15);
  -webkit-backdrop-filter: blur(10px) saturate(1.15);
  border-color: rgba(255, 255, 255, 0.11);
}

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
  .cp-model { max-width: 88px; }
}

@media (prefers-reduced-motion: reduce) {
  .cp-panel-enter-active,
  .cp-panel-leave-active,
  .cp-panel-enter-active .cp-window,
  .cp-panel-leave-active .cp-window { transition: none; }
}
</style>
