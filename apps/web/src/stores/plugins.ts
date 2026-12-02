import { defineStore } from 'pinia'
import { computed, ref, watch } from 'vue'
import { monacoLanguageId } from '../lib/editorPlugins'

export type PluginKind = 'language' | 'tool'
export type PluginLang =
  | 'python'
  | 'java'
  | 'cpp'
  | 'javascript'
  | 'typescript'
  | 'go'
  | 'rust'
  | 'sql'
  | 'csharp'
  | 'kotlin'
  | 'php'
  | 'ruby'
  | 'swift'

export type EditorPlugin = {
  id: string
  name: string
  desc: string
  kind: PluginKind
  language?: PluginLang
  runnable?: boolean
  monaco?: string
  tag?: string
  version?: string
  author?: string
}

const STORAGE_KEY = 'cp_plugins_v1'

export const EDITOR_PLUGINS: EditorPlugin[] = [
  {
    id: 'lang-python',
    name: 'Python',
    desc: 'CPython 语法高亮、模板片段与练习沙箱运行',
    kind: 'language',
    language: 'python',
    runnable: true,
    monaco: 'python',
    tag: '沙箱',
    version: '1.2.0',
    author: 'CodePath',
  },
  {
    id: 'lang-java',
    name: 'Java',
    desc: 'Java 17 语法高亮、模板片段与练习沙箱运行',
    kind: 'language',
    language: 'java',
    runnable: true,
    monaco: 'java',
    tag: '沙箱',
    version: '1.2.0',
    author: 'CodePath',
  },
  {
    id: 'lang-cpp',
    name: 'C++',
    desc: 'C++17 语法高亮、模板片段与练习沙箱运行',
    kind: 'language',
    language: 'cpp',
    runnable: true,
    monaco: 'cpp',
    tag: '沙箱',
    version: '1.2.0',
    author: 'CodePath',
  },
  {
    id: 'lang-javascript',
    name: 'JavaScript',
    desc: 'Node.js 语法高亮、模板片段与练习沙箱 / 判题运行',
    kind: 'language',
    language: 'javascript',
    runnable: true,
    monaco: 'javascript',
    tag: '沙箱',
    version: '1.1.0',
    author: 'CodePath',
  },
  {
    id: 'lang-typescript',
    name: 'TypeScript',
    desc: 'TS 语法高亮与类型着色（编辑预览）',
    kind: 'language',
    language: 'typescript',
    runnable: false,
    monaco: 'typescript',
    tag: '编辑',
    version: '1.0.1',
    author: 'CodePath',
  },
  {
    id: 'lang-go',
    name: 'Go',
    desc: 'Go 语法高亮、模板片段与练习沙箱 / 判题运行',
    kind: 'language',
    language: 'go',
    runnable: true,
    monaco: 'go',
    tag: '沙箱',
    version: '1.1.0',
    author: 'CodePath',
  },
  {
    id: 'lang-rust',
    name: 'Rust',
    desc: 'Rust 语法高亮、模板片段与练习沙箱 / 判题运行',
    kind: 'language',
    language: 'rust',
    runnable: true,
    monaco: 'rust',
    tag: '沙箱',
    version: '1.1.0',
    author: 'CodePath',
  },
  {
    id: 'lang-sql',
    name: 'SQL',
    desc: 'SQL 关键字高亮与查询片段',
    kind: 'language',
    language: 'sql',
    runnable: false,
    monaco: 'sql',
    tag: '编辑',
    version: '1.0.0',
    author: 'CodePath',
  },
  {
    id: 'lang-csharp',
    name: 'C#',
    desc: 'C#（Mono）语法高亮、模板片段与练习沙箱 / 判题运行',
    kind: 'language',
    language: 'csharp',
    runnable: true,
    monaco: 'csharp',
    tag: '沙箱',
    version: '1.1.0',
    author: 'CodePath',
  },
  {
    id: 'lang-kotlin',
    name: 'Kotlin',
    desc: 'Kotlin（kotlinc + JVM）语法高亮、模板片段与练习沙箱 / 判题运行',
    kind: 'language',
    language: 'kotlin',
    runnable: true,
    monaco: monacoLanguageId('kotlin'),
    tag: '沙箱',
    version: '1.1.0',
    author: 'CodePath',
  },
  {
    id: 'lang-php',
    name: 'PHP',
    desc: 'PHP 语法高亮（编辑预览）',
    kind: 'language',
    language: 'php',
    runnable: false,
    monaco: 'php',
    tag: '编辑',
    version: '1.0.0',
    author: 'CodePath',
  },
  {
    id: 'lang-ruby',
    name: 'Ruby',
    desc: 'Ruby 语法高亮（编辑预览）',
    kind: 'language',
    language: 'ruby',
    runnable: false,
    monaco: 'ruby',
    tag: '编辑',
    version: '1.0.0',
    author: 'CodePath',
  },
  {
    id: 'lang-swift',
    name: 'Swift',
    desc: 'Swift 语法高亮（编辑预览）',
    kind: 'language',
    language: 'swift',
    runnable: false,
    monaco: 'swift',
    tag: '编辑',
    version: '1.0.0',
    author: 'CodePath',
  },
  {
    id: 'tool-format',
    name: '基础格式化',
    desc: '整理缩进、行尾空白；支持手动格式化与运行前格式化',
    kind: 'tool',
    tag: '工具',
    version: '1.1.0',
    author: 'CodePath',
  },
  {
    id: 'tool-snippets',
    name: '代码片段',
    desc: '在练习沙箱与题库编辑器快速插入当前语言常用片段',
    kind: 'tool',
    tag: '工具',
    version: '1.1.0',
    author: 'CodePath',
  },
  {
    id: 'tool-minimap',
    name: '代码缩略图',
    desc: '编辑器右侧显示代码鸟瞰图',
    kind: 'tool',
    tag: '工具',
    version: '1.0.0',
    author: 'CodePath',
  },
  {
    id: 'tool-word-wrap',
    name: '自动换行',
    desc: '长行在编辑器内自动折行',
    kind: 'tool',
    tag: '工具',
    version: '1.0.0',
    author: 'CodePath',
  },
  {
    id: 'tool-bracket-color',
    name: '括号着色',
    desc: '彩虹括号，便于匹配嵌套结构',
    kind: 'tool',
    tag: '工具',
    version: '1.0.0',
    author: 'CodePath',
  },
  {
    id: 'tool-sticky-scroll',
    name: '粘性滚动',
    desc: '滚动时固定显示当前作用域标题',
    kind: 'tool',
    tag: '工具',
    version: '1.0.0',
    author: 'CodePath',
  },
]

const DEFAULT_ENABLED = [
  'lang-python',
  'lang-java',
  'lang-cpp',
  'tool-format',
  'tool-snippets',
]

function loadEnabled(): string[] {
  try {
    const raw = localStorage.getItem(STORAGE_KEY)
    if (!raw) return [...DEFAULT_ENABLED]
    const parsed = JSON.parse(raw)
    if (!Array.isArray(parsed)) return [...DEFAULT_ENABLED]
    const valid = new Set(EDITOR_PLUGINS.map((p) => p.id))
    const ids = parsed.filter((id) => typeof id === 'string' && valid.has(id))
    return ids.length ? ids : [...DEFAULT_ENABLED]
  } catch {
    return [...DEFAULT_ENABLED]
  }
}

export const usePluginsStore = defineStore('plugins', () => {
  const enabledIds = ref<string[]>(loadEnabled())
  const busyId = ref<string | null>(null)

  const enabledSet = computed(() => new Set(enabledIds.value))
  const languagePlugins = computed(() => EDITOR_PLUGINS.filter((p) => p.kind === 'language'))
  const toolPlugins = computed(() => EDITOR_PLUGINS.filter((p) => p.kind === 'tool'))
  const enabledCount = computed(() => enabledIds.value.length)
  const languageEnabledCount = computed(
    () => languagePlugins.value.filter((p) => enabledSet.value.has(p.id)).length,
  )

  const enabledLanguages = computed(() =>
    languagePlugins.value.filter((p) => enabledSet.value.has(p.id)),
  )

  const runnableLanguages = computed(() =>
    enabledLanguages.value.filter((p) => p.runnable),
  )

  function isEnabled(id: string) {
    return enabledSet.value.has(id)
  }

  function getPlugin(id: string) {
    return EDITOR_PLUGINS.find((p) => p.id === id)
  }

  function setEnabled(id: string, on: boolean) {
    const set = new Set(enabledIds.value)
    if (on) set.add(id)
    else set.delete(id)
    const stillRunnable = EDITOR_PLUGINS.some((p) => p.runnable && set.has(p.id))
    if (!stillRunnable && getPlugin(id)?.runnable) {
      return false
    }
    if (!on && set.size === 0) return false
    enabledIds.value = [...set]
    return true
  }

  /** 带短暂“安装/卸载”反馈 */
  async function toggleWithFeedback(id: string) {
    if (busyId.value) return
    const next = !isEnabled(id)
    busyId.value = id
    await new Promise((r) => setTimeout(r, 220))
    const ok = setEnabled(id, next)
    busyId.value = null
    return ok
  }

  function toggle(id: string) {
    return setEnabled(id, !isEnabled(id))
  }

  function enableAllLanguages() {
    const next = new Set(enabledIds.value)
    for (const p of EDITOR_PLUGINS) {
      if (p.kind === 'language') next.add(p.id)
    }
    enabledIds.value = [...next]
  }

  function enableSandboxOnly() {
    const next = new Set(enabledIds.value.filter((id) => getPlugin(id)?.kind === 'tool'))
    for (const p of EDITOR_PLUGINS) {
      if (p.runnable) next.add(p.id)
    }
    enabledIds.value = [...next]
  }

  function resetDefaults() {
    enabledIds.value = [...DEFAULT_ENABLED]
  }

  function editorOptions() {
    return {
      minimap: { enabled: isEnabled('tool-minimap') },
      wordWrap: (isEnabled('tool-word-wrap') ? 'on' : 'off') as 'on' | 'off',
      bracketPairColorization: { enabled: isEnabled('tool-bracket-color') },
      stickyScroll: { enabled: isEnabled('tool-sticky-scroll') },
    }
  }

  watch(
    enabledIds,
    (ids) => {
      try {
        localStorage.setItem(STORAGE_KEY, JSON.stringify(ids))
      } catch {
        /* ignore */
      }
    },
    { deep: true },
  )

  return {
    enabledIds,
    busyId,
    enabledCount,
    languageEnabledCount,
    languagePlugins,
    toolPlugins,
    enabledLanguages,
    runnableLanguages,
    isEnabled,
    getPlugin,
    setEnabled,
    toggle,
    toggleWithFeedback,
    enableAllLanguages,
    enableSandboxOnly,
    resetDefaults,
    editorOptions,
  }
})
