<template>
  <div class="pp">
    <div class="pp-summary">
      <div>
        <b>{{ plugins.enabledCount }}</b>
        <span>已启用</span>
      </div>
      <div>
        <b>{{ plugins.languageEnabledCount }}</b>
        <span>语言包</span>
      </div>
      <div>
        <b>{{ plugins.runnableLanguages.length }}</b>
        <span>可沙箱运行</span>
      </div>
    </div>

    <p class="pp-lead">
      语言包决定练习页可选语言；带「沙箱」的可真实运行。工具插件会作用于练习沙箱与题库编辑器。
    </p>

    <div class="pp-toolbar">
      <div class="pp-filters" role="tablist" aria-label="插件分类">
        <button type="button" class="pp-filter" :class="{ on: filter === 'all' }" @click="filter = 'all'">全部</button>
        <button type="button" class="pp-filter" :class="{ on: filter === 'language' }" @click="filter = 'language'">语言</button>
        <button type="button" class="pp-filter" :class="{ on: filter === 'tool' }" @click="filter = 'tool'">工具</button>
        <button type="button" class="pp-filter" :class="{ on: filter === 'enabled' }" @click="filter = 'enabled'">已启用</button>
      </div>
      <div class="pp-actions">
        <button class="btn ghost sm" type="button" @click="plugins.enableSandboxOnly()">仅沙箱语言</button>
        <button class="btn ghost sm" type="button" @click="plugins.enableAllLanguages()">全部语言</button>
        <button class="btn ghost sm" type="button" @click="plugins.resetDefaults()">默认</button>
      </div>
    </div>

    <div class="pp-search">
      <AppIcon name="search" :size="14" />
      <input v-model="query" type="search" placeholder="搜索语言或工具…" aria-label="搜索插件" />
    </div>

    <p v-if="notice" class="pp-notice">{{ notice }}</p>

    <ul class="pp-list">
      <li v-for="p in filtered" :key="p.id" class="pp-item" :class="{ on: plugins.isEnabled(p.id), busy: plugins.busyId === p.id }">
        <div class="pp-item__main">
          <div class="pp-item__icon" :class="{ 'pp-item__icon--tool': p.kind === 'tool' }" aria-hidden="true">
            <LangMark
              v-if="p.kind === 'language' && p.mark"
              :mark="p.mark"
              :accent="p.accent || 'var(--brand)'"
            />
            <AppIcon v-else :name="p.icon || 'settings'" :size="15" />
          </div>
          <div class="pp-item__text">
            <div class="pp-item__title">
              <b>{{ p.name }}</b>
              <span v-if="p.tag" class="pp-tag" :data-tag="p.tag">{{ p.tag }}</span>
            </div>
            <p>{{ p.desc }}</p>
            <div class="pp-meta">
              <span>v{{ p.version || '1.0.0' }}</span>
              <span>·</span>
              <span>{{ p.author || 'CodePath' }}</span>
            </div>
          </div>
        </div>
        <button
          class="pp-toggle"
          type="button"
          :disabled="plugins.busyId === p.id"
          :aria-pressed="plugins.isEnabled(p.id)"
          :aria-label="plugins.isEnabled(p.id) ? `停用 ${p.name}` : `启用 ${p.name}`"
          @click="onToggle(p.id)"
        >
          <i class="pp-toggle__track" aria-hidden="true"><i class="pp-toggle__thumb" /></i>
          <span>{{ plugins.busyId === p.id ? '处理中' : (plugins.isEnabled(p.id) ? '已启用' : '启用') }}</span>
        </button>
      </li>
      <li v-if="!filtered.length" class="pp-empty">
        没有匹配的插件
        <button
          v-if="query.trim() || filter !== 'all'"
          type="button"
          class="pp-clear"
          @click="query = ''; filter = 'all'"
        >清除筛选</button>
      </li>
    </ul>
  </div>
</template>

<script setup lang="ts">
import { computed, ref } from 'vue'
import AppIcon from './AppIcon.vue'
import LangMark from './LangMark.vue'
import { EDITOR_PLUGINS, usePluginsStore } from '../stores/plugins'

const plugins = usePluginsStore()
const filter = ref<'all' | 'language' | 'tool' | 'enabled'>('all')
const query = ref('')
const notice = ref('')

const filtered = computed(() => {
  const q = query.value.trim().toLowerCase()
  return EDITOR_PLUGINS.filter((p) => {
    if (filter.value === 'language' && p.kind !== 'language') return false
    if (filter.value === 'tool' && p.kind !== 'tool') return false
    if (filter.value === 'enabled' && !plugins.isEnabled(p.id)) return false
    if (!q) return true
    return (
      p.name.toLowerCase().includes(q)
      || p.desc.toLowerCase().includes(q)
      || (p.language || '').includes(q)
      || (p.tag || '').includes(q)
    )
  })
})

async function onToggle(id: string) {
  notice.value = ''
  const was = plugins.isEnabled(id)
  const ok = await plugins.toggleWithFeedback(id)
  if (ok === false) {
    notice.value = was
      ? '至少保留一个可沙箱运行的语言包。'
      : '无法完成此操作。'
    return
  }
}
</script>

<style scoped>
.pp {
  display: flex;
  flex-direction: column;
  gap: 12px;
  min-height: 0;
}
.pp-summary {
  display: grid;
  grid-template-columns: repeat(3, 1fr);
  gap: 8px;
}
.pp-summary > div {
  padding: 10px 12px;
  border: 1px solid var(--line);
  border-radius: 12px;
  background: var(--surface-soft);
  text-align: center;
}
.pp-summary b {
  display: block;
  font-size: 18px;
  letter-spacing: -0.4px;
  color: var(--ink);
}
.pp-summary span {
  font-size: 11.5px;
  color: var(--muted);
}
.pp-lead {
  margin: 0;
  font-size: 12.5px;
  color: var(--muted);
  line-height: 1.5;
}
.pp-toolbar {
  display: flex;
  flex-wrap: wrap;
  align-items: center;
  justify-content: space-between;
  gap: 10px;
}
.pp-filters {
  display: inline-flex;
  flex-wrap: wrap;
  gap: 2px;
  padding: 3px;
  border: 1px solid var(--line);
  border-radius: 10px;
  background: var(--surface-soft);
}
.pp-filter {
  height: 28px;
  padding: 0 10px;
  border: 0;
  border-radius: 7px;
  background: transparent;
  color: var(--muted);
  font-size: 12.5px;
  font-weight: 600;
  cursor: pointer;
}
.pp-filter.on {
  background: var(--panel);
  color: var(--ink);
  box-shadow: 0 1px 2px rgba(15, 18, 28, 0.06);
}
.pp-actions {
  display: inline-flex;
  flex-wrap: wrap;
  gap: 6px;
}
.pp-search {
  display: flex;
  align-items: center;
  gap: 8px;
  height: 36px;
  padding: 0 12px;
  border: 1px solid var(--line);
  border-radius: 10px;
  background: var(--surface-input, var(--panel));
  color: var(--muted);
}
.pp-search input {
  flex: 1;
  min-width: 0;
  border: 0;
  background: transparent;
  color: var(--ink);
  font-size: 13px;
  outline: none;
}
.pp-notice {
  margin: 0;
  padding: 8px 10px;
  border-radius: 10px;
  background: color-mix(in srgb, #c47a14 14%, var(--panel));
  color: #c47a14;
  font-size: 12.5px;
}
.pp-list {
  list-style: none;
  margin: 0;
  padding: 0;
  display: grid;
  gap: 8px;
}
.pp-item {
  display: flex;
  align-items: center;
  justify-content: space-between;
  gap: 12px;
  padding: 12px;
  border: 1px solid var(--line);
  border-radius: 12px;
  background: var(--panel);
  transition: border-color 0.15s ease, background 0.15s ease;
}
.pp-item.on {
  border-color: color-mix(in srgb, var(--brand) 35%, var(--line));
  background: color-mix(in srgb, var(--brand) 6%, var(--panel));
}
.pp-item.busy { opacity: 0.72; }
.pp-item__main {
  display: flex;
  align-items: flex-start;
  gap: 10px;
  min-width: 0;
}
.pp-item__icon {
  width: 32px;
  height: 32px;
  display: grid;
  place-items: center;
  flex: none;
}
/* 语言包的方块由 LangMark 自己画（各自识别色），这里只留 32px 的格子；
   工具插件没有品牌色，统一用主题强调色的淡底 + 线性图标。
   字色不能用 --brand-ink：主题 store 会把预设的浅色值行内写到 :root，
   深色主题下它一直是 #0958d9，压在深底上只有 2.5:1；混一半墨色后深浅两边都过 6:1。 */
.pp-item__icon--tool {
  border-radius: 9px;
  color: color-mix(in srgb, var(--brand) 52%, var(--ink));
  background: color-mix(in srgb, var(--brand) 14%, var(--surface-soft));
  border: 1px solid color-mix(in srgb, var(--brand) 20%, var(--line));
}
.pp-item__title {
  display: flex;
  align-items: center;
  gap: 8px;
  margin-bottom: 2px;
}
.pp-item__title b {
  font-size: 13.5px;
  color: var(--ink);
}
.pp-item__text p {
  margin: 0;
  font-size: 12px;
  color: var(--muted);
  line-height: 1.45;
}
.pp-meta {
  display: flex;
  gap: 6px;
  margin-top: 4px;
  font-size: 11px;
  color: var(--faint);
}
.pp-tag {
  font-size: 10.5px;
  font-weight: 700;
  padding: 1px 7px;
  border-radius: 999px;
  background: var(--surface-soft);
  color: var(--muted);
}
.pp-tag[data-tag='沙箱'] {
  background: color-mix(in srgb, #1f8a5b 16%, var(--panel));
  color: #1f8a5b;
}
.pp-tag[data-tag='编辑'] {
  background: color-mix(in srgb, var(--brand) 14%, var(--panel));
  color: var(--brand-ink);
}
.pp-tag[data-tag='工具'] {
  background: color-mix(in srgb, #c47a14 16%, var(--panel));
  color: #c47a14;
}
.pp-toggle {
  display: inline-flex;
  align-items: center;
  gap: 8px;
  flex: none;
  border: 0;
  background: transparent;
  color: var(--muted);
  font-size: 12px;
  cursor: pointer;
}
.pp-toggle[aria-pressed='true'] { color: var(--brand-ink); }
.pp-toggle:disabled { cursor: wait; }
.pp-toggle__track {
  position: relative;
  width: 36px;
  height: 22px;
  border-radius: 999px;
  background: var(--surface-soft);
  border: 1px solid var(--line);
  display: inline-block;
  transition: background 0.15s ease, border-color 0.15s ease;
}
.pp-toggle[aria-pressed='true'] .pp-toggle__track {
  background: color-mix(in srgb, var(--brand) 55%, var(--panel));
  border-color: color-mix(in srgb, var(--brand) 40%, var(--line));
}
.pp-toggle__thumb {
  position: absolute;
  top: 2px;
  left: 2px;
  width: 16px;
  height: 16px;
  border-radius: 50%;
  background: #fff;
  box-shadow: 0 1px 2px rgba(0, 0, 0, 0.18);
  transition: transform 0.15s ease;
}
.pp-toggle[aria-pressed='true'] .pp-toggle__thumb {
  transform: translateX(14px);
}
.pp-empty {
  padding: 24px 12px;
  text-align: center;
  color: var(--muted);
  font-size: 13px;
  display: grid;
  gap: 10px;
  justify-items: center;
}
.pp-clear {
  appearance: none;
  border: 1px solid var(--line);
  background: var(--panel);
  color: var(--ink2);
  border-radius: 8px;
  padding: 5px 10px;
  font-size: 12px;
  cursor: pointer;
}
.pp-clear:hover {
  border-color: var(--link-hover-border, var(--line));
  color: var(--ink);
}
@media (max-width: 520px) {
  .pp-item {
    flex-direction: column;
    align-items: stretch;
  }
  .pp-toggle { justify-content: flex-end; }
  .pp-summary { grid-template-columns: 1fr; }
}
</style>
