<template>
  <div>
    <h1>我的</h1>
    <div v-if="auth.token" class="card">
      <p>已登录：{{ auth.displayName || '用户' }}</p>
      <p><RouterLink to="/plan">学习计划</RouterLink></p>
      <p><RouterLink to="/interview">AI 面试</RouterLink></p>
      <p><RouterLink to="/mistakes">错题本</RouterLink></p>
      <button class="btn ghost" @click="auth.logout()">退出</button>
    </div>
    <div v-else class="card">
      <p class="muted">登录后可打卡与查看个人成长</p>
      <RouterLink class="btn" to="/login">去登录</RouterLink>
    </div>
  </div>
</template>

<script setup lang="ts">
import { useAuthStore } from '../store'
const auth = useAuthStore()
</script>
