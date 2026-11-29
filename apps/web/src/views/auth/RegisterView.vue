<template>
  <div class="auth-page">
    <form class="auth-card" @submit.prevent="onSubmit">
      <div class="auth-top">
        <img class="mark" src="/favicon.svg" alt="" width="34" height="34" aria-hidden="true" />
        <button
          type="button"
          class="icon-btn"
          :title="theme.label"
          :aria-label="theme.label"
          @click="theme.toggle()"
        >
          <span aria-hidden="true">{{ theme.isDark ? '☀' : '☾' }}</span>
        </button>
      </div>
      <h1>注册并选择路线</h1>
      <p class="sub">MVP-01：注册登录并选择一条学习路线</p>

      <label class="field">
        <span>用户名</span>
        <input class="input" v-model="form.username" autocomplete="username" placeholder="用户名" required />
      </label>
      <label class="field">
        <span>密码</span>
        <input class="input" v-model="form.password" type="password" autocomplete="new-password" placeholder="密码（至少 6 位）" required />
      </label>
      <label class="field">
        <span>昵称</span>
        <input class="input" v-model="form.displayName" placeholder="昵称" required />
      </label>
      <label class="field">
        <span>目标岗位</span>
        <input class="input" v-model="form.targetRole" placeholder="如：Java 后端" required />
      </label>
      <label class="field">
        <span>准备周期（周）</span>
        <input class="input" v-model.number="form.prepareWeeks" type="number" min="1" placeholder="准备周期（周）" required />
      </label>

      <p v-if="error" class="notice notice--err">{{ error }}</p>

      <button class="btn lg block" :disabled="loading">{{ loading ? '提交中…' : '完成注册' }}</button>

      <p class="foot">已有账号？<RouterLink to="/login">直接登录</RouterLink></p>
    </form>
  </div>
</template>

<script setup lang="ts">
import { reactive, ref } from 'vue'
import { useRouter } from 'vue-router'
import { useAuthStore } from '../../stores/auth'
import { useThemeStore } from '../../stores/theme'

const auth = useAuthStore()
const theme = useThemeStore()
const router = useRouter()
const error = ref('')
const loading = ref(false)
const form = reactive({
  username: '',
  password: '',
  displayName: '',
  targetRole: 'Java后端',
  prepareWeeks: 12,
})

async function onSubmit() {
  loading.value = true
  error.value = ''
  try {
    await auth.register(form)
    router.push('/path')
  } catch (e: any) {
    error.value = e?.message || '注册失败'
  } finally {
    loading.value = false
  }
}
</script>
