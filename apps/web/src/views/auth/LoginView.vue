<template>
  <form class="panel form" @submit.prevent="onSubmit">
    <h1 style="font-family: var(--font-serif); margin: 0">登录 CodePath</h1>
    <p class="muted">演示账号 demo / demo123</p>
    <input class="input" v-model="username" placeholder="用户名" required />
    <input class="input" v-model="password" type="password" placeholder="密码" required />
    <p v-if="error" class="err">{{ error }}</p>
    <button class="btn" :disabled="loading">{{ loading ? '登录中…' : '登录' }}</button>
    <RouterLink to="/register">没有账号？注册并选择学习路线</RouterLink>
  </form>
</template>

<script setup lang="ts">
import { ref } from 'vue'
import { useRouter } from 'vue-router'
import { useAuthStore } from '../../stores/auth'

const auth = useAuthStore()
const router = useRouter()
const username = ref('demo')
const password = ref('demo123')
const error = ref('')
const loading = ref(false)

async function onSubmit() {
  loading.value = true
  error.value = ''
  try {
    await auth.login(username.value, password.value)
    router.push('/learn')
  } catch (e: any) {
    error.value = e?.message || '登录失败'
  } finally {
    loading.value = false
  }
}
</script>
