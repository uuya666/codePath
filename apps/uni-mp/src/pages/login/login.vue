<template>
  <view class="page-pad">
    <view class="title">登录</view>
    <view class="card">
      <input class="input" v-model="username" placeholder="用户名" />
      <input class="input" v-model="password" password placeholder="密码" />
      <view v-if="error" class="err" style="margin-bottom:12rpx">{{ error }}</view>
      <button class="btn" :disabled="busy" @click="login">登录</button>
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
