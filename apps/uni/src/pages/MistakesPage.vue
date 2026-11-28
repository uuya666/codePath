<template>
  <div>
    <h1>错题本</h1>
    <p class="muted">最近错题与重练入口</p>
    <p v-if="!auth.token" class="err">请先登录 · <RouterLink to="/login">去登录</RouterLink></p>
    <p v-if="error" class="err">{{ error }}</p>
    <p v-else-if="loading" class="muted">加载中…</p>
    <div v-for="m in items" :key="m.id || m.problemId" class="card">
      <h3 style="margin:0 0 6px">{{ m.problemTitle || ('题目 #' + (m.problemId || m.id)) }}</h3>
      <p class="muted">{{ m.knowledgeNames || '—' }} · {{ m.updatedAt || '' }}</p>
      <a
        v-if="m.problemSlug"
        class="btn ghost"
        :href="webProblem(m.problemSlug)"
        target="_blank"
        rel="noreferrer"
      >去重练</a>
    </div>
    <p v-if="auth.token && !loading && !items.length" class="muted">暂无错题</p>
  </div>
</template>

<script setup lang="ts">
import { onMounted, ref } from 'vue'
import { http } from '../api'
import { useAuthStore } from '../store'

const auth = useAuthStore()
const items = ref<any[]>([])
const loading = ref(false)
const error = ref('')

function webProblem(slug: string) {
  return `http://localhost:5173/problems/${slug}`
}

async function load() {
  if (!auth.token) return
  loading.value = true
  error.value = ''
  try {
    const { data } = await http.get('/mistakes')
    items.value = Array.isArray(data) ? data : (data?.items || [])
  } catch (e: any) {
    error.value = e?.message || '加载失败'
  } finally {
    loading.value = false
  }
}

onMounted(load)
</script>
