<template>
  <div class="page page--narrow">
    <header class="page-head">
      <div>
        <h1>我的资料</h1>
        <p class="sub">更新展示名与求职目标；学习路线请到「学习路线」页调整</p>
      </div>
      <div class="page-actions">
        <RouterLink class="btn ghost" to="/path">学习路线</RouterLink>
        <RouterLink class="btn ghost" to="/plan">学习计划</RouterLink>
        <RouterLink class="btn ghost" to="/favorites">我的收藏</RouterLink>
      </div>
    </header>

    <p v-if="!auth.token" class="notice notice--warn">
      请先
      <RouterLink :to="{ path: '/login', query: { redirect: '/account' } }">登录</RouterLink>
    </p>
    <p v-if="error" class="notice notice--err">{{ error }}</p>
    <p v-if="ok" class="notice notice--ok">{{ ok }}</p>
    <p v-if="loading" class="empty">资料加载中…</p>

    <template v-else-if="auth.token">
      <nav class="hub" aria-label="快捷入口">
        <RouterLink class="hub-item" to="/practice">练习沙箱</RouterLink>
        <RouterLink class="hub-item" to="/camps">项目集训营</RouterLink>
        <RouterLink class="hub-item" to="/submissions">提交记录</RouterLink>
        <RouterLink class="hub-item" to="/mistakes">错题本</RouterLink>
        <RouterLink class="hub-item" to="/training">训练反馈</RouterLink>
        <RouterLink class="hub-item" to="/interview">AI 面试</RouterLink>
        <RouterLink class="hub-item" to="/growth">打卡日历</RouterLink>
        <RouterLink class="hub-item" to="/resume">简历 / JD</RouterLink>
      </nav>

      <form class="panel form" @submit.prevent="save">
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

      <form class="panel form pwd" @submit.prevent="changePassword">
        <h2 class="block-title">修改密码</h2>
        <label class="field">
          <span>当前密码</span>
          <input class="input" v-model="currentPassword" type="password" autocomplete="current-password" required />
        </label>
        <label class="field">
          <span>新密码</span>
          <input class="input" v-model="newPassword" type="password" autocomplete="new-password" minlength="6" required />
        </label>
        <label class="field">
          <span>确认新密码</span>
          <input class="input" v-model="confirmPassword" type="password" autocomplete="new-password" minlength="6" required />
        </label>
        <p v-if="pwdError" class="notice notice--err">{{ pwdError }}</p>
        <p v-if="pwdOk" class="notice notice--ok">{{ pwdOk }}</p>
        <button class="btn ghost" type="submit" :disabled="pwdSaving">{{ pwdSaving ? '提交中…' : '更新密码' }}</button>
      </form>
    </template>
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

const currentPassword = ref('')
const newPassword = ref('')
const confirmPassword = ref('')
const pwdSaving = ref(false)
const pwdError = ref('')
const pwdOk = ref('')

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

async function changePassword() {
  pwdError.value = ''
  pwdOk.value = ''
  if (newPassword.value !== confirmPassword.value) {
    pwdError.value = '两次输入的新密码不一致'
    return
  }
  pwdSaving.value = true
  try {
    await http.put('/auth/password', {
      currentPassword: currentPassword.value,
      newPassword: newPassword.value,
    })
    currentPassword.value = ''
    newPassword.value = ''
    confirmPassword.value = ''
    pwdOk.value = '密码已更新'
  } catch (e: any) {
    pwdError.value = e?.message || '修改失败'
  } finally {
    pwdSaving.value = false
  }
}

onMounted(load)
</script>

<style scoped>
.hub {
  display: flex;
  flex-wrap: wrap;
  gap: 8px;
  margin: 0 0 16px;
}
.hub-item {
  display: inline-flex;
  align-items: center;
  padding: 6px 12px;
  border: 1px solid var(--line);
  border-radius: 999px;
  background: var(--panel);
  color: var(--ink2);
  font-size: 12.5px;
  font-weight: 550;
  text-decoration: none;
  transition: border-color 160ms var(--ease), color 160ms var(--ease), background 160ms var(--ease);
}
.hub-item:hover {
  border-color: var(--link-hover-border, var(--line));
  color: var(--ink);
  background: var(--ghost-hover, var(--line-soft));
}
.form {
  padding: 20px 22px;
  display: grid;
  gap: 14px;
  max-width: 480px;
}
.pwd { margin-top: 16px; }
.block-title {
  margin: 0;
  font-size: 15px;
  font-weight: 650;
  letter-spacing: -0.2px;
}
.field { display: grid; gap: 6px; }
.field > span { font-size: 12.5px; font-weight: 600; color: var(--ink2); }
.meta { margin: 0; font-size: 12.5px; }
</style>
