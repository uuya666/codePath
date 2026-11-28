<template>
  <view class="page auth">
    <view class="card auth__card">
      <image class="auth__mark" src="/static/logo.png" mode="aspectFit" />
      <view class="auth__title">登录码路</view>
      <view class="auth__sub">登录后可同步学习计划、面试记录与错题本</view>

      <view class="field">
        <text class="field__label">用户名</text>
        <view class="input" :class="{ 'input--focus': focusKey === 'username' }">
          <input
            v-model="username"
            class="input__control"
            placeholder="请输入用户名"
            placeholder-class="ph"
            @focus="focusKey = 'username'"
            @blur="focusKey = ''"
          />
        </view>
      </view>

      <view class="field">
        <text class="field__label">密码</text>
        <view class="input" :class="{ 'input--focus': focusKey === 'password' }">
          <input
            v-model="password"
            class="input__control"
            password
            placeholder="请输入密码"
            placeholder-class="ph"
            @focus="focusKey = 'password'"
            @blur="focusKey = ''"
          />
        </view>
      </view>

      <view v-if="error" class="notice notice--err">{{ error }}</view>

      <button class="btn btn--block auth__btn" :disabled="busy" hover-class="btn--press" @click="login">
        {{ busy ? '登录中…' : '登录' }}
      </button>
    </view>
  </view>
</template>

<script setup lang="ts">
import { ref } from 'vue'
import { http } from '../../utils/http'
import { useAuthStore } from '../../stores/auth'

const auth = useAuthStore()
const username = ref('demo')
const password = ref('demo123')
const error = ref('')
const busy = ref(false)
const focusKey = ref('')

async function login() {
  busy.value = true
  error.value = ''
  try {
    const { data } = await http.post<any>('/auth/login', {
      username: username.value,
      password: password.value,
    })
    auth.setSession(data.token || data.accessToken, data.displayName || username.value)
    uni.reLaunch({ url: '/pages/me/me' })
  } catch (e: any) {
    error.value = e?.message || '登录失败'
  } finally {
    busy.value = false
  }
}
</script>

<style scoped>
.auth { padding-top: 24px; }
.auth__card {
  padding: 22px 18px 20px;
  border-radius: 16px;
}
.auth__mark {
  width: 34px;
  height: 34px;
  border-radius: 9px;
  display: block;
}
.auth__title {
  margin-top: 14px;
  font-size: 21px;
  font-weight: 700;
  letter-spacing: -0.6px;
  color: var(--ink);
}
.auth__sub {
  margin: 6px 0 18px;
  font-size: 13px;
  line-height: 1.7;
  color: var(--muted);
}
.auth__btn { margin-top: 4px; }
</style>
