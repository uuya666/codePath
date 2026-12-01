import { defineStore } from 'pinia'
import { computed, ref } from 'vue'
import { http } from '../api/http'

export type AiModelView = {
  enabled: boolean
  baseUrl: string
  model: string
  apiKeyConfigured: boolean
  apiKeyMasked: string
  forcedOff: boolean
  usable: boolean
  hint: string
}

export type AiModelPreset = {
  id: string
  name: string
  desc: string
  baseUrl: string
  model: string
  docsUrl?: string
  models: string[]
}

export const AI_MODEL_PRESETS: AiModelPreset[] = [
  {
    id: 'openai',
    name: 'OpenAI',
    desc: '官方兼容接口',
    baseUrl: 'https://api.openai.com/v1',
    model: 'gpt-4o-mini',
    docsUrl: 'https://platform.openai.com/docs/models',
    models: ['gpt-4o-mini', 'gpt-4o', 'gpt-4.1-mini', 'o4-mini'],
  },
  {
    id: 'deepseek',
    name: 'DeepSeek',
    desc: '性价比对话模型',
    baseUrl: 'https://api.deepseek.com/v1',
    model: 'deepseek-chat',
    docsUrl: 'https://api-docs.deepseek.com/',
    models: ['deepseek-chat', 'deepseek-reasoner'],
  },
  {
    id: 'siliconflow',
    name: '硅基流动',
    desc: 'OpenAI 兼容聚合',
    baseUrl: 'https://api.siliconflow.cn/v1',
    model: 'deepseek-ai/DeepSeek-V3',
    docsUrl: 'https://docs.siliconflow.cn/',
    models: [
      'deepseek-ai/DeepSeek-V3',
      'deepseek-ai/DeepSeek-R1',
      'Qwen/Qwen2.5-72B-Instruct',
      'THUDM/glm-4-9b-chat',
    ],
  },
  {
    id: 'ollama',
    name: 'Ollama',
    desc: '本机本地推理',
    baseUrl: 'http://127.0.0.1:11434/v1',
    model: 'llama3.2',
    docsUrl: 'https://ollama.com/library',
    models: ['llama3.2', 'qwen2.5', 'deepseek-r1', 'mistral'],
  },
  {
    id: 'custom',
    name: '自定义',
    desc: '任意 OpenAI 兼容端点',
    baseUrl: 'https://api.openai.com/v1',
    model: 'gpt-4o-mini',
    models: [],
  },
]

export type SettingsSection = 'theme' | 'model' | 'plugins'

/* —— API Key 只存本机 ——
   服务端只把它放在内存里（AiRuntimeSettings 不写盘），重启就没了；
   浏览器这边用 localStorage 明文存一份，换设备/换浏览器需要重新填。
   命名沿用主题那套 `codepath.*` 前缀。 */
const LOCAL_KEY_STORE = 'codepath.ai.key'

export function readLocalApiKey(): string {
  try {
    return localStorage.getItem(LOCAL_KEY_STORE) || ''
  } catch {
    // 隐私模式 / 禁用存储：当作没有本地 key，退化成只用服务端
    return ''
  }
}

export function writeLocalApiKey(key: string) {
  try {
    const v = key.trim()
    if (v) localStorage.setItem(LOCAL_KEY_STORE, v)
    else localStorage.removeItem(LOCAL_KEY_STORE)
  } catch {
    /* 存不进去不影响本次会话，只是下次要重填 */
  }
}

/* —— 最近用过的模型名 ——
   只存名字（不含 key），下拉列表里置顶成「最近使用」一组。
   跨供应商共用一份：模型名基本唯一，重名也不影响「填进输入框」这件事。 */
const LOCAL_RECENT_MODELS = 'codepath.ai.recentModels'
const RECENT_LIMIT = 4

export function readRecentModels(): string[] {
  try {
    const raw = localStorage.getItem(LOCAL_RECENT_MODELS)
    if (!raw) return []
    const parsed: unknown = JSON.parse(raw)
    if (!Array.isArray(parsed)) return []
    return parsed
      .filter((m): m is string => typeof m === 'string' && !!m.trim())
      .slice(0, RECENT_LIMIT)
  } catch {
    // JSON 坏了或被禁用存储：当作没有历史
    return []
  }
}

/** 写入并返回最新列表，调用方直接赋给响应式变量，省一次读 */
export function pushRecentModel(model: string): string[] {
  const v = model.trim()
  const prev = readRecentModels()
  if (!v) return prev
  const next = [v, ...prev.filter((m) => m !== v)].slice(0, RECENT_LIMIT)
  try {
    localStorage.setItem(LOCAL_RECENT_MODELS, JSON.stringify(next))
  } catch {
    /* 隐私模式下写不进去：本会话内仍然生效 */
  }
  return next
}

export const useSettingsStore = defineStore('settings', () => {
  const pickerOpen = ref(false)
  const section = ref<SettingsSection>('model')
  const loading = ref(false)
  const saving = ref(false)
  const testing = ref(false)
  const error = ref('')
  const ai = ref<AiModelView | null>(null)

  const label = computed(() => '设置')

  function openPicker(next: SettingsSection = 'model') {
    section.value = next
    pickerOpen.value = true
  }

  function closePicker() {
    pickerOpen.value = false
  }

  function setSection(next: SettingsSection) {
    section.value = next
  }

  async function loadAiModel() {
    loading.value = true
    error.value = ''
    try {
      const { data } = await http.get<AiModelView>('/settings/ai-model')
      ai.value = data
      /* 服务端只在内存里留 key，重启后就是空的；本机存着就顺手补发一次，
         否则用户得先打开设置点一次保存，模型才恢复可用。补发失败不抛，
         面板照常打开，用户还能手动保存。 */
      const local = readLocalApiKey()
      if (local && !data.apiKeyConfigured) {
        try {
          const { data: next } = await http.put<AiModelView>('/settings/ai-model', {
            enabled: true,
            baseUrl: data.baseUrl,
            model: data.model,
            apiKey: local,
          })
          ai.value = next
          return next
        } catch {
          /* 忽略：保留服务端返回的原状态 */
        }
      }
      return data
    } catch (e: any) {
      error.value = e?.message || '加载模型设置失败'
      throw e
    } finally {
      loading.value = false
    }
  }

  async function saveAiModel(payload: {
    enabled: boolean
    baseUrl: string
    model: string
    apiKey: string
  }) {
    saving.value = true
    error.value = ''
    try {
      /* 用户没改密钥时草稿里是服务端给的掩码，那不是真 key，不能写进本地存储 */
      const masked = ai.value?.apiKeyMasked || ''
      if (payload.apiKey !== masked) writeLocalApiKey(payload.apiKey)
      const { data } = await http.put<AiModelView>('/settings/ai-model', payload)
      ai.value = data
      return data
    } catch (e: any) {
      error.value = e?.message || '保存失败'
      throw e
    } finally {
      saving.value = false
    }
  }

  async function resetAiModel() {
    saving.value = true
    error.value = ''
    try {
      const { data } = await http.post<AiModelView>('/settings/ai-model/reset')
      ai.value = data
      // 恢复默认 = 不再使用本机那把 key，本地也一起清掉，否则下次打开又会回填它
      writeLocalApiKey('')
      return data
    } catch (e: any) {
      error.value = e?.message || '重置失败'
      throw e
    } finally {
      saving.value = false
    }
  }

  async function testAiModel() {
    testing.value = true
    error.value = ''
    try {
      const { data } = await http.post<{
        ok: boolean
        message?: string
        latencyMs?: number
        model?: string
        preview?: string
      }>('/settings/ai-model/test')
      return data
    } catch (e: any) {
      error.value = e?.message || '连通性测试失败'
      throw e
    } finally {
      testing.value = false
    }
  }

  return {
    pickerOpen,
    section,
    loading,
    saving,
    testing,
    error,
    ai,
    label,
    openPicker,
    closePicker,
    setSection,
    loadAiModel,
    saveAiModel,
    resetAiModel,
    testAiModel,
  }
})
