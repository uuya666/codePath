<template>
  <div class="page page--wide">
    <JudgeTabs />

    <header class="page-head">
      <div>
        <h1>练习沙箱</h1>
        <p class="sub">在隔离沙箱里写代码、喂标准输入、看运行输出。不记提交、不比对题库答案。草稿会保存在本机。</p>
      </div>
      <div class="page-actions">
        <button class="btn ghost" type="button" @click="openPlugins">插件</button>
        <RouterLink class="btn ghost" to="/problems">去题库</RouterLink>
      </div>
    </header>

    <p v-if="!languageOptions.length" class="notice notice--err sandbox-empty">
      <span>还没有启用任何语言包。</span>
      <button class="btn ghost sm" type="button" @click="openPlugins">去设置启用</button>
    </p>

    <section v-else class="sandbox panel panel--solid">
      <div class="runbar">
        <AppSelect
          v-model="language"
          class="lang"
          :options="languageOptions"
          aria-label="编程语言"
          @change="onLanguageChange"
        />
        <button class="btn ghost" type="button" @click="resetTemplate">重置模板</button>
        <button
          v-if="plugins.isEnabled('tool-format')"
          class="btn ghost"
          type="button"
          @click="formatCode"
        >格式化</button>
        <div v-if="plugins.isEnabled('tool-snippets') && snippets.length" class="snip">
          <AppSelect
            v-model="snippetId"
            :options="snippetOptions"
            aria-label="插入代码片段"
          />
          <button class="btn ghost" type="button" :disabled="!snippetId" @click="insertSnippet">插入片段</button>
        </div>
        <input
          v-model="stdin"
          class="stdin-inline"
          type="text"
          placeholder="stdin（可选）"
          aria-label="标准输入"
        />
        <span v-if="!canRunCurrent" class="run-hint">当前语言仅支持编辑预览</span>
        <button class="btn ghost" type="button" @click="openOutputWindow">输出窗口</button>
        <button
          class="btn submit"
          type="button"
          :disabled="running || !code.trim() || !canRunCurrent"
          :title="canRunCurrent ? 'Ctrl/⌘ + Enter' : undefined"
          @click="run"
        >
          {{ running ? '运行中…' : '运行' }}
          <kbd v-if="canRunCurrent && !running" class="run-kbd">⌘↵</kbd>
        </button>
      </div>

      <div class="workspace">
        <div class="editor-pane">
          <div ref="editorEl" class="monaco-host" />
        </div>
        <aside class="io-pane">
          <div class="io-block chat-block">
            <div class="io-label-row">
              <span class="io-label">
                AI 对话
                <button
                  v-if="auth.token"
                  type="button"
                  class="model-pill"
                  :data-ok="aiUsable ? '1' : '0'"
                  :title="aiUsable ? '打开模型设置' : '未接入可用模型，点击配置'"
                  @click="openModelSettings"
                >
                  {{ aiModelLabel }}
                </button>
              </span>
              <div class="io-label-actions">
                <button
                  v-if="result && auth.token"
                  class="linkish"
                  type="button"
                  :disabled="asking"
                  @click="askAboutOutput"
                >解释输出</button>
                <button v-if="chat.length" class="linkish" type="button" @click="clearChat">清空</button>
              </div>
            </div>
            <div ref="chatListEl" class="chat-list">
              <p v-if="!chat.length" class="chat-empty">
                <template v-if="auth.token">
                  问代码问题、报错原因或改写建议
                  <button
                    v-if="!aiUsable"
                    type="button"
                    class="linkish chat-setup"
                    @click="openModelSettings"
                  >配置模型</button>
                </template>
                <template v-else>
                  <RouterLink :to="{ path: '/login', query: { redirect: '/practice' } }">登录</RouterLink>
                  后可向 AI 提问
                </template>
              </p>
              <div
                v-for="(m, i) in chat"
                :key="i"
                class="chat-bubble"
                :class="m.role === 'user' ? 'is-user' : 'is-ai'"
              >
                <p>{{ m.text }}</p>
                <span v-if="m.template" class="chat-tag">模板降级</span>
              </div>
              <div v-if="asking" class="chat-bubble is-ai is-pending">思考中…</div>
            </div>
            <div class="chat-composer">
              <textarea
                v-model="chatInput"
                rows="2"
                placeholder="例如：这段代码为什么输出不对？"
                @keydown="onChatKeydown"
              />
              <button
                class="btn submit chat-send"
                type="button"
                :disabled="asking || !chatInput.trim() || !auth.token"
                :title="auth.token ? '' : '请先登录'"
                @click="askAi()"
              >
                {{ asking ? '…' : '发送' }}
              </button>
            </div>
            <p v-if="chatError" class="chat-err">{{ chatError }}</p>
          </div>
        </aside>
      </div>
    </section>

    <Teleport to="body">
      <section
        v-if="outputOpen"
        class="out-win"
        :class="{ 'is-dragging': outDragging, 'is-resizing': outResizing }"
        :style="outWinStyle"
        role="dialog"
        aria-label="运行输出"
      >
        <header class="out-win__head" @pointerdown="onOutDragStart">
          <div class="out-win__title">
            <span>输出</span>
            <span v-if="result" class="verdict" :data-v="result.verdict">{{ result.verdict }}</span>
            <span v-else-if="running" class="out-win__busy">运行中…</span>
          </div>
          <div class="out-win__actions">
            <button
              v-if="result && auth.token"
              class="out-win__clear"
              type="button"
              :disabled="asking"
              @pointerdown.stop
              @click="askAboutOutput"
            >解释</button>
            <button
              v-if="result"
              class="out-win__clear"
              type="button"
              @pointerdown.stop
              @click="copyOutput"
            >{{ copyHint || '复制' }}</button>
            <button
              v-if="result"
              class="out-win__clear"
              type="button"
              @pointerdown.stop
              @click="clearOutput"
            >清空</button>
            <button class="out-win__close" type="button" aria-label="关闭输出窗口" @pointerdown.stop @click="outputOpen = false">
              <AppIcon name="close" :size="14" />
            </button>
          </div>
        </header>
        <pre class="out-win__body" :class="{ err: isErrorVerdict }">{{ outputText }}</pre>
        <div
          v-for="edge in outEdges"
          :key="edge"
          class="out-edge"
          :class="`out-edge--${edge}`"
          aria-hidden="true"
          @pointerdown="onOutResizeStart(edge, $event)"
        />
      </section>
    </Teleport>
  </div>
</template>

<script setup lang="ts">
import { computed, nextTick, onMounted, onUnmounted, ref, watch } from 'vue'
import { storeToRefs } from 'pinia'
import type * as Monaco from 'monaco-editor'
import AppIcon from '../../components/AppIcon.vue'
import AppSelect from '../../components/AppSelect.vue'
import JudgeTabs from '../../components/judge/JudgeTabs.vue'
import { RouterLink } from 'vue-router'
import { http } from '../../api/http'
import {
  formatByLanguage,
  languageSnippets,
  languageTemplate,
  monacoLanguageId,
} from '../../lib/editorPlugins'
import { useAuthStore } from '../../stores/auth'
import { usePluginsStore } from '../../stores/plugins'
import { useSettingsStore } from '../../stores/settings'
import { useThemeStore } from '../../stores/theme'

type PracticeResult = {
  verdict: string
  stdout?: string
  message?: string
  timeMs?: number
  sandbox?: string
}

type DraftBag = { code: string; stdin: string; dirty?: boolean }

const LANG_KEY = 'codepath.practice.language'
const DRAFT_KEY = 'codepath.practice.drafts.v1'
const OUT_GEO_KEY = 'codepath.practice.outwin.v1'
const CHAT_KEY = 'codepath.practice.chat.v1'
const LAST_RUN_KEY = 'codepath.practice.lastrun.v1'
const CHAT_MAX = 40
const auth = useAuthStore()
const plugins = usePluginsStore()
const settings = useSettingsStore()
const { isDark } = storeToRefs(useThemeStore())
function monacoTheme() {
  return isDark.value ? 'vs-dark' : 'vs'
}

const aiUsable = computed(() => !!settings.ai?.usable)
const aiModelLabel = computed(() => {
  if (!auth.token) return ''
  if (!settings.ai) return '模型…'
  if (settings.ai.usable && settings.ai.model) return settings.ai.model
  if (settings.ai.model) return `${settings.ai.model} · 模板`
  return '模板降级'
})

const language = ref((() => {
  try {
    return localStorage.getItem(LANG_KEY) || 'python'
  } catch {
    return 'python'
  }
})())
let lastLang = language.value

const languageOptions = computed(() =>
  plugins.enabledLanguages.map((p) => ({
    value: p.language!,
    label: p.runnable ? `${p.name} · 沙箱` : `${p.name} · 仅编辑`,
  })),
)

const canRunCurrent = computed(() =>
  plugins.runnableLanguages.some((p) => p.language === language.value),
)

function loadDrafts(): Record<string, DraftBag> {
  try {
    const raw = localStorage.getItem(DRAFT_KEY)
    if (!raw) return {}
    const parsed = JSON.parse(raw)
    return parsed && typeof parsed === 'object' ? parsed : {}
  } catch {
    return {}
  }
}

function saveDraft(lang: string, next: DraftBag) {
  try {
    const all = loadDrafts()
    all[lang] = {
      code: next.code.slice(0, 120_000),
      stdin: next.stdin.slice(0, 20_000),
      dirty: !!next.dirty,
    }
    localStorage.setItem(DRAFT_KEY, JSON.stringify(all))
  } catch {
    /* ignore quota / private mode */
  }
}

function restoreDraft(lang: string): DraftBag | null {
  const d = loadDrafts()[lang]
  if (!d || typeof d.code !== 'string') return null
  return {
    code: d.code,
    stdin: typeof d.stdin === 'string' ? d.stdin : '',
    dirty: !!d.dirty,
  }
}

type ChatMsg = { role: 'user' | 'ai'; text: string; template?: boolean }

function loadChat(): ChatMsg[] {
  try {
    const raw = localStorage.getItem(CHAT_KEY)
    if (!raw) return []
    const parsed = JSON.parse(raw)
    if (!Array.isArray(parsed)) return []
    return parsed
      .filter((m) => m && (m.role === 'user' || m.role === 'ai') && typeof m.text === 'string')
      .slice(-CHAT_MAX)
      .map((m) => ({
        role: m.role as 'user' | 'ai',
        text: String(m.text).slice(0, 8000),
        template: !!m.template,
      }))
  } catch {
    return []
  }
}

const code = ref('')
const stdin = ref('')
const running = ref(false)
const result = ref<PracticeResult | null>(null) // restored in onMounted
const dirty = ref(false)
const snippetId = ref('')
const chatInput = ref('')
const asking = ref(false)
const chatError = ref('')
const chat = ref<ChatMsg[]>(loadChat())
const chatListEl = ref<HTMLElement | null>(null)
const copyHint = ref('')
let copyTimer: number | undefined

function persistChat() {
  try {
    localStorage.setItem(CHAT_KEY, JSON.stringify(chat.value.slice(-CHAT_MAX)))
  } catch {
    /* ignore */
  }
}

function loadLastRun(): PracticeResult | null {
  try {
    const raw = sessionStorage.getItem(LAST_RUN_KEY)
    if (!raw) return null
    const parsed = JSON.parse(raw)
    if (!parsed || typeof parsed !== 'object' || typeof parsed.verdict !== 'string') return null
    return {
      verdict: parsed.verdict,
      stdout: typeof parsed.stdout === 'string' ? parsed.stdout : '',
      message: typeof parsed.message === 'string' ? parsed.message : undefined,
      timeMs: typeof parsed.timeMs === 'number' ? parsed.timeMs : undefined,
      sandbox: typeof parsed.sandbox === 'string' ? parsed.sandbox : undefined,
    }
  } catch {
    return null
  }
}

function persistLastRun(next: PracticeResult | null) {
  try {
    if (!next) {
      sessionStorage.removeItem(LAST_RUN_KEY)
      return
    }
    sessionStorage.setItem(LAST_RUN_KEY, JSON.stringify(next))
  } catch {
    /* ignore */
  }
}
const editorEl = ref<HTMLElement | null>(null)
const outputOpen = ref(false)
const outDragging = ref(false)
const outResizing = ref(false)
const outPlaced = ref(false)
const outX = ref(0)
const outY = ref(0)
const outW = ref(420)
const outH = ref(280)
const OUT_MIN_W = 280
const OUT_MIN_H = 160
type OutEdge = 'n' | 's' | 'e' | 'w' | 'ne' | 'nw' | 'se' | 'sw'
const outEdges: OutEdge[] = ['n', 's', 'e', 'w', 'ne', 'nw', 'se', 'sw']
let editor: Monaco.editor.IStandaloneCodeEditor | null = null
let monacoApi: typeof Monaco | null = null

const outWinStyle = computed(() => ({
  left: `${outX.value}px`,
  top: `${outY.value}px`,
  width: `${outW.value}px`,
  height: `${outH.value}px`,
}))

function clampOutputWindow() {
  const maxW = Math.max(OUT_MIN_W, window.innerWidth - 16)
  const maxH = Math.max(OUT_MIN_H, window.innerHeight - 16)
  outW.value = Math.min(Math.max(outW.value, OUT_MIN_W), maxW)
  outH.value = Math.min(Math.max(outH.value, OUT_MIN_H), maxH)
  outX.value = Math.min(Math.max(8, outX.value), Math.max(8, window.innerWidth - outW.value - 8))
  outY.value = Math.min(Math.max(8, outY.value), Math.max(8, window.innerHeight - outH.value - 8))
}

function loadOutGeo() {
  try {
    const raw = localStorage.getItem(OUT_GEO_KEY)
    if (!raw) return false
    const g = JSON.parse(raw)
    if (!g || typeof g !== 'object') return false
    if (![g.x, g.y, g.w, g.h].every((n) => typeof n === 'number' && Number.isFinite(n))) return false
    outX.value = g.x
    outY.value = g.y
    outW.value = g.w
    outH.value = g.h
    return true
  } catch {
    return false
  }
}

function saveOutGeo() {
  try {
    localStorage.setItem(
      OUT_GEO_KEY,
      JSON.stringify({ x: outX.value, y: outY.value, w: outW.value, h: outH.value }),
    )
  } catch {
    /* ignore */
  }
}

function placeOutputWindow() {
  if (!loadOutGeo()) {
    outW.value = Math.min(460, window.innerWidth - 24)
    outH.value = Math.min(320, window.innerHeight - 24)
    outX.value = Math.max(12, window.innerWidth - outW.value - 24)
    outY.value = Math.max(12, window.innerHeight - outH.value - 24)
  }
  outPlaced.value = true
  clampOutputWindow()
}

function openOutputWindow() {
  if (!outputOpen.value || !outPlaced.value) placeOutputWindow()
  outputOpen.value = true
}

function clearOutput() {
  result.value = null
  persistLastRun(null)
}

async function copyOutput() {
  try {
    await navigator.clipboard.writeText(outputText.value)
    copyHint.value = '已复制'
    if (copyTimer) window.clearTimeout(copyTimer)
    copyTimer = window.setTimeout(() => {
      copyHint.value = ''
    }, 1400)
  } catch {
    copyHint.value = '失败'
    if (copyTimer) window.clearTimeout(copyTimer)
    copyTimer = window.setTimeout(() => {
      copyHint.value = ''
    }, 1400)
  }
}

function openPlugins() {
  settings.openPicker('plugins')
}

function openModelSettings() {
  settings.openPicker('model')
  if (auth.token && !settings.ai) {
    void settings.loadAiModel().catch(() => undefined)
  }
}

function persistDraftFor(lang: string) {
  if (!lang) return
  saveDraft(lang, {
    code: editor?.getValue() || code.value,
    stdin: stdin.value,
    dirty: dirty.value,
  })
}

function persistCurrentDraft() {
  persistDraftFor(language.value)
}

function onOutDragStart(e: PointerEvent) {
  if (e.button !== 0) return
  const target = e.target as HTMLElement | null
  if (target?.closest('button')) return
  e.preventDefault()
  const startX = e.clientX
  const startY = e.clientY
  const originX = outX.value
  const originY = outY.value
  outDragging.value = true
  const onMove = (ev: PointerEvent) => {
    outX.value = originX + (ev.clientX - startX)
    outY.value = originY + (ev.clientY - startY)
    clampOutputWindow()
  }
  const onUp = () => {
    outDragging.value = false
    saveOutGeo()
    window.removeEventListener('pointermove', onMove)
    window.removeEventListener('pointerup', onUp)
  }
  window.addEventListener('pointermove', onMove)
  window.addEventListener('pointerup', onUp)
}

function onOutResizeStart(edge: OutEdge, e: PointerEvent) {
  if (e.button !== 0) return
  e.preventDefault()
  e.stopPropagation()
  const startX = e.clientX
  const startY = e.clientY
  const originX = outX.value
  const originY = outY.value
  const originW = outW.value
  const originH = outH.value
  const moveX = edge.includes('e') || edge.includes('w')
  const moveY = edge.includes('n') || edge.includes('s')
  outResizing.value = true
  const onMove = (ev: PointerEvent) => {
    const dx = ev.clientX - startX
    const dy = ev.clientY - startY
    let nextX = originX
    let nextY = originY
    let nextW = originW
    let nextH = originH
    if (moveX) {
      if (edge.includes('e')) nextW = originW + dx
      else {
        nextW = originW - dx
        nextX = originX + dx
      }
    }
    if (moveY) {
      if (edge.includes('s')) nextH = originH + dy
      else {
        nextH = originH - dy
        nextY = originY + dy
      }
    }
    if (nextW < OUT_MIN_W) {
      if (edge.includes('w')) nextX = originX + originW - OUT_MIN_W
      nextW = OUT_MIN_W
    }
    if (nextH < OUT_MIN_H) {
      if (edge.includes('n')) nextY = originY + originH - OUT_MIN_H
      nextH = OUT_MIN_H
    }
    outX.value = nextX
    outY.value = nextY
    outW.value = nextW
    outH.value = nextH
    clampOutputWindow()
  }
  const onUp = () => {
    outResizing.value = false
    saveOutGeo()
    window.removeEventListener('pointermove', onMove)
    window.removeEventListener('pointerup', onUp)
  }
  window.addEventListener('pointermove', onMove)
  window.addEventListener('pointerup', onUp)
}

function onViewportResize() {
  if (outputOpen.value) {
    clampOutputWindow()
    saveOutGeo()
  }
}

const snippets = computed(() => languageSnippets(language.value))
const snippetOptions = computed(() => [
  { value: '', label: '选择片段…' },
  ...snippets.value.map((s) => ({ value: s.id, label: s.label })),
])

const isErrorVerdict = computed(() => {
  const v = (result.value?.verdict || '').toUpperCase()
  return ['CE', 'RE', 'TLE', 'SYSTEM_ERROR', 'WA'].includes(v)
})
const outputText = computed(() => {
  if (!result.value) return '点击「运行」在沙箱中执行代码'
  const parts: string[] = []
  if (result.value.stdout) parts.push(result.value.stdout.replace(/\s+$/, ''))
  if (result.value.message) parts.push(result.value.message)
  if (result.value.timeMs != null) parts.push(`\n—— ${result.value.timeMs}ms · ${result.value.sandbox || ''}`)
  return parts.join('\n') || '(无输出)'
})

async function scrollChat() {
  await nextTick()
  const el = chatListEl.value
  if (el) el.scrollTop = el.scrollHeight
}

function clearChat() {
  chat.value = []
  chatError.value = ''
  persistChat()
}

function onChatKeydown(e: KeyboardEvent) {
  if (e.key === 'Enter' && !e.shiftKey) {
    e.preventDefault()
    void askAi()
  }
}

function onGlobalKeydown(e: KeyboardEvent) {
  if (!(e.ctrlKey || e.metaKey) || e.key !== 'Enter') return
  const t = e.target as HTMLElement | null
  if (t?.closest('.chat-composer')) {
    e.preventDefault()
    void askAi()
    return
  }
  // Monaco 内部也是 textarea，允许 Ctrl+Enter 直接运行
  e.preventDefault()
  void run()
}

async function askAi(preset?: string) {
  const q = (preset ?? chatInput.value).trim()
  if (!q || asking.value) return
  if (!auth.token) {
    chatError.value = '请先登录后再使用 AI 对话'
    return
  }
  chatError.value = ''
  chat.value.push({ role: 'user', text: q })
  persistChat()
  if (!preset) chatInput.value = ''
  asking.value = true
  await scrollChat()
  try {
    const { data } = await http.post<{ answer: string; templateResult?: boolean }>(
      '/practice/assist',
      {
        language: language.value,
        code: editor?.getValue() || code.value,
        question: q,
        stdin: stdin.value,
        stdout: result.value?.stdout || outputText.value,
      },
      { timeout: 60000 },
    )
    chat.value.push({
      role: 'ai',
      text: data?.answer || '没有得到回答',
      template: !!data?.templateResult,
    })
    persistChat()
  } catch (e: any) {
    chatError.value =
      e?.response?.data?.message || e?.message || 'AI 对话失败'
    persistChat()
  } finally {
    asking.value = false
    await scrollChat()
  }
}

function askAboutOutput() {
  if (!result.value || asking.value) return
  const verdict = result.value.verdict || 'UNKNOWN'
  void askAi(
    isErrorVerdict.value
      ? `这次运行结果是 ${verdict}，请根据代码与输出解释原因，并给出最小改动建议。`
      : `请解释这次运行输出（${verdict}），指出是否符合预期，如有问题给出改法。`,
  )
}

function applyEditorPlugins() {
  if (!editor) return
  editor.updateOptions(plugins.editorOptions())
}

async function ensureEditor() {
  await nextTick()
  if (!editorEl.value) return
  if (!monacoApi) monacoApi = await import('monaco-editor')
  if (!editor) {
    editor = monacoApi.editor.create(editorEl.value, {
      value: code.value,
      language: monacoLanguageId(language.value),
      theme: monacoTheme(),
      automaticLayout: true,
      fontSize: 14,
      fontFamily: 'IBM Plex Mono, ui-monospace, monospace',
      ...plugins.editorOptions(),
    })
    editor.onDidChangeModelContent(() => {
      code.value = editor?.getValue() || ''
      dirty.value = true
      persistCurrentDraft()
    })
  } else {
    monacoApi.editor.setModelLanguage(editor.getModel()!, monacoLanguageId(language.value))
    editor.setValue(code.value)
    applyEditorPlugins()
  }
}

function applyDraftOrTemplate(lang: string, forceTemplate = false) {
  if (!forceTemplate) {
    const draft = restoreDraft(lang)
    if (draft?.code) {
      code.value = draft.code
      stdin.value = draft.stdin
      dirty.value = !!draft.dirty
      return
    }
  }
  code.value = languageTemplate(lang || 'python')
  stdin.value = ''
  dirty.value = false
}

function resetTemplate() {
  applyDraftOrTemplate(language.value || 'python', true)
  snippetId.value = ''
  persistCurrentDraft()
  void ensureEditor()
}

function formatCode() {
  const src = formatByLanguage(editor?.getValue() || code.value, language.value)
  code.value = src
  dirty.value = true
  if (editor) editor.setValue(src)
}

function insertSnippet() {
  const snip = snippets.value.find((s) => s.id === snippetId.value)
  if (!snip || !editor) return
  const selection = editor.getSelection()
  if (!selection) return
  editor.executeEdits('snippet', [
    {
      range: selection,
      text: snip.body,
      forceMoveMarkers: true,
    },
  ])
  editor.focus()
  dirty.value = true
}

function onLanguageChange() {
  const next = language.value
  const prev = lastLang
  if (next === prev) return
  persistDraftFor(prev)
  snippetId.value = ''
  const hasDraft = !!restoreDraft(next)?.code
  if (hasDraft || !dirty.value || confirm('切换语言将加载该语言草稿/模板，是否继续？')) {
    applyDraftOrTemplate(next)
    lastLang = next
    try {
      localStorage.setItem(LANG_KEY, next)
    } catch {
      /* ignore */
    }
    void ensureEditor()
  } else {
    language.value = prev
  }
}

async function run() {
  let src = (editor?.getValue() || code.value).trim()
  if (!src || running.value || !canRunCurrent.value) return
  if (plugins.isEnabled('tool-format')) {
    src = formatByLanguage(src, language.value)
    if (editor && src !== editor.getValue()) editor.setValue(src)
    code.value = src
  }
  running.value = true
  result.value = null
  openOutputWindow()
  try {
    const { data } = await http.post<PracticeResult>(
      '/practice/run',
      { language: language.value, code: src, stdin: stdin.value },
      { timeout: 60000 },
    )
    result.value = data
  } catch (e: any) {
    result.value = {
      verdict: 'SYSTEM_ERROR',
      stdout: '',
      message: e?.message || '运行失败',
      sandbox: '—',
    }
  } finally {
    running.value = false
    persistLastRun(result.value)
  }
}

watch(isDark, () => {
  monacoApi?.editor.setTheme(monacoTheme())
})

watch(
  () => auth.token,
  (token) => {
    if (token && !settings.ai) {
      void settings.loadAiModel().catch(() => undefined)
    }
  },
)

watch(
  () => plugins.enabledIds.slice(),
  () => {
    const stillOk = languageOptions.value.some((o) => o.value === language.value)
    if (!stillOk && languageOptions.value[0]) {
      persistDraftFor(lastLang)
      language.value = languageOptions.value[0].value
      lastLang = language.value
      try {
        localStorage.setItem(LANG_KEY, language.value)
      } catch {
        /* ignore */
      }
      applyDraftOrTemplate(language.value)
      void ensureEditor()
    } else {
      applyEditorPlugins()
    }
  },
)

watch(stdin, () => {
  persistCurrentDraft()
})

function onBeforeUnload() {
  persistCurrentDraft()
  persistChat()
  persistLastRun(result.value)
}

onMounted(async () => {
  if (!languageOptions.value.some((o) => o.value === language.value) && languageOptions.value[0]) {
    language.value = languageOptions.value[0].value
    lastLang = language.value
  }
  applyDraftOrTemplate(language.value)
  lastLang = language.value
  const last = loadLastRun()
  if (last) {
    result.value = last
    outputOpen.value = true
    if (!outPlaced.value) placeOutputWindow()
  }
  window.addEventListener('resize', onViewportResize)
  window.addEventListener('keydown', onGlobalKeydown)
  window.addEventListener('beforeunload', onBeforeUnload)
  window.addEventListener('pagehide', onBeforeUnload)
  if (auth.token && !settings.ai) {
    void settings.loadAiModel().catch(() => undefined)
  }
  await ensureEditor()
  if (chat.value.length) void scrollChat()
})

onUnmounted(() => {
  persistCurrentDraft()
  persistChat()
  persistLastRun(result.value)
  if (copyTimer) window.clearTimeout(copyTimer)
  window.removeEventListener('resize', onViewportResize)
  window.removeEventListener('keydown', onGlobalKeydown)
  window.removeEventListener('beforeunload', onBeforeUnload)
  window.removeEventListener('pagehide', onBeforeUnload)
  editor?.dispose()
  editor = null
})
</script>

<style scoped>
.page--wide { max-width: 1120px; }
.page-head {
  display: flex;
  align-items: flex-start;
  justify-content: space-between;
  gap: 16px;
  margin-bottom: 18px;
}
.page-head h1 {
  margin: 6px 0 8px;
  font-size: 28px;
  letter-spacing: -0.6px;
}
.page-head .sub {
  margin: 0;
  max-width: 42em;
  color: var(--muted);
  font-size: 13.5px;
  line-height: 1.65;
}
.page-actions {
  display: inline-flex;
  align-items: center;
  gap: 8px;
}
.sandbox-empty {
  display: flex;
  align-items: center;
  justify-content: space-between;
  gap: 12px;
  margin: 0 0 16px;
}
.sandbox { padding: 0; overflow: hidden; }
.io-label-actions {
  display: inline-flex;
  align-items: center;
  gap: 10px;
}
.runbar {
  display: flex;
  flex-wrap: wrap;
  align-items: center;
  gap: 10px;
  padding: 12px 14px;
  border-bottom: 1px solid var(--line);
}
.lang { width: min(240px, 100%); }
.snip {
  display: inline-flex;
  align-items: center;
  gap: 6px;
  min-width: 0;
}
.snip :deep(.app-select),
.snip > :first-child { width: min(140px, 36vw); }
.run-hint {
  margin-left: auto;
  font-size: 12px;
  color: var(--faint);
}
.submit {
  margin-left: auto;
  display: inline-flex;
  align-items: center;
  gap: 8px;
  background: var(--solid-bg, var(--brand));
  color: var(--solid-fg, #fff);
  border: 0;
}
.run-hint + .submit { margin-left: 0; }
.run-kbd {
  font: 10.5px/1 var(--font-mono, ui-monospace, monospace);
  padding: 2px 5px;
  border-radius: 5px;
  border: 1px solid color-mix(in srgb, #fff 28%, transparent);
  background: color-mix(in srgb, #000 18%, transparent);
  opacity: 0.9;
}
.submit:disabled { opacity: 0.45; }
.stdin-inline {
  flex: 1 1 140px;
  min-width: 120px;
  max-width: 220px;
  height: 34px;
  padding: 0 10px;
  border: 1px solid var(--line);
  border-radius: 9px;
  background: var(--surface-input, var(--panel));
  color: var(--ink);
  font-size: 12.5px;
}
.workspace {
  display: grid;
  grid-template-columns: minmax(0, 1.45fr) minmax(280px, 0.95fr);
  min-height: 480px;
}
.editor-pane { min-width: 0; border-right: 1px solid var(--line); }
.monaco-host { height: 520px; }
.io-pane {
  display: flex;
  flex-direction: column;
  padding: 12px;
  background: color-mix(in srgb, var(--bg) 55%, var(--panel));
  min-height: 0;
}
.io-block { display: flex; flex-direction: column; gap: 8px; min-height: 0; flex: 1; }
.io-label {
  display: inline-flex;
  align-items: center;
  gap: 8px;
  font-size: 12px;
  font-weight: 650;
  color: var(--ink2);
}
.model-pill {
  appearance: none;
  font: inherit;
  font-size: 10.5px;
  font-weight: 500;
  padding: 2px 7px;
  border-radius: 999px;
  border: 1px solid var(--line);
  background: var(--surface-soft);
  color: var(--muted);
  max-width: 140px;
  overflow: hidden;
  text-overflow: ellipsis;
  white-space: nowrap;
  cursor: pointer;
}
.model-pill:hover {
  color: var(--ink);
  border-color: color-mix(in srgb, var(--brand) 35%, var(--line));
}
.model-pill[data-ok='1'] {
  border-color: color-mix(in srgb, #1f8a5b 35%, var(--line));
  color: #1f8a5b;
}
.io-label-row {
  display: flex;
  align-items: center;
  justify-content: space-between;
  gap: 8px;
}
.linkish {
  border: 0;
  background: transparent;
  color: var(--muted);
  font-size: 12px;
  cursor: pointer;
}
.linkish:hover { color: var(--ink); }
.chat-list {
  flex: 1;
  min-height: 180px;
  overflow: auto;
  padding: 10px;
  border: 1px solid var(--line);
  border-radius: 10px;
  background: var(--panel);
  display: flex;
  flex-direction: column;
  gap: 8px;
}
.chat-bubble {
  max-width: 95%;
  padding: 8px 10px;
  border-radius: 10px;
  font-size: 12.5px;
  line-height: 1.55;
  white-space: pre-wrap;
  word-break: break-word;
}
.chat-bubble p { margin: 0; }
.chat-bubble.is-user {
  align-self: flex-end;
  background: color-mix(in srgb, var(--brand) 16%, var(--panel));
  color: var(--ink);
}
.chat-bubble.is-ai {
  align-self: flex-start;
  background: var(--surface-soft);
  color: var(--ink2);
  border: 1px solid var(--line);
}
.chat-bubble.is-pending { color: var(--muted); }
.chat-tag {
  display: inline-block;
  margin-top: 6px;
  font-size: 10.5px;
  color: var(--faint);
}
.chat-composer {
  display: grid;
  grid-template-columns: minmax(0, 1fr) auto;
  gap: 8px;
  align-items: end;
}
.chat-composer textarea {
  width: 100%;
  min-height: 56px;
  padding: 8px 10px;
  border: 1px solid var(--line);
  border-radius: 10px;
  background: var(--panel);
  color: var(--ink);
  font-size: 12.5px;
  resize: vertical;
}
.chat-send { margin-left: 0; min-width: 64px; height: 36px; }
.chat-err {
  margin: 0;
  font-size: 12px;
  color: var(--danger, #c0392f);
}
.verdict {
  font-size: 11.5px;
  font-weight: 700;
  padding: 2px 8px;
  border-radius: 999px;
  background: var(--surface-soft);
  color: var(--muted);
}
.verdict[data-v='OK'],
.verdict[data-v='AC'] {
  background: color-mix(in srgb, #1f8a5b 16%, var(--panel));
  color: #1f8a5b;
}
.verdict[data-v='CE'],
.verdict[data-v='RE'],
.verdict[data-v='TLE'],
.verdict[data-v='SYSTEM_ERROR'] {
  background: color-mix(in srgb, #c0392f 14%, var(--panel));
  color: #c0392f;
}

.out-win {
  position: fixed;
  z-index: 220;
  display: flex;
  flex-direction: column;
  overflow: hidden;
  border: 1px solid var(--line);
  border-radius: 14px;
  background: var(--panel);
  color: var(--ink);
  box-shadow: var(--shadow-lg), 0 20px 48px -28px rgba(10, 12, 20, 0.5);
  min-width: 280px;
  min-height: 160px;
}
.out-win.is-dragging,
.out-win.is-resizing { user-select: none; }
.out-win__head {
  flex: none;
  display: flex;
  align-items: center;
  justify-content: space-between;
  gap: 10px;
  padding: 10px 10px 10px 14px;
  border-bottom: 1px solid var(--line);
  cursor: grab;
  user-select: none;
}
.out-win.is-dragging .out-win__head { cursor: grabbing; }
.out-win__title {
  display: inline-flex;
  align-items: center;
  gap: 8px;
  font-size: 13.5px;
  font-weight: 650;
}
.out-win__busy { font-size: 12px; color: var(--muted); font-weight: 500; }
.out-win__actions {
  display: inline-flex;
  align-items: center;
  gap: 4px;
}
.out-win__clear {
  height: 28px;
  padding: 0 8px;
  border: 1px solid transparent;
  border-radius: 8px;
  background: transparent;
  color: var(--muted);
  font-size: 12px;
  cursor: pointer;
}
.out-win__clear:hover,
.out-win__close:hover {
  background: var(--surface-chip);
  color: var(--ink);
  border-color: var(--line);
}
.out-win__close {
  width: 28px;
  height: 28px;
  border: 1px solid transparent;
  border-radius: 8px;
  background: transparent;
  color: var(--muted);
  display: grid;
  place-items: center;
  cursor: pointer;
}
.out-win__body {
  flex: 1;
  min-height: 0;
  margin: 0;
  padding: 12px 14px;
  overflow: auto;
  font: 12.5px/1.55 IBM Plex Mono, ui-monospace, monospace;
  white-space: pre-wrap;
  word-break: break-word;
  color: var(--ink2);
  background: color-mix(in srgb, var(--bg) 45%, var(--panel));
}
.out-win__body.err { color: var(--danger, #c0392f); }
.out-edge {
  position: absolute;
  z-index: 3;
  touch-action: none;
}
.out-edge--n,
.out-edge--s {
  left: 10px;
  right: 10px;
  height: 8px;
}
.out-edge--e,
.out-edge--w {
  top: 10px;
  bottom: 10px;
  width: 8px;
}
.out-edge--n { top: -3px; cursor: ns-resize; }
.out-edge--s { bottom: -3px; cursor: ns-resize; }
.out-edge--e { right: -3px; cursor: ew-resize; }
.out-edge--w { left: -3px; cursor: ew-resize; }
.out-edge--ne,
.out-edge--nw,
.out-edge--se,
.out-edge--sw {
  width: 14px;
  height: 14px;
}
.out-edge--ne { top: -4px; right: -4px; cursor: nesw-resize; }
.out-edge--nw { top: -4px; left: -4px; cursor: nwse-resize; }
.out-edge--se { bottom: -4px; right: -4px; cursor: nwse-resize; }
.out-edge--sw { bottom: -4px; left: -4px; cursor: nesw-resize; }
.chat-empty {
  margin: auto;
  display: flex;
  flex-direction: column;
  align-items: center;
  gap: 8px;
  color: var(--faint);
  font-size: 12.5px;
  text-align: center;
}
.chat-empty :deep(a),
.chat-setup {
  color: var(--brand);
  text-decoration: none;
}
.chat-empty :deep(a):hover,
.chat-setup:hover { text-decoration: underline; }

@media (max-width: 900px) {
  .workspace { grid-template-columns: 1fr; }
  .editor-pane { border-right: 0; border-bottom: 1px solid var(--line); }
  .monaco-host { height: 360px; }
  .submit { margin-left: 0; }
  .stdin-inline { max-width: none; }
}
</style>
