<template>
  <div class="auth-page">
    <form class="auth-card" @submit.prevent="onSubmit">
      <div class="auth-top">
        <img class="mark" src="/favicon.svg" alt="" width="34" height="34" aria-hidden="true" />
        <button
          type="button"
          class="icon-btn"
          title="设置"
          aria-label="设置"
          @click="settings.openPicker('theme')"
        >
          <AppIcon name="settings" :size="16" />
        </button>
      </div>
      <h1>登录 CodePath</h1>
      <p class="sub">演示账号 demo / demo123</p>

      <label class="field">
        <span>用户名</span>
        <input
          ref="userInput"
          class="input"
          v-model="username"
          autocomplete="username"
          placeholder="用户名"
          required
        />
      </label>
      <label class="field">
        <span>密码</span>
        <input class="input" v-model="password" type="password" autocomplete="current-password" placeholder="密码" required />
      </label>

      <p v-if="error" class="notice notice--err">{{ error }}</p>

      <button class="btn lg block" :disabled="loading">{{ loading ? '登录中…' : '登录' }}</button>

      <p class="foot">
        没有账号？
        <RouterLink :to="registerTo">注册并选择学习路线</RouterLink>
      </p>
    </form>
  </div>
</template>

<script setup lang="ts">
import { computed, nextTick, onMounted, ref } from 'vue'
import { useRoute, useRouter } from 'vue-router'
import AppIcon from '../../components/AppIcon.vue'
import { useAuthStore } from '../../stores/auth'
import { useSettingsStore } from '../../stores/settings'
import { safeRedirect } from '../../utils/redirect'

const auth = useAuthStore()
const settings = useSettingsStore()
const route = useRoute()
const router = useRouter()
const username = ref('demo')
const password = ref('demo123')
const error = ref('')
const loading = ref(false)
const userInput = ref<HTMLInputElement | null>(null)

onMounted(async () => {
  await nextTick()
  userInput.value?.focus()
  userInput.value?.select()
})

const registerTo = computed(() => {
  const redirect = typeof route.query.redirect === 'string' ? route.query.redirect : ''
  return redirect ? { path: '/register', query: { redirect } } : '/register'
})

async function onSubmit() {
  loading.value = true
  error.value = ''
  try {
    await auth.login(username.value, password.value)
    router.push(safeRedirect(route.query.redirect, '/learn'))
  } catch (e: any) {
    error.value = e?.message || '登录失败'
  } finally {
    loading.value = false
  }
}
</script>
