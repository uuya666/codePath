<template>
  <div>
    <h1>学习计划</h1>
    <p class="muted">按路线 / 错题 / 薄弱点生成下一步</p>
    <p v-if="!auth.token" class="err">请先登录</p>
    <p v-if="error" class="err">{{ error }}</p>
    <button v-if="auth.token" class="btn" :disabled="busy" @click="refresh">重新生成</button>
    <div v-if="plan" class="card" style="margin-top:12px">
      <h2 style="margin-top:0">{{ plan.pathName }}</h2>
      <p class="muted">进度 {{ plan.progressPercent }}% · {{ plan.targetRole }}</p>
      <p>{{ plan.summary }}</p>
      <ol>
        <li v-for="s in plan.steps || []" :key="s.order">
          <strong>{{ s.title }}</strong>
          <div class="muted">{{ s.reason }}</div>
        </li>
      </ol>
    </div>
  </div>
</template>

<script setup lang="ts">
import { onMounted, ref } from 'vue'
import { http } from '../api'
import { useAuthStore } from '../store'

const auth = useAuthStore()
const plan = ref<any>(null)
const error = ref('')
const busy = ref(false)

async function load() {
  if (!auth.token) return
  try {
    const { data } = await http.get('/learning-plan/me')
    plan.value = data
  } catch (e: any) {
    error.value = e?.message || '加载失败'
  }
}

async function refresh() {
  busy.value = true
  error.value = ''
  try {
    const { data } = await http.post('/learning-plan/refresh')
    plan.value = data
  } catch (e: any) {
    error.value = e?.message || '生成失败'
  } finally {
    busy.value = false
  }
}

onMounted(load)
</script>
