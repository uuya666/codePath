<template>
  <Teleport to="body">
    <Transition name="sp">
      <div
        v-if="settings.pickerOpen"
        class="sp-root"
        role="presentation"
        @keydown.esc.prevent="settings.closePicker()"
      >
        <button class="sp-backdrop" type="button" aria-label="关闭配置" @click="settings.closePicker()" />
        <section
          class="sp-panel"
          role="dialog"
          aria-modal="true"
          aria-labelledby="sp-title"
          tabindex="-1"
          ref="panelEl"
        >
          <header class="sp-head">
            <h2 id="sp-title">设置</h2>
            <button class="sp-close" type="button" aria-label="关闭" @click="settings.closePicker()">
              <AppIcon name="close" :size="15" />
            </button>
          </header>

          <div class="sp-sections" role="tablist" aria-label="设置分区">
            <button
              type="button"
              role="tab"
              class="sp-section"
              :class="{ on: settings.section === 'theme' }"
              :aria-selected="settings.section === 'theme'"
              @click="settings.setSection('theme')"
            >
              <AppIcon name="palette" :size="14" />
              主题
            </button>
            <button
              type="button"
              role="tab"
              class="sp-section"
              :class="{ on: settings.section === 'plugins' }"
              :aria-selected="settings.section === 'plugins'"
              @click="settings.setSection('plugins')"
            >
              <AppIcon name="code" :size="14" />
              插件
            </button>
            <button
              type="button"
              role="tab"
              class="sp-section"
              :class="{ on: settings.section === 'model' }"
              :aria-selected="settings.section === 'model'"
              @click="settings.setSection('model')"
            >
              <AppIcon name="settings" :size="14" />
              模型
            </button>
          </div>

          <div v-show="settings.section === 'theme'" class="sp-body sp-body--theme">
            <ThemePicker :active="settings.pickerOpen && settings.section === 'theme'" />
          </div>

          <div v-show="settings.section === 'plugins'" class="sp-body sp-body--plugins">
            <PluginsPanel />
          </div>

          <div v-show="settings.section === 'model'" class="sp-body">
            <div v-if="!auth.token" class="notice notice--err">
              <div class="row">
                <span>登录后才能配置模型。</span>
                <RouterLink class="btn ghost sm" to="/login" @click="settings.closePicker()">去登录</RouterLink>
              </div>
            </div>
            <div v-else-if="settings.ai?.forcedOff" class="notice notice--err">
              环境变量强制关闭了真实模型（CODEPATH_OPENAI_ENABLED=false）。
            </div>

            <template v-else>
              <!-- 供应商 -->
              <div class="field-head">
                <label class="field-label" for="sp-provider">
                  供应商
                  <span class="field-hint">（仅支持 OpenAI 兼容协议 API）</span>
                </label>
                <a
                  v-if="activePreset?.docsUrl"
                  class="doc-link"
                  :href="activePreset.docsUrl"
                  target="_blank"
                  rel="noopener noreferrer"
                >
                  查看文档
                  <AppIcon name="external" :size="12" />
                </a>
              </div>
              <div class="select-wrap" ref="providerWrap">
                <button
                  id="sp-provider"
                  type="button"
                  class="select-trigger"
                  :aria-expanded="providerOpen"
                  @click="toggleProvider"
                >
                  <span class="select-trigger__main">
                    <span class="provider-dot" :data-id="draft.providerId" aria-hidden="true" />
                    <span>{{ activePreset?.name || '选择供应商' }}</span>
                  </span>
                  <AppIcon :name="providerOpen ? 'chevron-up' : 'chevron-down'" :size="14" />
                </button>
                <div v-if="providerOpen" class="select-menu" role="listbox">
                  <button
                    v-for="p in AI_MODEL_PRESETS"
                    :key="p.id"
                    type="button"
                    class="select-item"
                    :class="{ on: draft.providerId === p.id }"
                    role="option"
                    :aria-selected="draft.providerId === p.id"
                    @click="pickProvider(p)"
                  >
                    <span class="provider-dot" :data-id="p.id" aria-hidden="true" />
                    <span class="select-item__text">
                      <b>{{ p.name }}</b>
                      <i>{{ p.desc }}</i>
                    </span>
                    <AppIcon v-if="draft.providerId === p.id" name="check" :size="14" />
                  </button>
                </div>
              </div>

              <!-- Base URL（自定义时显示，其它供应商只读展示） -->
              <div class="field-head field-head--gap">
                <label class="field-label" for="sp-base">接口地址</label>
              </div>
              <input
                id="sp-base"
                class="sp-input"
                v-model="draft.baseUrl"
                :readonly="draft.providerId !== 'custom' && draft.providerId !== 'ollama'"
                placeholder="https://api.openai.com/v1"
                spellcheck="false"
              />

              <!-- API Key -->
              <div class="field-head field-head--gap">
                <label class="field-label" for="sp-key">API Key</label>
              </div>
              <div class="key-row">
                <div class="key-input">
                  <input
                    id="sp-key"
                    class="sp-input"
                    v-model="draft.apiKey"
                    :type="showKey ? 'text' : 'password'"
                    autocomplete="off"
                    placeholder="输入你的 API Key"
                    spellcheck="false"
                  />
                  <button
                    class="icon-inline"
                    type="button"
                    :aria-label="showKey ? '隐藏密钥' : '显示密钥'"
                    @click="showKey = !showKey"
                  >
                    <AppIcon :name="showKey ? 'eye-off' : 'eye'" :size="15" />
                  </button>
                </div>
                <button
                  class="sp-btn"
                  type="button"
                  :disabled="settings.testing || settings.saving || !auth.token"
                  @click="onTest"
                >
                  {{ settings.testing ? '测试中…' : '测试连接' }}
                </button>
              </div>

              <!-- 模型名称 -->
              <div class="field-head field-head--gap">
                <label class="field-label" for="sp-model">模型名称</label>
              </div>
              <div class="select-wrap" ref="modelWrap">
                <button
                  id="sp-model"
                  type="button"
                  class="select-trigger"
                  :aria-expanded="modelOpen"
                  @click="toggleModel"
                >
                  <span class="select-trigger__main mono-ish">{{ draft.model || '选择或输入模型' }}</span>
                  <AppIcon :name="modelOpen ? 'chevron-up' : 'chevron-down'" :size="14" />
                </button>
                <div v-if="modelOpen" class="select-menu select-menu--model" role="listbox">
                  <div class="model-search">
                    <AppIcon name="search" :size="14" />
                    <input
                      ref="modelSearchEl"
                      v-model="modelQuery"
                      class="model-search__input"
                      placeholder="输入模型参数值…"
                      spellcheck="false"
                      @keydown.stop
                    />
                  </div>
                  <button
                    v-for="m in filteredModels"
                    :key="m"
                    type="button"
                    class="select-item"
                    :class="{ on: draft.model === m }"
                    role="option"
                    :aria-selected="draft.model === m"
                    @click="pickModel(m)"
                  >
                    <span class="select-item__text"><b class="mono-ish">{{ m }}</b></span>
                    <AppIcon v-if="draft.model === m" name="check" :size="14" />
                  </button>
                  <button
                    v-if="modelQuery.trim() && !filteredModels.includes(modelQuery.trim())"
                    type="button"
                    class="select-item"
                    @click="pickModel(modelQuery.trim())"
                  >
                    <span class="select-item__text">
                      <b>使用「{{ modelQuery.trim() }}」</b>
                      <i>自定义模型名</i>
                    </span>
                  </button>
                  <p v-if="!filteredModels.length && !modelQuery.trim()" class="menu-empty">暂无推荐模型，可直接输入</p>
                </div>
              </div>

              <label class="switch-row">
                <input type="checkbox" v-model="draft.enabled" />
                <span>{{ draft.enabled ? '启用该模型（优先真实推理）' : '暂不启用（使用模板降级）' }}</span>
              </label>

              <p v-if="formError" class="notice notice--err">{{ formError }}</p>
              <p v-else-if="testMsg" class="notice" :class="testOk ? 'notice--ok' : 'notice--err'">{{ testMsg }}</p>
              <p v-else-if="settings.error" class="notice notice--err">{{ settings.error }}</p>
            </template>
          </div>

          <footer v-if="settings.section === 'model'" class="sp-foot">
            <button class="sp-btn" type="button" :disabled="settings.saving" @click="onReset">
              恢复默认
            </button>
            <div class="sp-foot__right">
              <button class="sp-btn" type="button" @click="settings.closePicker()">取消</button>
              <button
                class="sp-btn sp-btn--primary"
                type="button"
                :disabled="settings.saving || !auth.token || settings.ai?.forcedOff || !canSave"
                @click="onSave"
              >
                {{ settings.saving ? '保存中…' : '保存' }}
              </button>
            </div>
          </footer>
          <footer v-else class="sp-foot sp-foot--theme">
            <div class="sp-foot__right">
              <button class="sp-btn sp-btn--primary" type="button" @click="settings.closePicker()">完成</button>
            </div>
          </footer>
        </section>
      </div>
    </Transition>
  </Teleport>
</template>

<script setup lang="ts">
import { computed, nextTick, onMounted, onUnmounted, reactive, ref, watch } from 'vue'
import { RouterLink } from 'vue-router'
import AppIcon from './AppIcon.vue'
import PluginsPanel from './PluginsPanel.vue'
import ThemePicker from './ThemePicker.vue'
import {
  AI_MODEL_PRESETS,
  useSettingsStore,
  type AiModelPreset,
} from '../stores/settings'
import { useAuthStore } from '../stores/auth'

const auth = useAuthStore()
const settings = useSettingsStore()
const panelEl = ref<HTMLElement | null>(null)
const providerWrap = ref<HTMLElement | null>(null)
const modelWrap = ref<HTMLElement | null>(null)
const modelSearchEl = ref<HTMLInputElement | null>(null)

const providerOpen = ref(false)
const modelOpen = ref(false)
const showKey = ref(false)
const modelQuery = ref('')
const formError = ref('')
const testMsg = ref('')
const testOk = ref(false)
let prevOverflow = ''

const draft = reactive({
  providerId: 'openai',
  enabled: true,
  baseUrl: 'https://api.openai.com/v1',
  model: 'gpt-4o-mini',
  apiKey: '',
})

const activePreset = computed(
  () => AI_MODEL_PRESETS.find((p) => p.id === draft.providerId) || AI_MODEL_PRESETS[0],
)

const filteredModels = computed(() => {
  const list = activePreset.value?.models?.length
    ? [...activePreset.value.models]
    : draft.model
      ? [draft.model]
      : []
  if (draft.model && !list.includes(draft.model)) list.unshift(draft.model)
  const q = modelQuery.value.trim().toLowerCase()
  if (!q) return list
  return list.filter((m) => m.toLowerCase().includes(q))
})

const canSave = computed(() => {
  const url = draft.baseUrl.trim()
  const model = draft.model.trim()
  if (!url || !model) return false
  return /^https?:\/\//i.test(url)
})

function matchProvider(baseUrl: string, model: string) {
  const url = baseUrl.replace(/\/+$/, '')
  const hit = AI_MODEL_PRESETS.find(
    (p) => p.id !== 'custom' && p.baseUrl.replace(/\/+$/, '') === url,
  )
  if (hit) return hit.id
  if (url.includes('127.0.0.1:11434') || url.includes('localhost:11434')) return 'ollama'
  if (model) return 'custom'
  return 'openai'
}

function syncDraftFromAi() {
  const a = settings.ai
  if (!a) return
  draft.enabled = a.enabled
  draft.baseUrl = a.baseUrl
  draft.model = a.model
  draft.apiKey = a.apiKeyMasked || ''
  draft.providerId = matchProvider(a.baseUrl, a.model)
}

function pickProvider(p: AiModelPreset) {
  draft.providerId = p.id
  if (p.id !== 'custom') {
    draft.baseUrl = p.baseUrl
    if (!draft.model || activePreset.value?.models.includes(draft.model) || !draft.model.trim()) {
      draft.model = p.model
    } else if (p.models.length && !p.models.includes(draft.model)) {
      draft.model = p.model
    }
  }
  providerOpen.value = false
  formError.value = ''
  testMsg.value = ''
}

function pickModel(m: string) {
  draft.model = m
  modelOpen.value = false
  modelQuery.value = ''
}

function toggleProvider() {
  providerOpen.value = !providerOpen.value
  modelOpen.value = false
}

async function toggleModel() {
  modelOpen.value = !modelOpen.value
  providerOpen.value = false
  if (modelOpen.value) {
    modelQuery.value = ''
    await nextTick()
    modelSearchEl.value?.focus()
  }
}

async function onSave() {
  formError.value = ''
  testMsg.value = ''
  if (!canSave.value) {
    formError.value = '请填写有效的接口地址与模型名'
    return
  }
  try {
    await settings.saveAiModel({
      enabled: draft.enabled,
      baseUrl: draft.baseUrl.trim(),
      model: draft.model.trim(),
      apiKey: draft.apiKey,
    })
    syncDraftFromAi()
    testMsg.value = '已保存'
    testOk.value = true
  } catch (e: any) {
    formError.value = e?.message || '保存失败'
  }
}

async function onReset() {
  formError.value = ''
  testMsg.value = ''
  try {
    await settings.resetAiModel()
    syncDraftFromAi()
    testMsg.value = '已恢复为环境变量默认配置'
    testOk.value = true
  } catch (e: any) {
    formError.value = e?.message || '重置失败'
  }
}

async function onTest() {
  formError.value = ''
  testMsg.value = ''
  if (canSave.value) {
    try {
      await settings.saveAiModel({
        enabled: draft.enabled,
        baseUrl: draft.baseUrl.trim(),
        model: draft.model.trim(),
        apiKey: draft.apiKey,
      })
      syncDraftFromAi()
    } catch (e: any) {
      formError.value = e?.message || '保存失败，无法测试'
      return
    }
  }
  try {
    const result = await settings.testAiModel()
    if (result.ok) {
      testOk.value = true
      testMsg.value = `连接成功 · ${result.latencyMs ?? '?'} ms`
    } else {
      testOk.value = false
      testMsg.value = result.message || '连接失败'
    }
  } catch (e: any) {
    testOk.value = false
    testMsg.value = e?.message || '连接失败'
  }
}

function lockScroll(lock: boolean) {
  if (lock) {
    prevOverflow = document.body.style.overflow
    document.body.style.overflow = 'hidden'
  } else {
    document.body.style.overflow = prevOverflow
  }
}

function onDocPointer(e: MouseEvent) {
  const t = e.target as Node
  if (providerOpen.value && providerWrap.value && !providerWrap.value.contains(t)) {
    providerOpen.value = false
  }
  if (modelOpen.value && modelWrap.value && !modelWrap.value.contains(t)) {
    modelOpen.value = false
  }
}

watch(
  () => settings.pickerOpen,
  async (open) => {
    lockScroll(open)
    providerOpen.value = false
    modelOpen.value = false
    showKey.value = false
    formError.value = ''
    testMsg.value = ''
    if (!open) return
    if (auth.token) {
      try {
        await settings.loadAiModel()
        syncDraftFromAi()
      } catch {
        /* store 已记 error */
      }
    }
    await nextTick()
    panelEl.value?.focus()
  },
)

onMounted(() => document.addEventListener('mousedown', onDocPointer))
onUnmounted(() => {
  document.removeEventListener('mousedown', onDocPointer)
  if (settings.pickerOpen) lockScroll(false)
})
</script>

<style scoped>
.sp-root {
  position: fixed;
  inset: 0;
  z-index: 80;
  display: grid;
  place-items: center;
  padding: 24px 16px;
}
.sp-backdrop {
  position: absolute;
  inset: 0;
  border: 0;
  background: rgba(10, 12, 18, 0.42);
  backdrop-filter: blur(6px) saturate(120%);
  -webkit-backdrop-filter: blur(6px) saturate(120%);
  cursor: pointer;
}
.sp-panel {
  position: relative;
  z-index: 1;
  width: min(560px, 100%);
  max-height: min(90vh, 760px);
  display: flex;
  flex-direction: column;
  overflow: hidden;
  border: 1px solid var(--line);
  border-radius: 20px;
  background: var(--panel);
  box-shadow:
    var(--shadow-lg),
    0 28px 64px -36px rgba(10, 12, 20, 0.45);
  outline: none;
}

.sp-head {
  display: flex;
  align-items: center;
  justify-content: space-between;
  gap: 12px;
  padding: 18px 20px 8px;
  flex: none;
}
.sp-sections {
  display: grid;
  grid-template-columns: repeat(3, 1fr);
  gap: 4px;
  margin: 4px 20px 0;
  padding: 4px;
  border: 1px solid var(--line);
  border-radius: 12px;
  background: var(--surface-soft);
  flex: none;
}
.sp-section {
  display: inline-flex;
  align-items: center;
  justify-content: center;
  gap: 7px;
  height: 34px;
  border: 0;
  border-radius: 9px;
  background: transparent;
  color: var(--muted);
  font-size: 13px;
  font-weight: 600;
  cursor: pointer;
}
.sp-section:hover { color: var(--ink); }
.sp-section.on {
  color: var(--ink);
  background: var(--panel);
  box-shadow: 0 1px 2px rgba(15, 18, 28, 0.06);
}
.sp-body--theme,
.sp-body--plugins {
  display: flex;
  flex-direction: column;
  padding-top: 12px;
}
.sp-foot--theme {
  justify-content: flex-end;
}
.sp-head h2 {
  margin: 0;
  font-size: 1.15rem;
  font-weight: 700;
  letter-spacing: -0.03em;
  color: var(--ink);
  font-family: var(--font-sans);
}
.sp-close {
  width: 32px;
  height: 32px;
  border-radius: 9px;
  border: 1px solid transparent;
  background: transparent;
  color: var(--muted);
  display: grid;
  place-items: center;
  cursor: pointer;
}
.sp-close:hover {
  background: var(--surface-chip);
  color: var(--ink);
  border-color: var(--line);
}

.sp-body {
  flex: 1;
  overflow: auto;
  padding: 8px 20px 8px;
  display: grid;
  gap: 8px;
  align-content: start;
}

.field-head {
  display: flex;
  align-items: baseline;
  justify-content: space-between;
  gap: 10px;
}
.field-head--gap { margin-top: 10px; }
.field-label {
  font-size: 13px;
  color: var(--muted);
  font-weight: 500;
}
.field-hint {
  color: var(--faint);
  font-weight: 400;
}
.doc-link {
  display: inline-flex;
  align-items: center;
  gap: 4px;
  font-size: 12.5px;
  color: var(--brand-ink);
  text-decoration: none;
}
.doc-link:hover { text-decoration: underline; }

.sp-input {
  width: 100%;
  height: 42px;
  box-sizing: border-box;
  padding: 0 12px;
  border: 1px solid var(--line);
  border-radius: 11px;
  background: var(--surface-input, var(--panel));
  color: var(--ink);
  font: inherit;
  font-size: 14px;
  outline: none;
}
.sp-input:focus {
  border-color: var(--focus-border);
  box-shadow: 0 0 0 3px var(--focus-ring);
}
.sp-input[readonly] {
  color: var(--muted);
  background: var(--surface-soft);
}

.select-wrap { position: relative; }
.select-trigger {
  width: 100%;
  height: 42px;
  display: flex;
  align-items: center;
  justify-content: space-between;
  gap: 10px;
  padding: 0 12px;
  border: 1px solid var(--line);
  border-radius: 11px;
  background: var(--surface-input, var(--panel));
  color: var(--ink);
  font: inherit;
  font-size: 14px;
  cursor: pointer;
  text-align: left;
}
.select-trigger:hover { border-color: var(--ghost-border-hover, var(--line)); }
.select-trigger__main {
  display: inline-flex;
  align-items: center;
  gap: 10px;
  min-width: 0;
}
.select-menu {
  position: absolute;
  left: 0;
  right: 0;
  top: calc(100% + 6px);
  z-index: 5;
  max-height: 260px;
  overflow: auto;
  padding: 6px;
  border: 1px solid var(--line);
  border-radius: 12px;
  background: var(--panel);
  box-shadow: var(--shadow-lg);
}
.select-menu--model { max-height: 300px; }
.select-item {
  width: 100%;
  display: flex;
  align-items: center;
  gap: 10px;
  padding: 10px 10px;
  border: 0;
  border-radius: 9px;
  background: transparent;
  color: var(--ink);
  cursor: pointer;
  text-align: left;
  font: inherit;
}
.select-item:hover,
.select-item.on { background: var(--surface-chip); }
.select-item__text {
  flex: 1;
  min-width: 0;
  display: grid;
  gap: 2px;
}
.select-item__text b { font-size: 13.5px; font-weight: 600; }
.select-item__text i {
  font-style: normal;
  font-size: 12px;
  color: var(--muted);
}
.menu-empty {
  margin: 0;
  padding: 12px;
  font-size: 12.5px;
  color: var(--muted);
  text-align: center;
}

.provider-dot {
  width: 18px;
  height: 18px;
  border-radius: 6px;
  flex: none;
  background: var(--brand);
}
.provider-dot[data-id="openai"] { background: #10a37f; }
.provider-dot[data-id="deepseek"] { background: #4d6bfe; }
.provider-dot[data-id="siliconflow"] { background: #7c5cfc; }
.provider-dot[data-id="ollama"] { background: #111827; }
.provider-dot[data-id="custom"] { background: var(--muted); }

.key-row {
  display: grid;
  grid-template-columns: minmax(0, 1fr) auto;
  gap: 8px;
  align-items: center;
}
.key-input {
  position: relative;
  min-width: 0;
}
.key-input .sp-input { padding-right: 40px; }
.icon-inline {
  position: absolute;
  right: 6px;
  top: 50%;
  transform: translateY(-50%);
  width: 30px;
  height: 30px;
  border: 0;
  border-radius: 8px;
  background: transparent;
  color: var(--muted);
  display: grid;
  place-items: center;
  cursor: pointer;
}
.icon-inline:hover { color: var(--ink); background: var(--surface-chip); }

.model-search {
  display: flex;
  align-items: center;
  gap: 8px;
  margin: 2px 2px 6px;
  padding: 0 10px;
  height: 36px;
  border: 1px solid var(--line);
  border-radius: 9px;
  background: var(--surface-soft);
  color: var(--muted);
}
.model-search__input {
  flex: 1;
  min-width: 0;
  border: 0;
  outline: none;
  background: transparent;
  color: var(--ink);
  font: inherit;
  font-size: 13.5px;
}

.switch-row {
  display: flex;
  align-items: center;
  gap: 10px;
  margin-top: 12px;
  font-size: 13.5px;
  color: var(--ink2, var(--ink));
  cursor: pointer;
  user-select: none;
}
.switch-row input {
  width: 16px;
  height: 16px;
  accent-color: var(--brand);
}

.sp-btn {
  height: 42px;
  padding: 0 14px;
  border: 1px solid var(--line);
  border-radius: 11px;
  background: var(--panel);
  color: var(--ink);
  font: inherit;
  font-size: 13.5px;
  cursor: pointer;
  white-space: nowrap;
}
.sp-btn:hover:not(:disabled) { background: var(--surface-chip); }
.sp-btn:disabled { opacity: 0.5; cursor: not-allowed; }
.sp-btn--primary {
  background: var(--solid-bg, var(--ink));
  border-color: var(--solid-border, transparent);
  color: var(--solid-ink, #fff);
}
.sp-btn--primary:hover:not(:disabled) {
  background: var(--solid-bg-hover, var(--brand-ink));
}

.sp-foot {
  flex: none;
  display: flex;
  align-items: center;
  justify-content: space-between;
  gap: 10px;
  padding: 12px 20px 18px;
}
.sp-foot__right { display: flex; gap: 8px; }

.mono-ish {
  font-variant-numeric: tabular-nums;
  letter-spacing: -0.01em;
}

.notice {
  margin: 4px 0 0;
  padding: 10px 12px;
  border-radius: 10px;
  border: 1px solid var(--line);
  border-left-width: 3px;
  font-size: 13px;
  background: var(--surface-soft);
}
.notice--err {
  border-left-color: var(--notice-err-bar, var(--danger));
  background: var(--notice-err-bg, color-mix(in srgb, var(--danger) 8%, var(--panel)));
  color: var(--danger);
}
.notice--ok {
  border-left-color: var(--brand);
  background: var(--brand-soft);
  color: var(--brand-ink);
}
.notice .row {
  display: flex;
  align-items: center;
  gap: 10px;
  flex-wrap: wrap;
}

.sp-enter-active,
.sp-leave-active { transition: opacity 160ms var(--ease, ease); }
.sp-enter-active .sp-panel,
.sp-leave-active .sp-panel {
  transition: transform 180ms var(--ease, ease), opacity 180ms var(--ease, ease);
}
.sp-enter-from,
.sp-leave-to { opacity: 0; }
.sp-enter-from .sp-panel,
.sp-leave-to .sp-panel {
  opacity: 0;
  transform: translateY(10px) scale(0.98);
}

@media (max-width: 560px) {
  .key-row { grid-template-columns: 1fr; }
  .sp-foot { flex-wrap: wrap; }
  .sp-foot__right { width: 100%; justify-content: flex-end; }
}

html[data-theme="dark"] .sp-panel {
  background: var(--panel);
}
html[data-theme="dark"] .select-menu {
  box-shadow: 0 18px 40px -16px rgba(0, 0, 0, 0.65);
}
</style>
