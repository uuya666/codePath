<template>
  <form class="panel form" @submit.prevent="onSubmit">
    <h1 style="font-family: var(--font-serif); margin: 0">注册并选择路线</h1>
    <p class="muted">MVP-01：注册登录并选择一条学习路线</p>
    <input class="input" v-model="form.username" placeholder="用户名" required />
    <input class="input" v-model="form.password" type="password" placeholder="密码（至少 6 位）" required />
    <input class="input" v-model="form.displayName" placeholder="昵称" required />
    <input class="input" v-model="form.targetRole" placeholder="目标岗位，如 Java后端" required />
    <input class="input" v-model.number="form.prepareWeeks" type="number" min="1" placeholder="准备周期（周）" required />
    <p v-if="error" class="err">{{ error }}</p>
    <button class="btn" :disabled="loading">{{ loading ? '提交中…' : '完成注册' }}</button>
  </form>
</template>

<script setup lang="ts">
import { reactive, ref } from 'vue'
import { useRouter } from 'vue-router'
import { useAuthStore } from '../../stores/auth'

const auth = useAuthStore()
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
    router.push('/learn')
  } catch (e: any) {
    error.value = e?.message || '注册失败'
  } finally {
    loading.value = false
  }
}
</script>
