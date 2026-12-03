import { defineStore } from 'pinia'
import { computed, ref, watch } from 'vue'
import { monacoLanguageId } from '../lib/editorPlugins'
import type { IconName } from '../components/iconNames'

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
  /** 语言包的字母标记，1~3 个字符；工具插件不用 */
  mark?: string
  /** 语言包的识别色，只用来调底/边/字三档色阶，见 LangMark */
  accent?: string
  /** 工具插件的图标名 */
  icon?: IconName
}

const STORAGE_KEY = 'cp_plugins_v1'

export const EDITOR_PLUGINS: EditorPlugin[] = [
  {
    id: 'lang-python',
    mark: 'Py',
    accent: '#3776ab',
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
    mark: 'Jv',
    accent: '#e76f00',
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
    mark: 'C++',
    accent: '#00599c',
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
    mark: 'JS',
    accent: '#d8b422',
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
    mark: 'TS',
    accent: '#3178c6',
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
    mark: 'Go',
    accent: '#00a7d0',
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
    mark: 'Rs',
    accent: '#c2410c',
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
    mark: 'SQL',
    accent: '#d97706',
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
    mark: 'C#',
    accent: '#7a3fa8',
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
    mark: 'Kt',
    accent: '#7f52ff',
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
    mark: 'PHP',
    accent: '#6b6fb0',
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
    mark: 'Rb',
    accent: '#cc342d',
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
    mark: 'Sw',
    accent: '#ef5138',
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
    icon: 'format',
    name: '基础格式化',
    desc: '整理缩进、行尾空白；支持手动格式化与运行前格式化',
    kind: 'tool',
    tag: '工具',
    version: '1.1.0',
    author: 'CodePath',
  },
  {
    id: 'tool-snippets',
    icon: 'snippet',
    name: '代码片段',
    desc: '在练习沙箱与题库编辑器快速插入当前语言常用片段',
    kind: 'tool',
    tag: '工具',
    version: '1.1.0',
    author: 'CodePath',
  },
  {
    id: 'tool-minimap',
    icon: 'minimap',
    name: '代码缩略图',
    desc: '编辑器右侧显示代码鸟瞰图',
    kind: 'tool',
    tag: '工具',
    version: '1.0.0',
    author: 'CodePath',
  },
  {
    id: 'tool-word-wrap',
    icon: 'wrap',
    name: '自动换行',
    desc: '长行在编辑器内自动折行',
    kind: 'tool',
    tag: '工具',
    version: '1.0.0',
    author: 'CodePath',
  },
  {
    id: 'tool-bracket-color',
    icon: 'brackets',
    name: '括号着色',
    desc: '彩虹括号，便于匹配嵌套结构',
    kind: 'tool',
    tag: '工具',
    version: '1.0.0',
    author: 'CodePath',
  },
  {
    id: 'tool-sticky-scroll',
    icon: 'sticky',
    name: '粘性滚动',
    desc: '滚动时固定显示当前作用域标题',
    kind: 'tool',
    tag: '工具',
    version: '1.0.0',
    author: 'CodePath',
  },
  {
    id: 'tool-whitespace',
    icon: 'whitespace',
    name: '显示空白',
    desc: '在边界处显示空格与制表符，方便对齐排查',
    kind: 'tool',
    tag: '工具',
    version: '1.0.0',
    author: 'CodePath',
  },
  {
    id: 'tool-wheel-zoom',
    icon: 'zoom',
    name: '滚轮缩放',
    desc: '按住 Ctrl / ⌘ 滚动鼠标滚轮缩放编辑器字号',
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
      renderWhitespace: (isEnabled('tool-whitespace') ? 'boundary' : 'none') as 'boundary' | 'none',
      mouseWheelZoom: isEnabled('tool-wheel-zoom'),
      /* 滚动条与全站一致：8px 细条，圆角靠 main.css 里 .scrollbar > .slider 的 border-radius，
         关掉默认的滚动阴影，免得在玻璃窗口上多出一圈灰边 */
      scrollbar: { verticalScrollbarSize: 8, horizontalScrollbarSize: 8, useShadows: false },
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
