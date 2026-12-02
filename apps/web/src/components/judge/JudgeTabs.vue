<template>
  <!-- 题库二级标签：提交记录 / 错题本 / 训练反馈都收进题库，不再占用顶部一级导航 -->
  <nav class="judge-tabs" aria-label="题库功能">
    <RouterLink
      v-for="tab in tabs"
      :key="tab.to"
      :to="tab.to"
      class="jt"
      :class="{ on: active === tab.key }"
      :aria-current="active === tab.key ? 'page' : undefined"
    >
      {{ tab.label }}
    </RouterLink>
  </nav>
</template>

<script setup lang="ts">
import { computed } from 'vue'
import { RouterLink, useRoute } from 'vue-router'

const route = useRoute()

const tabs = [
  { key: 'bank', label: '题目', to: '/problems' },
  { key: 'camps', label: '项目集训营', to: '/camps' },
  { key: 'practice', label: '练习沙箱', to: '/practice' },
  { key: 'submissions', label: '我的提交', to: '/submissions' },
  { key: 'mistakes', label: '错题本', to: '/mistakes' },
  { key: 'training', label: '训练反馈', to: '/training' },
] as const

const active = computed(() => {
  const p = route.path
  if (p === '/practice') return 'practice'
  if (p === '/submissions') return 'submissions'
  if (p === '/mistakes') return 'mistakes'
  if (p === '/training') return 'training'
  if (p === '/camps' || p.startsWith('/camps/')) return 'camps'
  if (p === '/problems' || p.startsWith('/problems/')) return 'bank'
  return ''
})
</script>

<style scoped>
.judge-tabs {
  display: flex;
  gap: 2px;
  width: fit-content;
  max-width: 100%;
  margin: 0 0 20px;
  padding: 3px;
  border: 1px solid var(--line-soft);
  border-radius: 11px;
  background: var(--surface-soft);
  overflow-x: auto;
  scrollbar-width: none;
}
.judge-tabs::-webkit-scrollbar { display: none; }
/* 深色下 --surface-soft 比 --panel 更亮，选中块会“陷进去”；改成比面板更暗的底色，选中项才浮得起来 */
html[data-theme='dark'] .judge-tabs { background: var(--bg); }
.jt {
  flex: none;
  padding: 7px 15px;
  border: 1px solid transparent;
  border-radius: 8px;
  font-size: 13.5px;
  line-height: 1.35;
  color: var(--muted);
  text-decoration: none;
  white-space: nowrap;
  transition: color 160ms var(--ease), background 160ms var(--ease), border-color 160ms var(--ease);
}
.jt:hover { color: var(--ink); }
.jt.on {
  background: var(--panel);
  border-color: var(--line);
  color: var(--ink);
  font-weight: 600;
  box-shadow: 0 1px 2px rgba(16, 20, 30, 0.05);
}
</style>
