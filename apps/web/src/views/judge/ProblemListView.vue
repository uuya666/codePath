<template>
  <div class="content-area" style="max-width:980px;margin:0 auto">
    <div class="page-head">
      <div>
        <h1>题库</h1>
        <p class="muted">已发布题目 · 提交后可看判题状态与错题回流</p>
      </div>
      <div class="toolbar" style="margin:0">
        <select class="select" style="width:auto" v-model="difficulty" @change="load">
          <option value="">全部难度</option>
          <option value="EASY">EASY</option>
          <option value="MEDIUM">MEDIUM</option>
          <option value="HARD">HARD</option>
        </select>
        <button class="btn ghost" type="button" @click="load">刷新</button>
      </div>
    </div>
    <p v-if="error" class="err">{{ error }} <button class="btn ghost" @click="load">重试</button></p>
    <p v-else-if="loading" class="muted">加载中…</p>
    <div v-else class="prob-grid">
      <RouterLink
        v-for="p in items"
        :key="p.id"
        class="panel card"
        :to="`/problems/${p.slug}`"
      >
        <div class="top">
          <span class="diff" :data-d="p.difficulty">{{ p.difficulty }}</span>
          <span class="muted slug">{{ p.slug }}</span>
        </div>
        <h3>{{ p.title }}</h3>
        <span class="go">开始作答 →</span>
      </RouterLink>
      <p v-if="!items.length" class="muted">暂无已发布题目</p>
    </div>
  </div>
</template>

<script setup lang="ts">
import { onMounted, ref } from 'vue'
import type { ProblemSummary } from '@codepath/api'
import { api } from '../../api/client'

const items = ref<ProblemSummary[]>([])
const difficulty = ref('')
const loading = ref(false)
const error = ref('')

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
.page-head {
  display: flex; justify-content: space-between; align-items: flex-end;
  gap: 1rem; flex-wrap: wrap; margin-bottom: 1rem;
}
.page-head h1 { margin: 0 0 0.25rem; font-size: 1.45rem; letter-spacing: -0.02em; }
.page-head .muted { margin: 0; }
.prob-grid {
  display: grid;
  grid-template-columns: repeat(auto-fill, minmax(260px, 1fr));
  gap: 0.85rem;
}
.card {
  padding: 1rem 1.05rem;
  text-decoration: none; color: inherit;
  transition: transform 160ms ease, box-shadow 160ms ease;
}
.card:hover { transform: translateY(-2px); box-shadow: var(--shadow-md); text-decoration: none; color: inherit; }
.top { display: flex; justify-content: space-between; align-items: center; margin-bottom: 0.55rem; }
.diff {
  font-size: 0.72rem; font-weight: 700; border-radius: 6px; padding: 0.15rem 0.45rem;
  background: var(--line-soft); color: var(--muted);
}
.diff[data-d="EASY"] { background: #f6ffed; color: var(--ok); }
.diff[data-d="MEDIUM"] { background: #fff7e6; color: var(--warn); }
.diff[data-d="HARD"] { background: #fff1f0; color: var(--danger); }
.slug { font-size: 0.75rem; }
h3 { margin: 0 0 0.75rem; font-size: 1.05rem; font-weight: 700; }
.go { font-size: 0.85rem; font-weight: 600; color: var(--brand); }
</style>
