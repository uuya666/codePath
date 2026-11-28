<template>
  <div class="page">
    <header class="page-head">
      <div>
        <span class="eyebrow"><i class="pip" aria-hidden="true" />判题 · 题库</span>
        <h1>题库</h1>
        <p class="sub">已发布题目 · 提交后可看判题状态与错题回流</p>
      </div>
      <div class="page-actions">
        <select class="select" v-model="difficulty" aria-label="按难度筛选" @change="load">
          <option value="">全部难度</option>
          <option value="EASY">简单</option>
          <option value="MEDIUM">中等</option>
          <option value="HARD">困难</option>
        </select>
        <button class="btn ghost" type="button" @click="load">刷新</button>
      </div>
    </header>

    <div v-if="error" class="notice notice--err">
      <div class="row">
        <span>{{ error }}</span>
        <button class="btn ghost sm" @click="load">重试</button>
      </div>
    </div>
    <p v-else-if="loading" class="empty">题目加载中…</p>

    <div v-else-if="items.length" class="prob-grid">
      <RouterLink
        v-for="p in items"
        :key="p.id"
        class="panel is-link pcard"
        :to="`/problems/${p.slug}`"
      >
        <div class="ptop">
          <span class="diff" :data-d="p.difficulty">
            <i class="lvl" aria-hidden="true">
              <i v-for="n in 3" :key="n" :class="{ on: n <= levelOf(p.difficulty) }" />
            </i>
            {{ diffLabel(p.difficulty) }}
          </span>
          <span class="slug mono">{{ p.slug }}</span>
        </div>
        <h3>{{ p.title }}</h3>
        <div class="pfoot">
          <span class="tag">在线判题</span>
          <span class="go">开始作答 <AppIcon name="arrow-right" :size="13" /></span>
        </div>
      </RouterLink>
    </div>
    <p v-else class="empty">暂无已发布题目</p>
  </div>
</template>

<script setup lang="ts">
import { onMounted, ref } from 'vue'
import AppIcon from '../../components/AppIcon.vue'
import type { ProblemSummary } from '@codepath/api'
import { api } from '../../api/client'

const items = ref<ProblemSummary[]>([])
const difficulty = ref('')
const loading = ref(false)
const error = ref('')

function levelOf(d?: string) {
  return d === 'EASY' ? 1 : d === 'MEDIUM' ? 2 : d === 'HARD' ? 3 : 0
}
function diffLabel(d?: string) {
  return d === 'EASY' ? '简单' : d === 'MEDIUM' ? '中等' : d === 'HARD' ? '困难' : d || '—'
}

async function load() {
  loading.value = true
  error.value = ''
  try {
    items.value = await api.listProblems(difficulty.value || undefined)
  } catch (e: any) {
    error.value = e?.message || '题库加载失败'
  } finally {
    loading.value = false
  }
}

onMounted(load)
</script>

<style scoped>
.page-actions .select { width: auto; min-width: 132px; }

.prob-grid {
  display: grid;
  grid-template-columns: repeat(auto-fill, minmax(288px, 1fr));
  gap: 14px;
}
.pcard {
  display: flex;
  flex-direction: column;
  padding: 16px 17px 14px;
  text-decoration: none;
  color: inherit;
}
.ptop {
  display: flex;
  align-items: center;
  justify-content: space-between;
  gap: 10px;
  margin-bottom: 12px;
}
.diff {
  display: inline-flex;
  align-items: center;
  gap: 7px;
  font-size: 11.5px;
  color: var(--ink2);
}
.lvl { display: inline-flex; align-items: center; gap: 2px; }
.lvl i {
  width: 3px;
  height: 9px;
  border-radius: 1px;
  background: #e5e7ec;
}
.lvl i.on { background: #a9b0bd; }
.slug {
  font-size: 11px;
  color: var(--faint);
  white-space: nowrap;
  overflow: hidden;
  text-overflow: ellipsis;
}
.pcard h3 {
  margin: 0 0 16px;
  font-size: 15px;
  font-weight: 600;
  letter-spacing: -0.2px;
  color: var(--ink);
  line-height: 1.45;
}
.pfoot {
  display: flex;
  align-items: center;
  justify-content: space-between;
  gap: 10px;
  margin-top: auto;
  padding-top: 11px;
  border-top: 1px solid var(--line-soft);
}
.go {
  display: inline-flex;
  align-items: center;
  gap: 4px;
  font-size: 12.5px;
  color: var(--muted);
  transition: color 180ms var(--ease), transform 180ms var(--ease);
}
.pcard:hover .go { color: var(--ink); transform: translateX(2px); }

@media (max-width: 680px) {
  .prob-grid { grid-template-columns: minmax(0, 1fr); }
  .page-actions { width: 100%; }
  .page-actions .select { flex: 1; }
}
</style>
