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
      <h1>注册并选择路线</h1>
      <p class="sub">MVP-01：注册登录并选择一条学习路线</p>

      <label class="field">
        <span>用户名</span>
        <input
          ref="userInput"
          class="input"
          v-model="form.username"
          autocomplete="username"
          placeholder="用户名"
          required
        />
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

      <p class="foot">
        已有账号？
        <RouterLink :to="loginTo">直接登录</RouterLink>
      </p>
    </form>
  </div>
</template>

<script setup lang="ts">
import { computed, nextTick, onMounted, reactive, ref } from 'vue'
import { useRoute, useRouter } from 'vue-router'
import AppIcon from '../../components/AppIcon.vue'
import { useAuthStore } from '../../stores/auth'
import { useSettingsStore } from '../../stores/settings'

const auth = useAuthStore()
const settings = useSettingsStore()
const route = useRoute()
const router = useRouter()
const error = ref('')
const loading = ref(false)
const userInput = ref<HTMLInputElement | null>(null)
const form = reactive({
  username: '',
  password: '',
  displayName: '',
  targetRole: 'Java后端',
  prepareWeeks: 12,
})

onMounted(async () => {
  await nextTick()
  userInput.value?.focus()
})

const loginTo = computed(() => {
  const redirect = typeof route.query.redirect === 'string' ? route.query.redirect : ''
  return redirect ? { path: '/login', query: { redirect } } : '/login'
})

async function onSubmit() {
  loading.value = true
  error.value = ''
  try {
    await auth.register(form)
    const redirect = typeof route.query.redirect === 'string' ? route.query.redirect : ''
    router.push(redirect ? { path: '/path', query: { redirect } } : '/path')
  } catch (e: any) {
    error.value = e?.message || '注册失败'
  } finally {
    loading.value = false
  }
}
</script>
