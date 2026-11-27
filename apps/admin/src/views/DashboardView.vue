<template>
  <div>
    <h2 style="font-family:var(--serif);margin-top:0">运营看板</h2>
    <p class="muted">内容审核积压、用户与判题/面试体量一览</p>
    <div class="toolbar">
      <button class="btn ghost" @click="load">刷新</button>
      <RouterLink class="btn ghost" to="/lessons">去章节审核</RouterLink>
      <RouterLink class="btn ghost" to="/problems">去题目审核</RouterLink>
      <RouterLink class="btn ghost" to="/system">系统状态</RouterLink>
    </div>
    <p v-if="error" class="err">{{ error }}</p>
    <div v-if="d" class="cards">
      <div class="card"><div class="n">{{ d.userCount }}</div><div class="l">用户</div></div>
      <div class="card warn"><div class="n">{{ d.pendingLessons }}</div><div class="l">待审章节</div></div>
      <div class="card"><div class="n">{{ d.draftLessons }}</div><div class="l">草稿章节</div></div>
      <div class="card"><div class="n">{{ d.publishedLessons }}</div><div class="l">已发布章节</div></div>
      <div class="card warn"><div class="n">{{ d.pendingProblems }}</div><div class="l">待审题目</div></div>
      <div class="card"><div class="n">{{ d.publishedProblems }}</div><div class="l">已发布题目</div></div>
      <div class="card"><div class="n">{{ d.submissionCount }}</div><div class="l">判题提交</div></div>
      <div class="card"><div class="n">{{ d.interviewSessions }}</div><div class="l">面试会话</div></div>
      <div class="card"><div class="n">{{ d.aiCallLogs }}</div><div class="l">AI 调用</div></div>
      <div class="card"><div class="n">{{ d.mistakes }}</div><div class="l">错题</div></div>
    </div>
  </div>
</template>

<script setup lang="ts">
import { onMounted, ref } from 'vue'
import { http } from '../api'

const d = ref<any>(null)
const error = ref('')

async function load() {
  error.value = ''
  try {
    const { data } = await http.get('/admin/dashboard')
    d.value = data
  } catch (e: any) {
    error.value = e?.message || '加载失败'
  }
}

onMounted(load)
</script>

<style scoped>
.cards {
  display: grid;
  grid-template-columns: repeat(auto-fill, minmax(140px, 1fr));
  gap: 0.75rem;
  margin-top: 0.5rem;
}
.card {
  background: var(--panel);
  border: 1px solid var(--line);
  border-radius: 10px;
  padding: 1rem 0.85rem;
}
.card.warn { border-color: #e0c48a; background: #fffaf0; }
.n { font-size: 1.6rem; font-weight: 700; font-family: var(--serif); }
.l { color: var(--muted); font-size: 0.85rem; margin-top: 0.25rem; }
</style>
