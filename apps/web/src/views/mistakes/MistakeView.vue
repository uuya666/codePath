<template>
  <div class="content-area" style="max-width:860px;margin:0 auto">
    <h1 style="font-family:var(--font-serif)">错题本</h1>
    <p class="muted">关联知识点、最近提交代码与重练入口</p>
    <p v-if="!auth.token" class="err">请先登录</p>
    <p v-if="error" class="err">{{ error }} <button class="btn ghost" @click="load">重试</button></p>
    <div v-for="m in items" :key="m.id" class="panel" style="padding:1rem;margin:0.75rem 0">
      <h3 style="margin:0 0 0.4rem">{{ m.problemTitle }}</h3>
      <p class="muted">知识点：{{ m.knowledgeNames || '未关联' }}</p>
      <p class="muted" v-if="m.lastLanguage">语言：{{ m.lastLanguage }} · 提交 #{{ m.lastSubmissionId }}</p>
      <details v-if="m.lastCode" class="code-wrap">
        <summary>最近一次代码</summary>
        <pre><code>{{ m.lastCode }}</code></pre>
      </details>
      <p v-else class="muted">暂无保存的源码（旧提交可能仅有哈希 {{ m.lastCodeHash?.slice(0, 12) }}…）</p>
      <RouterLink class="btn ghost" :to="`/problems/${m.problemSlug}`">重练</RouterLink>
    </div>
    <p v-if="auth.token && !items.length && !error" class="muted">暂无错题</p>
  </div>
</template>

<script setup lang="ts">
import { onMounted, ref } from 'vue'
import { http } from '../../api/http'
import { useAuthStore } from '../../stores/auth'

const auth = useAuthStore()
const items = ref<any[]>([])
const error = ref('')

async function load() {
  if (!auth.token) return
  try {
    const { data } = await http.get('/mistakes')
    items.value = data || []
  } catch (e: any) {
    error.value = e?.message || '错题本加载失败'
  }
}

onMounted(load)
</script>

<style scoped>
.code-wrap { margin: 0.5rem 0 0.75rem; }
.code-wrap summary { cursor: pointer; color: var(--muted); }
.code-wrap pre {
  margin: 0.5rem 0 0;
  padding: 0.75rem;
  border-radius: 8px;
  background: #1e1e1e;
  color: #d4d4d4;
  overflow: auto;
  max-height: 240px;
  font-size: 0.85rem;
}
</style>
