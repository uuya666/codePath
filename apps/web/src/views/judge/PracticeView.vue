<template>
  <div class="page page--wide">
    <JudgeTabs />

    <header class="page-head">
      <div>
        <h1>练习沙箱</h1>
        <p class="sub">在隔离沙箱里写代码、喂标准输入、看运行输出。不记提交、不比对题库答案。</p>
      </div>
      <div class="page-actions">
        <RouterLink class="btn ghost" to="/problems">去题库</RouterLink>
      </div>
    </header>

    <section class="sandbox panel panel--solid">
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
          @click="run"
        >
          {{ running ? '运行中…' : '运行' }}
        </button>
      </div>

      <div class="workspace">
        <div class="editor-pane">
          <div ref="editorEl" class="monaco-host" />
        </div>
        <aside class="io-pane">
          <div class="io-block chat-block">
            <div class="io-label-row">
              <span class="io-label">AI 对话</span>
              <button v-if="chat.length" class="linkish" type="button" @click="clearChat">清空</button>
            </div>
            <div ref="chatListEl" class="chat-list">
              <p v-if="!chat.length" class="chat-empty">问代码问题、报错原因或改写建议</p>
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
                :disabled="asking || !chatInput.trim()"
                @click="askAi"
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
        :class="{ 'is-dragging': outDragging }"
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
          <button class="out-win__close" type="button" aria-label="关闭输出窗口" @pointerdown.stop @click="outputOpen = false">
            <AppIcon name="close" :size="14" />
          </button>
        </header>
        <pre class="out-win__body" :class="{ err: isErrorVerdict }">{{ outputText }}</pre>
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
import { useThemeStore } from '../../stores/theme'

type PracticeResult = {
  verdict: string
  stdout?: string
  message?: string
  timeMs?: number
  sandbox?: string
}

const LANG_KEY = 'codepath.practice.language'
const auth = useAuthStore()
const plugins = usePluginsStore()
const { isDark } = storeToRefs(useThemeStore())
function monacoTheme() {
  return isDark.value ? 'vs-dark' : 'vs'
}

const language = ref((() => {
  try {
    return localStorage.getItem(LANG_KEY) || 'python'
  } catch {
    return 'python'
  }
})())

const languageOptions = computed(() =>
  plugins.enabledLanguages.map((p) => ({
    value: p.language!,
    label: p.runnable ? `${p.name} · 沙箱` : `${p.name} · 仅编辑`,
  })),
)

const canRunCurrent = computed(() =>
  plugins.runnableLanguages.some((p) => p.language === language.value),
)

const code = ref('')
const stdin = ref('')
const running = ref(false)
const result = ref<PracticeResult | null>(null)
const dirty = ref(false)
const snippetId = ref('')
const chatInput = ref('')
const asking = ref(false)
const chatError = ref('')
const chat = ref<{ role: 'user' | 'ai'; text: string; template?: boolean }[]>([])
const chatListEl = ref<HTMLElement | null>(null)
const editorEl = ref<HTMLElement | null>(null)
const outputOpen = ref(false)
const outDragging = ref(false)
const outX = ref(0)
const outY = ref(0)
const outW = ref(420)
const outH = ref(280)
let editor: Monaco.editor.IStandaloneCodeEditor | null = null
let monacoApi: typeof Monaco | null = null

const outWinStyle = computed(() => ({
  left: `${outX.value}px`,
  top: `${outY.value}px`,
  width: `${outW.value}px`,
  height: `${outH.value}px`,
}))

function placeOutputWindow() {
  outW.value = Math.min(460, window.innerWidth - 24)
  outH.value = Math.min(320, window.innerHeight - 24)
  outX.value = Math.max(12, window.innerWidth - outW.value - 24)
  outY.value = Math.max(12, window.innerHeight - outH.value - 24)
}

function openOutputWindow() {
  if (!outputOpen.value) placeOutputWindow()
  outputOpen.value = true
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
    outX.value = Math.min(Math.max(8, originX + (ev.clientX - startX)), window.innerWidth - 80)
    outY.value = Math.min(Math.max(8, originY + (ev.clientY - startY)), window.innerHeight - 48)
  }
  const onUp = () => {
    outDragging.value = false
    window.removeEventListener('pointermove', onMove)
    window.removeEventListener('pointerup', onUp)
  }
  window.addEventListener('pointermove', onMove)
  window.addEventListener('pointerup', onUp)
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
}

function onChatKeydown(e: KeyboardEvent) {
  if (e.key === 'Enter' && !e.shiftKey) {
    e.preventDefault()
    void askAi()
  }
}

async function askAi() {
  const q = chatInput.value.trim()
  if (!q || asking.value) return
  if (!auth.token) {
    chatError.value = '请先登录后再使用 AI 对话'
    return
  }
  chatError.value = ''
  chat.value.push({ role: 'user', text: q })
  chatInput.value = ''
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
  } catch (e: any) {
    chatError.value = e?.message || 'AI 对话失败'
  } finally {
    asking.value = false
    await scrollChat()
  }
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
    })
  } else {
    monacoApi.editor.setModelLanguage(editor.getModel()!, monacoLanguageId(language.value))
    editor.setValue(code.value)
    applyEditorPlugins()
  }
}

function resetTemplate() {
  code.value = languageTemplate(language.value || 'python')
  dirty.value = false
  snippetId.value = ''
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
  try {
    localStorage.setItem(LANG_KEY, language.value)
  } catch {
    /* ignore */
  }
  snippetId.value = ''
  if (!dirty.value || confirm('切换语言将加载该语言模板，是否继续？')) {
    resetTemplate()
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
  }
}

watch(isDark, () => {
  monacoApi?.editor.setTheme(monacoTheme())
})

watch(
  () => plugins.enabledIds.slice(),
  () => {
    const stillOk = languageOptions.value.some((o) => o.value === language.value)
    if (!stillOk && languageOptions.value[0]) {
      language.value = languageOptions.value[0].value
      resetTemplate()
    } else {
      applyEditorPlugins()
    }
  },
)

onMounted(async () => {
  if (!languageOptions.value.some((o) => o.value === language.value) && languageOptions.value[0]) {
    language.value = languageOptions.value[0].value
  }
  if (!code.value) code.value = languageTemplate(language.value)
  await ensureEditor()
})

onUnmounted(() => {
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
.sandbox { padding: 0; overflow: hidden; }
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
  background: var(--solid-bg, var(--brand));
  color: var(--solid-fg, #fff);
  border: 0;
}
.run-hint + .submit { margin-left: 0; }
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
  font-size: 12px;
  font-weight: 650;
  color: var(--ink2);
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
.chat-empty {
  margin: auto;
  color: var(--faint);
  font-size: 12.5px;
  text-align: center;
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
.out-win.is-dragging { user-select: none; }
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
.out-win__close:hover {
  background: var(--surface-chip);
  color: var(--ink);
  border-color: var(--line);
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

@media (max-width: 900px) {
  .workspace { grid-template-columns: 1fr; }
  .editor-pane { border-right: 0; border-bottom: 1px solid var(--line); }
  .monaco-host { height: 360px; }
  .submit { margin-left: 0; }
  .stdin-inline { max-width: none; }
}
</style>
