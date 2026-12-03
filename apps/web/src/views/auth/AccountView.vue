<template>
  <div class="page page--narrow">
    <header class="page-head">
      <div>
        <h1>我的资料</h1>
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
        <RouterLink class="hub-item" to="/resume">简历 / 岗位描述</RouterLink>
        <RouterLink class="hub-item" to="/feedback">问题反馈</RouterLink>
      </nav>

      <form class="panel form" @submit.prevent="save">
        <div class="avatar-field">
          <div class="avatar-frame" aria-hidden="true">
            <img v-if="avatarUrl" class="avatar-frame__img" :src="avatarUrl" alt="" />
            <AppIcon v-else name="user" :size="28" />
          </div>
          <div class="avatar-actions">
            <span class="field-label">头像</span>
            <div class="avatar-btns">
              <label class="btn ghost sm file-btn">
                上传图片
                <input type="file" accept="image/*" @change="onAvatarFile" />
              </label>
              <button v-if="avatarUrl" class="btn ghost sm" type="button" @click="clearAvatar">恢复默认</button>
            </div>
            <p class="muted meta">默认小人图标；图片会压缩后写入资料，框随主题自适应。</p>
          </div>
        </div>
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
import AppIcon from '../../components/AppIcon.vue'
import { http } from '../../api/http'
import { useAuthStore } from '../../stores/auth'

const auth = useAuthStore()
const profile = ref<any>(null)
const displayName = ref('')
const targetRole = ref('')
const prepareWeeks = ref(8)
const avatarUrl = ref('')
const avatarDirty = ref(false)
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
    avatarUrl.value = data?.avatarUrl || ''
    avatarDirty.value = false
    if (auth.token && data?.userId) {
      auth.persist({
        token: auth.token,
        displayName: data.displayName || auth.displayName,
        userId: data.userId,
        avatarUrl: data.avatarUrl || '',
        role: data.role || auth.role,
      })
    }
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
    const payload: Record<string, unknown> = {
      displayName: displayName.value.trim(),
      targetRole: targetRole.value.trim(),
      prepareWeeks: prepareWeeks.value,
    }
    if (avatarDirty.value) payload.avatarUrl = avatarUrl.value || ''
    const { data } = await http.put('/auth/profile', payload)
    auth.applySession(data)
    profile.value = {
      ...(profile.value || {}),
      displayName: data.displayName,
      targetRole: data.targetRole,
      prepareWeeks: prepareWeeks.value,
      learningPathId: data.learningPathId,
      avatarUrl: data.avatarUrl,
      role: data.role,
    }
    avatarUrl.value = data.avatarUrl || ''
    avatarDirty.value = false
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

function clearAvatar() {
  avatarUrl.value = ''
  avatarDirty.value = true
}

async function onAvatarFile(e: Event) {
  const input = e.target as HTMLInputElement
  const file = input.files?.[0]
  input.value = ''
  if (!file) return
  try {
    avatarUrl.value = await compressAvatar(file)
    avatarDirty.value = true
  } catch (err: any) {
    error.value = err?.message || '头像处理失败'
  }
}

/** 压成约 96px JPEG data URL，避免资料接口体过大 */
function compressAvatar(file: File): Promise<string> {
  return new Promise((resolve, reject) => {
    const url = URL.createObjectURL(file)
    const img = new Image()
    img.onload = () => {
      URL.revokeObjectURL(url)
      const size = 96
      const canvas = document.createElement('canvas')
      canvas.width = size
      canvas.height = size
      const ctx = canvas.getContext('2d')
      if (!ctx) {
        reject(new Error('无法处理图片'))
        return
      }
      const min = Math.min(img.width, img.height)
      const sx = (img.width - min) / 2
      const sy = (img.height - min) / 2
      ctx.drawImage(img, sx, sy, min, min, 0, 0, size, size)
      resolve(canvas.toDataURL('image/jpeg', 0.82))
    }
    img.onerror = () => {
      URL.revokeObjectURL(url)
      reject(new Error('图片读取失败'))
    }
    img.src = url
  })
}

onMounted(load)
</script>

<style scoped>
.avatar-field {
  display: flex;
  align-items: center;
  gap: 14px;
}
.avatar-frame {
  width: 64px;
  height: 64px;
  border-radius: 50%;
  overflow: hidden;
  display: grid;
  place-items: center;
  background: var(--solid-bg);
  color: var(--solid-ink);
  box-shadow: inset 0 0 0 2px color-mix(in srgb, var(--ink) 12%, transparent);
  flex: 0 0 auto;
}
.avatar-frame__img { width: 100%; height: 100%; object-fit: cover; }
.avatar-actions { display: grid; gap: 6px; min-width: 0; }
.field-label { font-size: 12.5px; font-weight: 600; color: var(--ink2); }
.avatar-btns { display: flex; flex-wrap: wrap; gap: 8px; }
.file-btn { position: relative; overflow: hidden; cursor: pointer; }
.file-btn input { position: absolute; inset: 0; opacity: 0; cursor: pointer; }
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
