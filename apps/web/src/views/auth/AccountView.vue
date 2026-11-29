<template>
  <div class="page page--narrow">
    <header class="page-head">
      <div>
        <span class="eyebrow"><i class="pip" aria-hidden="true" />账户 · 资料</span>
        <h1>我的资料</h1>
        <p class="sub">更新展示名与求职目标；学习路线请到「学习路线」页调整</p>
      </div>
      <div class="page-actions">
        <RouterLink class="btn ghost" to="/path">学习路线</RouterLink>
      </div>
    </header>

    <p v-if="!auth.token" class="notice notice--warn">请先登录</p>
    <p v-if="error" class="notice notice--err">{{ error }}</p>
    <p v-if="ok" class="notice notice--info">{{ ok }}</p>
    <p v-if="loading" class="empty">资料加载中…</p>

    <form v-else-if="auth.token" class="panel form" @submit.prevent="save">
      <label class="field">
        <span>用户名</span>
        <input class="input" :value="profile?.username || ''" disabled />
      </label>
      <label class="field">
        <span>展示名</span>
        <input class="input" v-model="displayName" maxlength="64" required />
      </label>
      <label class="field">
        <span>目标岗位</span>
        <input class="input" v-model="targetRole" placeholder="如：Java 后端" />
      </label>
      <label class="field">
        <span>准备周数</span>
        <input class="input" type="number" min="1" max="52" v-model.number="prepareWeeks" />
      </label>
      <p class="muted meta">学习路线 ID：{{ profile?.learningPathId ?? '—' }} · 角色 {{ profile?.role || 'USER' }}</p>
      <button class="btn" type="submit" :disabled="saving">{{ saving ? '保存中…' : '保存资料' }}</button>
    </form>
  </div>
</template>

<script setup lang="ts">
import { onMounted, ref } from 'vue'
import { http } from '../../api/http'
import { useAuthStore } from '../../stores/auth'

const auth = useAuthStore()
const profile = ref<any>(null)
const displayName = ref('')
const targetRole = ref('')
const prepareWeeks = ref(8)
const loading = ref(false)
const saving = ref(false)
const error = ref('')
const ok = ref('')

async function load() {
  if (!auth.token) return
  loading.value = true
  error.value = ''
  ok.value = ''
  try {
    const { data } = await http.get('/auth/me')
    profile.value = data
    displayName.value = data?.displayName || ''
    targetRole.value = data?.targetRole || ''
    prepareWeeks.value = data?.prepareWeeks || 8
  } catch (e: any) {
    error.value = e?.message || '加载失败'
  } finally {
    loading.value = false
  }
}

async function save() {
  saving.value = true
  error.value = ''
  ok.value = ''
  try {
    const { data } = await http.put('/auth/profile', {
      displayName: displayName.value.trim(),
      targetRole: targetRole.value.trim(),
      prepareWeeks: prepareWeeks.value,
    })
    auth.applySession(data)
    profile.value = {
      ...(profile.value || {}),
      displayName: data.displayName,
      targetRole: data.targetRole,
      prepareWeeks: prepareWeeks.value,
      learningPathId: data.learningPathId,
    }
    ok.value = '已保存'
  } catch (e: any) {
    error.value = e?.message || '保存失败'
  } finally {
    saving.value = false
  }
}

onMounted(load)
</script>

<style scoped>
.form {
  padding: 20px 22px;
  display: grid;
  gap: 14px;
  max-width: 480px;
}
.field { display: grid; gap: 6px; }
.field > span { font-size: 12.5px; font-weight: 600; color: var(--ink2); }
.meta { margin: 0; font-size: 12.5px; }
</style>
