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
