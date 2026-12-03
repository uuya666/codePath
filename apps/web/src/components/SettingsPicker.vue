<template>
  <Teleport to="body">
    <Transition name="sp">
      <div
        v-if="settings.pickerOpen"
        class="sp-root"
        role="presentation"
        @keydown.esc.stop.prevent="onEsc"
      >
        <div class="sp-backdrop" aria-hidden="true" @click="settings.closePicker()" />
        <section
          class="sp-panel"
          role="dialog"
          aria-modal="true"
          aria-labelledby="sp-title"
          tabindex="-1"
          ref="panelEl"
        >
          <!-- 图标导航轨：收起时只留图标，与参考图一致——无分组标题、无分隔线 -->
          <nav
            class="sp-nav"
            :class="{ 'is-open': navOpen }"
            aria-label="设置"
            @keydown="onNavKey"
          >
            <div
              id="sp-nav-panels"
              class="sp-nav__list"
              role="tablist"
              aria-orientation="vertical"
              aria-label="设置导航"
            >
              <template v-for="group in NAV_GROUPS" :key="group.label">
                <div class="sp-nav__label" role="presentation">{{ group.label }}</div>
                <button
                  v-for="item in group.items"
                  :id="`sp-nav-${item.id}`"
                  :key="item.id"
                  type="button"
                  role="tab"
                  class="sp-nav__item"
                  :class="{ on: activeId === item.id }"
                  :aria-selected="activeId === item.id"
                  :aria-controls="`sp-pane-${item.id}`"
                  :aria-label="item.label"
                  :tabindex="activeId === item.id ? 0 : -1"
                  @click="selectNav(item)"
                >
                  <span class="sp-nav__icon" aria-hidden="true">
                    <AppIcon :name="item.icon" :size="21" />
                  </span>
                  <span class="sp-nav__text">{{ item.label }}</span>
                  <span class="sp-nav__tip" aria-hidden="true">{{ item.label }}</span>
                </button>
              </template>
            </div>

            <button
              class="sp-nav__toggle"
              type="button"
              :aria-expanded="navOpen"
              aria-controls="sp-nav-panels"
              :aria-label="navOpen ? '收起导航栏' : '展开导航栏'"
              @click="toggleNav"
            >
              <AppIcon :name="navOpen ? 'chevrons-left' : 'chevrons-right'" :size="17" />
              <span class="sp-nav__text">{{ navOpen ? '收起导航' : '展开导航' }}</span>
            </button>
          </nav>

          <div class="sp-content">
            <header class="sp-head">
              <div class="sp-head__text">
                <p id="sp-title" class="sp-head__eyebrow">设置</p>
                <h2>{{ activeNav.label }}</h2>
                <p id="sp-head-desc" class="sp-head__desc">{{ activeNav.desc }}</p>
              </div>
              <button class="sp-close" type="button" aria-label="关闭" @click="settings.closePicker()">
                <AppIcon name="close" :size="15" />
              </button>
            </header>

            <div class="sp-pane-body" ref="bodyEl" tabindex="0">
                <div v-show="settings.section === 'theme'" id="sp-pane-theme" class="sp-pane-fade">
                  <ThemePicker
                    ref="themeRef"
                    v-model:tab="themeTab"
                    :active="settings.pickerOpen && settings.section === 'theme'"
                  />
                </div>

                <div v-show="settings.section === 'plugins'" id="sp-pane-plugins" class="sp-pane-fade" role="tabpanel" aria-labelledby="sp-nav-plugins" aria-describedby="sp-head-desc">
                  <PluginsPanel />
                </div>

                <div v-show="settings.section === 'model'" id="sp-pane-model" class="sp-pane sp-pane-fade" role="tabpanel" aria-labelledby="sp-nav-model" aria-describedby="sp-head-desc">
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
                    <!-- 已配置模型列表：保存后入库，方便一键切换 -->
                    <div v-if="settings.profiles.length" class="profile-block">
                      <div class="field-head">
                        <label class="field-label">模型列表</label>
                        <span class="field-hint">已配置 {{ settings.profiles.length }} 个，点击即可切换</span>
                      </div>
                      <ul class="profile-list">
                        <li v-for="p in settings.profiles" :key="p.id">
                          <button
                            type="button"
                            class="profile-item"
                            :class="{ on: isActiveProfile(p) }"
                            :disabled="settings.saving"
                            @click="onApplyProfile(p)"
                          >
                            <ProviderMark :id="p.providerId" :name="p.name" :size="16" />
                            <span class="profile-item__text">
                              <b>{{ p.name }}</b>
                              <i class="mono-ish">{{ p.model }}</i>
                            </span>
                            <AppIcon v-if="isActiveProfile(p)" name="check" :size="14" />
                          </button>
                          <button
                            type="button"
                            class="profile-del"
                            title="从列表移除"
                            aria-label="从列表移除"
                            @click="settings.deleteProfile(p.id)"
                          >
                            <AppIcon name="close" :size="12" />
                          </button>
                        </li>
                      </ul>
                    </div>

                    <!-- 供应商 -->
                    <div class="field-head" :class="{ 'field-head--gap': settings.profiles.length }">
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
                            <ProviderMark :id="draft.providerId" :name="activePreset?.name" :size="18" />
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
                          <ProviderMark :id="p.id" :name="p.name" :size="18" />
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
                    <p class="field-hint">密钥只保存在这台设备的浏览器里，服务端不写入磁盘；换设备或换浏览器需要重新填。</p>

                    <!-- 模型名称 -->
                    <div class="field-head field-head--gap">
                      <label class="field-label" for="sp-model">模型名称</label>
                    </div>
                    <div class="select-wrap" ref="modelWrap" @focusout="onModelFocusOut">
                      <button
                        id="sp-model"
                        type="button"
                        class="select-trigger"
                        aria-haspopup="listbox"
                        :aria-expanded="modelOpen"
                        @click="toggleModel"
                        @keydown.down.prevent="openModel()"
                        @keydown.up.prevent="openModel()"
                      >
                        <span class="select-trigger__main mono-ish">{{ draft.model || '选择或输入模型' }}</span>
                        <AppIcon :name="modelOpen ? 'chevron-up' : 'chevron-down'" :size="14" />
                      </button>
                      <!-- 搜索框与快捷键提示留在滚动区外：列表长了它们不能跟着滚走 -->
                      <div
                        v-if="modelOpen"
                        class="select-menu select-menu--model"
                        :class="{ 'select-menu--above': menuAbove }"
                        :style="menuMax ? { maxHeight: `${menuMax}px` } : undefined"
                      >
                        <div class="model-search">
                          <AppIcon name="search" :size="14" />
                          <input
                            ref="modelSearchEl"
                            v-model="modelQuery"
                            class="model-search__input"
                            role="combobox"
                            aria-autocomplete="list"
                            aria-controls="sp-model-list"
                            :aria-expanded="modelOpen"
                            :aria-activedescendant="activeOptionId"
                            placeholder="搜索或直接输入模型名"
                            spellcheck="false"
                            autocomplete="off"
                            @keydown="onModelKey"
                          />
                          <button
                            v-if="modelQuery"
                            type="button"
                            class="model-search__clear"
                            aria-label="清空搜索"
                            @click="clearModelQuery"
                          >
                            <AppIcon name="close" :size="12" />
                          </button>
                        </div>
                        <div id="sp-model-list" ref="modelListEl" class="model-list" role="listbox" aria-label="可选模型">
                          <template v-for="(row, i) in optionRows" :key="row.key">
                            <!-- 分组标题不进无障碍树：listbox 里只该有 option，读屏靠每项的名字就够了 -->
                            <p
                              v-if="i === 0 || optionRows[i - 1].group !== row.group"
                              class="menu-group"
                              role="presentation"
                              aria-hidden="true"
                            >
                              {{ groupLabel(row.group) }}
                            </p>
                            <button
                              :id="`sp-model-opt-${i}`"
                              type="button"
                              class="select-item"
                              :class="{ on: draft.model === row.model, 'is-active': i === activeIndex }"
                              role="option"
                              :aria-selected="draft.model === row.model"
                              tabindex="-1"
                              @click="pickModel(row.model)"
                              @mouseenter="activeIndex = i"
                            >
                              <span class="select-item__text">
                                <b class="mono-ish">{{ row.group === 'custom' ? `使用「${row.model}」` : row.model }}</b>
                                <i v-if="row.group === 'custom'">不在推荐列表里，按这个名字直接请求</i>
                                <i v-else-if="draft.model === row.model">当前使用中</i>
                              </span>
                              <AppIcon
                                v-if="draft.model === row.model"
                                class="select-item__check"
                                name="check"
                                :size="14"
                              />
                            </button>
                          </template>
                          <p v-if="!optionRows.length" class="menu-empty">这个端点没有推荐模型，直接输入模型名即可</p>
                        </div>
                        <div v-if="optionRows.length" class="menu-foot" aria-hidden="true">
                          <span><kbd>↑</kbd><kbd>↓</kbd> 选择</span>
                          <span><kbd>Enter</kbd> 确定</span>
                          <span><kbd>Esc</kbd> 关闭</span>
                        </div>
                      </div>
                    </div>

                    <label class="switch-row">
                      <input type="checkbox" v-model="draft.enabled" />
                      <span>{{ draft.enabled ? '启用该模型（优先真实推理）' : '暂不启用（使用模板降级）' }}</span>
                    </label>

                    <!-- 常驻的 live region：结果容器必须一开始就在 DOM 里，插入新节点才会被播报 -->
                    <div class="sp-status" role="status" aria-live="polite">
                      <p v-if="formError" class="notice notice--err">{{ formError }}</p>
                      <p v-else-if="testMsg" class="notice" :class="testOk ? 'notice--ok' : 'notice--err'">{{ testMsg }}</p>
                      <p v-else-if="settings.error" class="notice notice--err">{{ settings.error }}</p>
                    </div>
                  </template>
                </div>
              </div>

            <footer class="sp-foot">
            <button
              v-if="settings.section === 'theme'"
              class="sp-btn"
              type="button"
              @click="resetTheme"
            >恢复默认</button>
            <button
              v-else-if="settings.section === 'model'"
              class="sp-btn"
              type="button"
              :disabled="settings.saving"
              @click="onReset"
            >恢复默认</button>
            <span v-else class="sp-foot__spacer" />

            <div class="sp-foot__right">
              <template v-if="settings.section === 'model'">
                <button class="sp-btn" type="button" @click="settings.closePicker()">取消</button>
                <button
                  class="sp-btn sp-btn--primary"
                  type="button"
                  :disabled="settings.saving || !auth.token || settings.ai?.forcedOff || !canSave"
                  @click="onSave"
                >
                  {{ settings.saving ? '保存中…' : '保存' }}
                </button>
              </template>
              <button v-else class="sp-btn sp-btn--primary" type="button" @click="settings.closePicker()">
                完成
              </button>
            </div>
            </footer>
          </div>
        </section>
      </div>
    </Transition>
  </Teleport>
</template>

<script setup lang="ts">
import { computed, nextTick, onMounted, onUnmounted, reactive, ref, watch } from 'vue'
import { RouterLink } from 'vue-router'
import AppIcon from './AppIcon.vue'
import ProviderMark from './ProviderMark.vue'
import PluginsPanel from './PluginsPanel.vue'
import ThemePicker from './ThemePicker.vue'
import {
  AI_MODEL_PRESETS,
  pushRecentModel,
  readLocalApiKey,
  readRecentModels,
  useSettingsStore,
  type AiModelPreset,
  type AiModelProfile,
  type SettingsSection,
} from '../stores/settings'
import { useAuthStore } from '../stores/auth'

type ThemeTab = 'look' | 'color' | 'wall'

interface NavItem {
  id: ThemeTab | 'plugins' | 'model'
  label: string
  desc: string
  icon: 'sun' | 'droplet' | 'image' | 'code' | 'planet'
  section: SettingsSection
  tab?: ThemeTab
}

/**
 * 侧边导航：把原来「主题 / 插件 / 模型」三段 + 主题内部「外观 / 强调色 / 壁纸」
 * 两级 tab 拍平成一组导航项，收起时只剩图标，展开时带一句功能说明。
 */
const NAV_GROUPS: { label: string; items: NavItem[] }[] = [
  {
    label: '主题',
    items: [
      { id: 'look', label: '外观', desc: '明暗模式与官方主题，选中即时生效', icon: 'sun', section: 'theme', tab: 'look' },
      { id: 'color', label: '强调色', desc: '自定义品牌色，深色主题下固定配色', icon: 'droplet', section: 'theme', tab: 'color' },
      { id: 'wall', label: '壁纸', desc: '背景图、遮罩强度与本地图片上传', icon: 'image', section: 'theme', tab: 'wall' },
    ],
  },
  {
    label: '配置',
    items: [
      { id: 'plugins', label: '插件', desc: '语言包与工具插件的启用与排序', icon: 'code', section: 'plugins' },
      /* 模型用星球而不是齿轮：齿轮与本弹窗的入口图标重复，语义也不对 */
      { id: 'model', label: '模型', desc: '接入 OpenAI 兼容端点并测试连通性', icon: 'planet', section: 'model' },
    ],
  },
]

const NAV_ITEMS: NavItem[] = NAV_GROUPS.flatMap((g) => g.items)

const auth = useAuthStore()
const settings = useSettingsStore()
const panelEl = ref<HTMLElement | null>(null)
const bodyEl = ref<HTMLElement | null>(null)
const providerWrap = ref<HTMLElement | null>(null)
const modelWrap = ref<HTMLElement | null>(null)
const modelSearchEl = ref<HTMLInputElement | null>(null)
const modelListEl = ref<HTMLElement | null>(null)
/** 下拉里键盘高亮的下标（作用于 optionRows，视觉顺序 === 数组顺序） */
const activeIndex = ref(-1)
/** 空间不足时向上弹，并把高度压到可用空间内，避免被 .sp-pane-body 的 overflow 裁掉 */
const menuAbove = ref(false)
const menuMax = ref(0)
const recentModels = ref<string[]>(readRecentModels())
const themeRef = ref<InstanceType<typeof ThemePicker> | null>(null)

const providerOpen = ref(false)
const modelOpen = ref(false)
const showKey = ref(false)
const modelQuery = ref('')
const formError = ref('')
const testMsg = ref('')
const testOk = ref(false)
let prevOverflow = ''
/** 打开弹窗前后的焦点归属，关闭时还原 */
let returnFocus: HTMLElement | null = null

const NAV_STORE_KEY = 'codepath.settings.navOpen'
/** 默认收起，只显示图标 */
const navOpen = ref(false)
const themeTab = ref<ThemeTab>('look')

const activeId = computed<NavItem['id']>(() =>
  settings.section === 'theme' ? themeTab.value : settings.section,
)
const activeNav = computed<NavItem>(() => NAV_ITEMS.find((it) => it.id === activeId.value) ?? NAV_ITEMS[0])

function selectNav(item: NavItem) {
  settings.setSection(item.section)
  if (item.tab) themeTab.value = item.tab
  /* 切分区后回到顶部，否则会带着上一个分区的滚动位置进入新内容 */
  nextTick(() => bodyEl.value?.scrollTo({ top: 0 }))
}

function toggleNav() {
  navOpen.value = !navOpen.value
  try {
    localStorage.setItem(NAV_STORE_KEY, navOpen.value ? '1' : '0')
  } catch {
    /* 隐私模式下写入失败不影响交互 */
  }
}

function onNavKey(e: KeyboardEvent) {
  const keys = ['ArrowDown', 'ArrowUp', 'Home', 'End']
  if (!keys.includes(e.key)) return
  e.preventDefault()
  const last = NAV_ITEMS.length - 1
  if (e.key === 'Home') {
    selectNav(NAV_ITEMS[0])
    nextTick(() => document.getElementById(`sp-nav-${NAV_ITEMS[0].id}`)?.focus())
    return
  }
  if (e.key === 'End') {
    selectNav(NAV_ITEMS[last])
    nextTick(() => document.getElementById(`sp-nav-${NAV_ITEMS[last].id}`)?.focus())
    return
  }
  const i = NAV_ITEMS.findIndex((it) => it.id === activeId.value)
  const step = e.key === 'ArrowDown' ? 1 : -1
  const next = NAV_ITEMS[(i + step + NAV_ITEMS.length) % NAV_ITEMS.length]
  selectNav(next)
  nextTick(() => document.getElementById(`sp-nav-${next.id}`)?.focus())
}

/** Esc 分层：先收起下拉菜单，再关弹窗 */
function onEsc() {
  if (providerOpen.value || modelOpen.value) {
    providerOpen.value = false
    modelOpen.value = false
    return
  }
  settings.closePicker()
}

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

type ModelGroup = 'recent' | 'preset' | 'custom'

interface ModelRow {
  key: string
  model: string
  group: ModelGroup
}

/**
 * 下拉里的全部可选行，扁平成一维数组：
 * 渲染顺序、键盘 ↑↓ 的移动顺序、回车取到的项都读这一份，不会出现「高亮和实际选中不是同一行」。
 */
const optionRows = computed<ModelRow[]>(() => {
  const q = modelQuery.value.trim()
  const presets = filteredModels.value
  const rows: ModelRow[] = []
  /* 最近使用只在没搜索时出现，且不与推荐列表重复 */
  if (!q) {
    for (const m of recentModels.value) {
      if (!presets.includes(m)) rows.push({ key: `recent:${m}`, model: m, group: 'recent' })
    }
  }
  for (const m of presets) rows.push({ key: `preset:${m}`, model: m, group: 'preset' })
  if (q && !presets.includes(q)) rows.push({ key: `custom:${q}`, model: q, group: 'custom' })
  return rows
})

function groupLabel(group: ModelGroup) {
  if (group === 'recent') return '最近使用'
  if (group === 'custom') return '自定义'
  return modelQuery.value.trim() ? '匹配的模型' : '推荐模型'
}

const activeOptionId = computed(() =>
  activeIndex.value >= 0 && optionRows.value[activeIndex.value]
    ? `sp-model-opt-${activeIndex.value}`
    : undefined,
)

/* 改了搜索词就重新从第一项开始高亮：光标在搜索框里，回车即选第一条 */
watch(modelQuery, () => {
  activeIndex.value = optionRows.value.length ? 0 : -1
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
  /* 本机存过完整 key 就用它（用户自己能看见、能改），否则退回服务端给的掩码 */
  draft.apiKey = readLocalApiKey() || a.apiKeyMasked || ''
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
  const next = m.trim()
  if (!next) return
  draft.model = next
  recentModels.value = pushRecentModel(next)
  closeModel()
}

function toggleProvider() {
  providerOpen.value = !providerOpen.value
  modelOpen.value = false
}

function closeModel(refocus = true) {
  modelOpen.value = false
  modelQuery.value = ''
  activeIndex.value = -1
  /* 菜单是从 DOM 里 v-if 掉的，不还焦点的话键盘用户会掉到 body 上 */
  if (refocus) nextTick(() => document.getElementById('sp-model')?.focus({ preventScroll: true }))
}

/**
 * 菜单挂在 .select-wrap 上，而外层 .sp-pane-body 是 overflow:auto：
 * 靠底部时菜单会被裁掉。这里量一次可用空间，决定向上还是向下、以及最高能有多高。
 */
function placeModelMenu() {
  const el = modelWrap.value
  if (!el) return
  const rect = el.getBoundingClientRect()
  const host = bodyEl.value?.getBoundingClientRect()
  const top = Math.max(host?.top ?? 0, 0)
  const bottom = Math.min(host?.bottom ?? window.innerHeight, window.innerHeight)
  const spaceBelow = bottom - rect.bottom - 10
  const spaceAbove = rect.top - top - 10
  menuAbove.value = spaceBelow < 220 && spaceAbove > spaceBelow
  const room = menuAbove.value ? spaceAbove : spaceBelow
  menuMax.value = Math.max(150, Math.min(320, Math.floor(room)))
}

async function openModel() {
  if (modelOpen.value) return
  providerOpen.value = false
  modelOpen.value = true
  modelQuery.value = ''
  await nextTick()
  placeModelMenu()
  const cur = optionRows.value.findIndex((r) => r.model === draft.model)
  activeIndex.value = cur >= 0 ? cur : optionRows.value.length ? 0 : -1
  modelSearchEl.value?.focus({ preventScroll: true })
  scrollActiveIntoView()
}

async function toggleModel() {
  if (modelOpen.value) {
    closeModel()
    return
  }
  await openModel()
}

/** 只滚列表本身：scrollIntoView 会连 .sp-pane-body 一起滚，把触发按钮顶出视野 */
function scrollActiveIntoView() {
  const list = modelListEl.value
  const el = document.getElementById(`sp-model-opt-${activeIndex.value}`)
  if (!list || !el) return
  const r = el.getBoundingClientRect()
  const lr = list.getBoundingClientRect()
  if (r.top < lr.top + 4) list.scrollTop -= lr.top + 4 - r.top
  else if (r.bottom > lr.bottom - 4) list.scrollTop += r.bottom - (lr.bottom - 4)
}

function clearModelQuery() {
  modelQuery.value = ''
  modelSearchEl.value?.focus({ preventScroll: true })
}

function onModelKey(e: KeyboardEvent) {
  const rows = optionRows.value
  if (e.key === 'ArrowDown' || e.key === 'ArrowUp') {
    e.preventDefault()
    if (!rows.length) return
    const step = e.key === 'ArrowDown' ? 1 : -1
    activeIndex.value =
      activeIndex.value < 0
        ? step > 0
          ? 0
          : rows.length - 1
        : (activeIndex.value + step + rows.length) % rows.length
    nextTick(scrollActiveIntoView)
    return
  }
  if (e.key === 'Enter') {
    const row = rows[activeIndex.value]
    if (!row) return
    e.preventDefault()
    pickModel(row.model)
    return
  }
  if (e.key === 'Escape') {
    /* 弹窗根部的 @keydown.esc 会继续关掉整个设置窗口，这里必须截断 */
    e.preventDefault()
    e.stopPropagation()
    closeModel()
  }
  /* Tab 不拦：交给 focusout 收菜单，否则输入框被 v-if 掉会连焦点一起没 */
}

function onWindowResize() {
  if (modelOpen.value) placeModelMenu()
}

/** 焦点靠键盘移到这一组之外（Tab）才收起；鼠标点到别处由 onDocPointer 负责 */
function onModelFocusOut(e: FocusEvent) {
  if (!modelOpen.value) return
  const next = e.relatedTarget as Node | null
  /* relatedTarget 为空通常是点到了滚动条/非焦点区域，别把菜单误关 */
  if (!next) return
  if (modelWrap.value?.contains(next)) return
  closeModel(false)
}

function isActiveProfile(p: AiModelProfile) {
  const ai = settings.ai
  if (!ai) return false
  return ai.baseUrl === p.baseUrl && ai.model === p.model
}

async function onApplyProfile(p: AiModelProfile) {
  formError.value = ''
  testMsg.value = ''
  try {
    await settings.applyProfile(p)
    draft.providerId = p.providerId
    draft.baseUrl = p.baseUrl
    draft.model = p.model
    draft.enabled = p.enabled
    draft.apiKey = p.apiKey || readLocalApiKey() || settings.ai?.apiKeyMasked || ''
    syncDraftFromAi()
    testMsg.value = `已切换到 ${p.name}`
    testOk.value = true
  } catch (e: any) {
    formError.value = e?.message || '切换失败'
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
    settings.rememberProfile({
      providerId: draft.providerId,
      name: draft.model.trim(),
      baseUrl: draft.baseUrl.trim(),
      model: draft.model.trim(),
      apiKey: draft.apiKey,
      enabled: draft.enabled,
    })
    syncDraftFromAi()
    testMsg.value = '已保存并加入模型列表'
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

function resetTheme() {
  themeRef.value?.reset()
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

/**
 * 弹窗是 Teleport 到 body 的兄弟节点，仅靠视觉遮罩挡不住键盘 Tab：
 * 打开时把 #app 设为 inert，Tab 序列就不会跑到背后的页面上。
 */
function setAppInert(on: boolean) {
  const app = document.getElementById('app') as (HTMLElement & { inert: boolean }) | null
  if (app) app.inert = on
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
    if (!open) {
      setAppInert(false)
      /* 关闭后把焦点还给触发按钮，键盘用户不会掉回页面顶部 */
      returnFocus?.focus({ preventScroll: true })
      returnFocus = null
      return
    }
    setAppInert(true)
    returnFocus = document.activeElement as HTMLElement | null
    if (auth.token) {
      try {
        await settings.loadAiModel()
        syncDraftFromAi()
      } catch {
        /* store 已记 error */
      }
    }
    await nextTick()
    /* 焦点落在当前分区，方向键可以直接上下切换；失败时退回面板本身 */
    const current = document.getElementById(`sp-nav-${activeId.value}`)
    if (current) current.focus({ preventScroll: true })
    else panelEl.value?.focus()
  },
)

onMounted(() => {
  document.addEventListener('mousedown', onDocPointer)
  window.addEventListener('resize', onWindowResize)
  try {
    navOpen.value = localStorage.getItem(NAV_STORE_KEY) === '1'
  } catch {
    navOpen.value = false
  }
})
onUnmounted(() => {
  document.removeEventListener('mousedown', onDocPointer)
  window.removeEventListener('resize', onWindowResize)
  setAppInert(false)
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
  width: min(860px, 100%);
  height: min(84vh, 640px);
  display: flex;
  overflow: hidden;
  border: 1px solid var(--glass-hairline);
  border-radius: 20px;
  /* 窗口档玻璃：浅色主题下 --glass-window-bg 就等于 --panel，写这一行不改变浅色外观 */
  background: var(--glass-window-bg);
  -webkit-backdrop-filter: var(--glass-blur-window);
  backdrop-filter: var(--glass-blur-window);
  box-shadow: var(--glass-elev-3);
  outline: none;
}
/* 窗口必须自带这一道 22px 模糊，实测过：
   身后 .sp-backdrop 的 scrim（42% 暗 + 6px 模糊）不够——面板还留 12% 透射，
   而正文是近白色 #eef1f8，12% 透上来仍有约 30 级灰，背后的卡片标题在窗口里**依然读得出来**，
   打开设置时会被当成弹窗自己的内容。
   判据仍然是「当下的身后」：身后有暗 scrim 只能让 blur 可以更弱，不能代替它。
   `.auth-card` 身后是裸页面/裸壁纸，同样自带这道模糊。 */

.sp-head {
  flex: none;
  display: flex;
  align-items: flex-start;
  justify-content: space-between;
  gap: 12px;
  padding: 18px 20px 10px 24px;
}
.sp-head__text { min-width: 0; }
.sp-head__eyebrow {
  margin: 0;
  font-size: 11px;
  font-weight: 700;
  letter-spacing: 0.08em;
  color: var(--muted);
}
.sp-head h2 {
  margin: 2px 0 0;
  font-size: 16px;
  font-weight: 700;
  line-height: 1.35;
  letter-spacing: -0.02em;
  color: var(--ink);
  font-family: var(--font-sans);
}
.sp-head__desc {
  margin: 3px 0 0;
  max-width: 52ch;
  font-size: 12.5px;
  line-height: 1.5;
  color: var(--muted);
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

/* —— 图标导航轨：与参考图同比例（块 46 / 图标 21 / 圆角 11 / 间距 7 / 留白 13）
   原图实测：块 50×50、字形 23、节距 57.5 → 0.460 / 0.150 / 0.240 ——
   【不参与玻璃】导轨必须保持不透明实底：三态靠 color-mix(--ink N%, --rail-surface)
   叠出 ΔL* 2.3 / 4.2 / 5.6，底色一旦透出壁纸，当前项的 5.6 会被壁纸亮度吃掉、选中态直接消失。
   底色单独抽成 --rail-surface（不是共用 --surface-soft）：以后调 --surface-soft 不会连累状态色，
   要改导轨明暗就改这一个令牌，三态的 ΔL* 会整体跟随。 */
.sp-nav {
  position: relative;
  z-index: 2; /* 让收起态的 tooltip 稳定压在内容区之上 */
  flex: none;
  width: 72px;
  display: flex;
  flex-direction: column;
  padding: 16px 13px 12px;
  background: var(--rail-surface);
  transition: width 220ms var(--ease);
}
.sp-nav.is-open { width: 220px; }
/* 冻结上面那条不透明约定：将来若有全局玻璃规则命中 .sp-nav，这里强制拉回实底并去掉模糊 */
html[data-theme="dark"] .sp-nav {
  background: var(--rail-surface);
  -webkit-backdrop-filter: none;
  backdrop-filter: none;
}

.sp-nav__list {
  display: flex;
  flex-direction: column;
  gap: 7px;
}

/* 收起态不显示分组标签，避免出现 1px 短横杠这类装饰 */
.sp-nav__label {
  display: none;
  margin: 9px 0 1px;
  padding: 0 8px;
  font-size: 11px;
  font-weight: 700;
  letter-spacing: 0.06em;
  color: var(--muted);
}
.sp-nav__label:first-child { margin-top: 0; }
.sp-nav.is-open .sp-nav__label { display: block; }

.sp-nav__item {
  appearance: none;
  position: relative;
  flex: none;
  width: 100%;
  height: 46px;
  display: flex;
  align-items: center;
  justify-content: center;
  padding: 0;
  border: 0;
  border-radius: 11px;
  background: transparent;
  color: var(--muted);
  cursor: pointer;
  text-align: left;
  font: inherit;
  transition: background 150ms var(--ease), color 150ms var(--ease);
}
.sp-nav.is-open .sp-nav__item {
  justify-content: flex-start;
  padding: 0 8px;
}
@media (hover: hover) and (pointer: fine) {
  .sp-nav__item:hover {
    /* 底色必须以导轨自身的 --rail-surface 为基准：按 --panel 混会白到看不见 */
    background: color-mix(in srgb, var(--ink) 3%, var(--rail-surface));
    color: var(--ink2);
  }
}
.sp-nav__item:active { background: color-mix(in srgb, var(--ink) 5%, var(--rail-surface)); }
/* 当前项必须是中性灰：品牌色会被用户的「强调色」设置覆写成任意颜色 */
.sp-nav__item.on {
  background: color-mix(in srgb, var(--ink) 7%, var(--rail-surface));
  color: var(--ink);
}

.sp-nav__icon {
  width: 24px;
  height: 24px;
  flex: none;
  display: grid;
  place-items: center;
  color: inherit;
}

/* 文字用 max-width 收放：过渡期间文字不会撑出导航条，也就不需要 overflow:hidden 裁剪 */
.sp-nav__text {
  min-width: 0;
  max-width: 0;
  margin-left: 0;
  overflow: hidden;
  opacity: 0;
  font-size: 13px;
  font-weight: 650;
  line-height: 1.25;
  /* 继承 item 的颜色：未选中偏灰、当前项转深，和参考图"图标由灰变黑"是同一套状态语言 */
  color: inherit;
  white-space: nowrap;
  text-overflow: ellipsis;
  transition:
    max-width 200ms var(--ease),
    margin-left 200ms var(--ease),
    opacity 150ms var(--ease);
}
.sp-nav.is-open .sp-nav__text {
  max-width: 132px;
  margin-left: 10px;
  opacity: 1;
}

/* 收起态提示：单行标签，延迟 90ms 淡入，连续划过只淡入一次
   【不参与玻璃】tip 用 --ink 反色实底，压在窗口玻璃上仍然是最高对比的一层；
   一旦被全局规则改成半透明，它会先和标题文字混在一起、再被背后的卡片吃掉。 */
.sp-nav__tip {
  position: absolute;
  left: calc(100% + 12px);
  top: 50%;
  z-index: 8;
  transform: translateY(-50%) translateX(-4px);
  padding: 5px 9px;
  border-radius: 8px;
  background: var(--ink);
  color: var(--panel);
  -webkit-backdrop-filter: none;
  backdrop-filter: none;
  font-size: 12px;
  font-weight: 600;
  line-height: 1.2;
  white-space: nowrap;
  box-shadow: 0 10px 24px -14px rgba(10, 12, 20, 0.55);
  opacity: 0;
  pointer-events: none;
  transition: opacity 110ms var(--ease), transform 110ms var(--ease);
}
@media (hover: hover) and (pointer: fine) {
  .sp-nav:not(.is-open) .sp-nav__item:hover .sp-nav__tip {
    opacity: 1;
    transform: translateY(-50%);
    transition-delay: 90ms;
  }
}
/* 键盘用户同样要能看到标签：收起态靠 Tab 逐个走，没有标签就只剩图标。
   与上面那条配对：当前项（.on）在打开弹窗时会自动获得焦点，它的 tip 必须压住不显示——
   否则弹窗一打开就先弹出一块 tooltip 盖在标题上（这个 bug 修过一次，别再拆掉配对）。 */
.sp-nav:not(.is-open) .sp-nav__item:focus-visible .sp-nav__tip {
  opacity: 1;
  transform: translateY(-50%);
}
.sp-nav:not(.is-open) .sp-nav__item.on .sp-nav__tip { display: none; }
.sp-nav.is-open .sp-nav__tip { display: none; }

.sp-nav__toggle {
  appearance: none;
  position: relative;
  flex: none;
  margin-top: auto;
  align-self: center;
  width: 32px;
  height: 32px;
  display: grid;
  /* 收起态里图标和隐藏文字（max-width:0 但仍占一行）必须叠在同一格，
     否则 grid 自动排成两行，图标会被顶到上半格、看着偏右上 */
  grid-template-areas: 'only';
  grid-template-columns: 1fr;
  grid-template-rows: 1fr;
  place-items: center;
  padding: 0;
  border: 0;
  border-radius: 10px;
  background: transparent;
  color: var(--muted);
  font: inherit;
  cursor: pointer;
  transition: background 150ms var(--ease), color 150ms var(--ease);
}
.sp-nav__toggle > * { grid-area: only; }
/* 视觉 32×32，热区补到 44×44 */
.sp-nav__toggle::before {
  content: '';
  position: absolute;
  inset: -6px;
}
@media (hover: hover) and (pointer: fine) {
  .sp-nav__toggle:hover {
    background: color-mix(in srgb, var(--ink) 4%, var(--rail-surface));
    color: var(--ink);
  }
}
.sp-nav.is-open .sp-nav__toggle {
  align-self: stretch;
  width: 100%;
  height: 40px;
  display: flex;
  justify-content: flex-start;
  padding: 0 8px;
  color: var(--muted);
}
.sp-nav.is-open .sp-nav__toggle::before { inset: 0; }
.sp-nav__toggle .sp-nav__text { font-weight: 500; color: var(--muted); }

/* —— 内容区 —— */
.sp-content {
  flex: 1;
  min-width: 0;
  display: flex;
  flex-direction: column;
  min-height: 0;
}
/* 弹窗内统一焦点环：main.css 的全局 :focus-visible 用的是 --brand，
   它会被用户的强调色覆写，浅色强调色下几乎看不见。
   必须用 :deep()，否则 scoped 会给伪类补 [data-v-x]，子组件内的元素匹配不到 */
.sp-panel :deep(:focus-visible) {
  outline: 2px solid var(--ink2);
  outline-offset: 2px;
}
/* 下拉项/搜索框的焦点环：不用 --ink2 的 2px 实心环——深色玻璃上那就是一圈「白框」。
   改成品牌色的内环，跟 hover 的浅底是同一套语言 */
.select-menu :focus-visible {
  outline: 2px solid var(--brand-ink);
  outline-offset: -2px;
}
.sp-pane-body {
  flex: 1;
  min-height: 0;
  overflow: auto;
  padding: 6px 20px 16px 24px;
  scrollbar-gutter: stable;
}
/* 滚动区可聚焦，环收在内侧，避免被 overflow:auto 裁掉 */
.sp-pane-body:focus-visible { outline-offset: -2px; }
.sp-pane {
  display: grid;
  gap: 8px;
  align-content: start;
}
/* 切换分区时给内容一个极轻的进入（v-show 的 display 变化会自动重播） */
.sp-pane-fade { animation: paneIn 140ms var(--ease) both; }
/* live region 是常驻空容器，没有内容时不要在 grid 里占一格 */
.sp-status:empty { display: none; }
@keyframes paneIn {
  from { opacity: 0; }
  to { opacity: 1; }
}

.sp-foot {
  flex: none;
  display: flex;
  align-items: center;
  justify-content: space-between;
  gap: 10px;
  padding: 12px 20px 16px 24px;
  border-top: 1px solid var(--line-soft);
}
/* 玻璃窗口里的分隔线：--line-soft 只有 4.5% 白，压在玻璃上完全看不见 */
html[data-theme="dark"] .sp-foot { border-top-color: rgba(255, 255, 255, 0.09); }
.sp-foot__right { display: flex; gap: 8px; }
.sp-foot__spacer { display: block; }

.field-head {
  display: flex;
  align-items: baseline;
  justify-content: space-between;
  gap: 10px;
}
.field-head--gap { margin-top: 10px; }

.profile-block { margin-bottom: 4px; }
.profile-list {
  list-style: none; margin: 0; padding: 0;
  display: flex; flex-direction: column; gap: 6px;
}
.profile-list > li {
  display: grid; grid-template-columns: minmax(0, 1fr) auto; gap: 4px; align-items: stretch;
}
.profile-item {
  display: flex; align-items: center; gap: 8px;
  min-width: 0; text-align: left;
  padding: 8px 10px; border-radius: 10px;
  border: 1px solid var(--line); background: var(--panel);
  color: var(--ink); cursor: pointer;
}
.profile-item:hover { border-color: color-mix(in srgb, var(--brand) 40%, var(--line)); }
.profile-item.on {
  border-color: color-mix(in srgb, var(--brand) 55%, var(--line));
  background: color-mix(in srgb, var(--brand) 8%, var(--panel));
}
.profile-item__text {
  display: flex; flex-direction: column; gap: 1px; min-width: 0; flex: 1;
}
.profile-item__text b {
  font-size: 13px; font-weight: 600; overflow: hidden; text-overflow: ellipsis; white-space: nowrap;
}
.profile-item__text i {
  font-style: normal; font-size: 11.5px; color: var(--muted);
  overflow: hidden; text-overflow: ellipsis; white-space: nowrap;
}
.profile-del {
  width: 32px; border-radius: 10px; border: 1px solid var(--line);
  background: transparent; color: var(--faint); cursor: pointer;
  display: grid; place-items: center;
}
.profile-del:hover { color: var(--danger, #c0392f); border-color: currentColor; }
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
  border: 1px solid var(--glass-hairline);
  border-radius: 12px;
  /* 浮层档玻璃：必须随时压住底下任何东西，α .90（与窗口同属「压住底下」的一族） */
  background: var(--glass-flyout-bg);
  -webkit-backdrop-filter: var(--glass-blur-flyout);
  backdrop-filter: var(--glass-blur-flyout);
  box-shadow: var(--glass-elev-2);
}
.select-menu--model {
  display: flex;
  flex-direction: column;
  max-height: 320px;
  /* 滚动交给里面的 .model-list：搜索框和快捷键提示要钉住 */
  overflow: hidden;
}
/* 由 placeModelMenu() 决定：下方空间不够就向上弹，否则会被 .sp-pane-body 裁掉 */
.select-menu--above {
  top: auto;
  bottom: calc(100% + 6px);
}
.model-list {
  flex: 1;
  min-height: 0;
  overflow: auto;
  scrollbar-gutter: stable;
  padding-right: 2px;
}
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
.select-item.is-active { background: var(--surface-chip); }
/* 当前值单独用一种底色：键盘高亮是「光标」，当前值是「已选」，同色会分不清 */
.select-item.on { background: color-mix(in srgb, var(--brand) 14%, transparent); }
.select-item.on.is-active { background: color-mix(in srgb, var(--brand) 20%, transparent); }
.select-item__check { flex: none; color: var(--brand-ink); }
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
/* 分组标题：11px 全大写观感的小字，只做分隔，不抢选项本身 */
.menu-group {
  margin: 6px 0 2px;
  padding: 0 10px;
  font-size: 11px;
  font-weight: 600;
  letter-spacing: .04em;
  color: var(--faint);
}
.menu-group:first-child { margin-top: 0; }
/* 快捷键提示：钉在浮层底部，不进滚动区 */
.menu-foot {
  flex: none;
  display: flex;
  flex-wrap: wrap;
  gap: 4px 12px;
  padding: 8px 10px 2px;
  margin-top: 4px;
  border-top: 1px solid var(--line-soft);
  font-size: 11px;
  color: var(--faint);
}
html[data-theme="dark"] .menu-foot { border-top-color: rgba(255, 255, 255, 0.08); }
.menu-foot span { display: inline-flex; align-items: center; gap: 3px; }
.menu-foot kbd {
  display: inline-grid;
  place-items: center;
  min-width: 16px;
  height: 16px;
  padding: 0 3px;
  border: 1px solid var(--line);
  border-radius: 4px;
  background: var(--surface-soft);
  color: var(--muted);
  font: inherit;
  font-size: 10px;
  line-height: 1;
}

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
  flex: none;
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
  transition: border-color 140ms var(--ease), background-color 140ms var(--ease),
    box-shadow 140ms var(--ease);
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
.model-search__input::placeholder { color: var(--faint); }
/* 焦点反馈挂在整条搜索胶囊上，输入框自己不出描边。
   `.sp-panel :deep(:focus-visible)` 给的是 2px 的 --ink2 实心环，紧贴输入框内沿，
   在深色玻璃上就是用户看到的「白色选中框」；这里用更高优先级把它关掉。 */
.select-menu .model-search__input:focus-visible { outline: none; }
.model-search:focus-within {
  border-color: var(--focus-border);
  background: var(--surface-muted);
  box-shadow: 0 0 0 3px var(--focus-ring);
}
.model-search__clear {
  flex: none;
  width: 22px;
  height: 22px;
  margin-right: -4px;
  display: grid;
  place-items: center;
  padding: 0;
  border: 0;
  border-radius: 6px;
  background: transparent;
  color: var(--muted);
  cursor: pointer;
}
.model-search__clear:hover { background: var(--surface-chip); color: var(--ink); }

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
  height: 38px;
  padding: 0 14px;
  border: 1px solid var(--line);
  border-radius: 10px;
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

@media (max-width: 760px) {
  .sp-panel {
    width: 100%;
    height: min(92vh, 720px);
  }
  /* 窄屏仍守住同比例：块 44 / 图标 20 / 圆角 11 / 间距 7 */
  .sp-nav,
  .sp-nav.is-open { width: 62px; padding: 12px 9px 10px; }
  .sp-nav__list { gap: 7px; }
  .sp-nav__item { height: 44px; border-radius: 11px; }
  .sp-nav__icon svg { width: 20px; height: 20px; }
  .sp-nav__text,
  .sp-nav__label,
  .sp-nav__toggle { display: none; }
  .sp-head { padding: 14px 16px 8px 18px; }
  .sp-pane-body { padding: 4px 16px 14px 18px; }
  .sp-foot { padding: 10px 16px 14px 18px; }
}

/* 矮视口（如横屏手机）：面板高度会被压到 400 上下，
   去掉分组标签并收窄间距，保证底部切换按钮不会被 overflow 裁掉 */
@media (max-height: 520px) {
  .sp-nav__label { display: none; }
  .sp-nav__list { gap: 4px; }
}
/* 再矮一档（横屏小机）：收紧轨道内边距，换取 20px 余量 */
@media (max-height: 400px) {
  .sp-nav { padding: 10px 13px 8px; }
  .sp-nav__item { height: 44px; }
}

@media (prefers-reduced-motion: reduce) {
  .sp-nav { transition: none; }
  .sp-nav__item,
  .sp-nav__toggle,
  .sp-nav__text,
  .sp-nav__tip { transition: none; }
  .sp-pane-fade { animation: none; }
}

@media (max-width: 560px) {
  .key-row { grid-template-columns: 1fr; }
  .sp-foot { flex-wrap: wrap; }
  .sp-foot__right { width: 100%; justify-content: flex-end; }
}
</style>
