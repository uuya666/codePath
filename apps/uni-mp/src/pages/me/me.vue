<template>
  <view class="page-pad">
    <view class="title">我的</view>
    <view v-if="auth.token" class="card">
      <view>已登录：{{ auth.displayName || '用户' }}</view>
      <navigator url="/pages/plan/plan" style="display:block;color:#2f6f5e;margin-top:12rpx">学习计划</navigator>
      <navigator url="/pages/interview/interview" style="display:block;color:#2f6f5e;margin-top:8rpx">AI 面试</navigator>
      <navigator url="/pages/mistakes/mistakes" style="display:block;color:#2f6f5e;margin-top:8rpx">错题本</navigator>
      <button class="btn ghost" style="margin-top:20rpx" @click="auth.logout()">退出</button>
    </view>
    <view v-else class="card">
      <view class="muted">登录后可打卡与查看个人成长</view>
      <navigator url="/pages/login/login" class="btn" style="margin-top:16rpx">去登录</navigator>
    </view>
  </view>
</template>

<script setup lang="ts">
import { useAuthStore } from '../../stores/auth'
const auth = useAuthStore()
</script>
