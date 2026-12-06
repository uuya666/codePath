<template>
  <form class="panel form" @submit.prevent="submit">
    <div class="login-brand">
      <img class="brand-mark" src="/favicon.svg" alt="" width="26" height="26" aria-hidden="true" />
      <span class="login-brand__name">CodePath</span>
      <span class="brand-sub">运营</span>
    </div>
    <div class="head">
      <h2 style="font-family:var(--serif);margin:0">运营后台登录</h2>
      <button
        type="button"
        class="btn ghost sm"
        :title="theme.label"
        :aria-label="theme.label"
        @click="theme.toggle()"
      >{{ theme.isDark ? '☀' : '☾' }}</button>
    </div>
    <p class="muted">演示管理员 admin / admin123</p>
    <input class="input" v-model="username" placeholder="用户名" />
    <input class="input" v-model="password" type="password" placeholder="密码" />
    <p v-if="error" class="err">{{ error }}</p>
    <button class="btn" :disabled="loading">{{ loading ? '登录中…' : '登录' }}</button>
  </form>
</template>

<script setup lang="ts">
import { ref } from 'vue'
import { useRouter } from 'vue-router'
import { login } from '../api'
import { useThemeStore } from '../stores/theme'

const router = useRouter()
const theme = useThemeStore()
const username = ref('admin')
const password = ref('admin123')
const error = ref('')
const loading = ref(false)

async function submit() {
  loading.value = true
  error.value = ''
  try {
    await login(username.value, password.value)
    router.push('/lessons')
  } catch (e: any) {
    error.value = e?.message || '登录失败'
  } finally {
    loading.value = false
  }
}
</script>

<style scoped>
.head {
  display: flex;
  align-items: center;
  justify-content: space-between;
  gap: 12px;
}
.btn.sm { padding: 0.3rem 0.55rem; }
</style>
