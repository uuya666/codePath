<template>
  <div>
    <h1>登录</h1>
    <div class="card">
      <input class="input" v-model="username" placeholder="用户名" />
      <input class="input" v-model="password" type="password" placeholder="密码" />
      <p v-if="error" class="err">{{ error }}</p>
      <button class="btn" :disabled="busy" @click="login">登录</button>
    </div>
  </div>
</template>

<script setup lang="ts">
import { ref } from 'vue'
import { useRouter } from 'vue-router'
import { http } from '../api'
import { useAuthStore } from '../store'

const router = useRouter()
const auth = useAuthStore()
const username = ref('demo')
const password = ref('demo123')
const error = ref('')
const busy = ref(false)

async function login() {
  busy.value = true
  error.value = ''
  try {
    const { data } = await http.post('/auth/login', {
      username: username.value,
      password: password.value,
    })
    auth.setSession(data.token || data.accessToken, data.displayName || username.value)
    router.replace('/me')
  } catch (e: any) {
    error.value = e?.message || '登录失败'
  } finally {
    busy.value = false
  }
}
</script>
