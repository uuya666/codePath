<template>
  <view class="page">
    <view class="page-head">
      <view class="page-head__main">
        <view class="page-title">我的</view>
        <view class="page-sub">账号、快捷入口与退出</view>
      </view>
    </view>

    <template v-if="auth.token">
      <view class="card profile">
        <view class="avatar">{{ (auth.displayName || '我').slice(0, 1) }}</view>
        <view class="profile__main">
          <view class="profile__name">{{ auth.displayName || '用户' }}</view>
          <view class="profile__meta">
            <text class="tag tag--blue">已登录</text>
          </view>
        </view>
      </view>

      <view class="rows nav">
        <navigator url="/pages/plan/plan" class="nav-wrap">
          <view class="row" hover-class="row--press" hover-stay-time="80">
            <view class="row__main"><view class="row__title">学习计划</view></view>
            <view class="chev" />
          </view>
        </navigator>
        <navigator url="/pages/interview/interview" class="nav-wrap">
          <view class="row" hover-class="row--press" hover-stay-time="80">
            <view class="row__main"><view class="row__title">AI 面试</view></view>
            <view class="chev" />
          </view>
        </navigator>
        <navigator url="/pages/mistakes/mistakes" class="nav-wrap">
          <view class="row" hover-class="row--press" hover-stay-time="80">
            <view class="row__main"><view class="row__title">错题本</view></view>
            <view class="chev" />
          </view>
        </navigator>
        <navigator url="/pages/growth/growth" class="nav-wrap">
          <view class="row" hover-class="row--press" hover-stay-time="80">
            <view class="row__main"><view class="row__title">成长与排行</view></view>
            <view class="chev" />
          </view>
        </navigator>
      </view>

      <button class="btn btn--ghost btn--block logout" hover-class="btn--ghost-hover" @click="onLogout">退出登录</button>
    </template>

    <template v-else>
      <view class="notice notice--info">
        <text>登录后可打卡、查看个人成长与错题记录。</text>
        <view class="notice__row">
          <navigator url="/pages/login/login" class="btn btn--sm">去登录</navigator>
        </view>
      </view>
    </template>
  </view>
</template>

<script setup lang="ts">
import { useAuthStore } from '../../stores/auth'

const auth = useAuthStore()

function onLogout() {
  auth.logout()
}
</script>

<style scoped>
.profile {
  display: flex;
  align-items: center;
  gap: 12px;
  padding: 16px;
}
.avatar {
  flex: none;
  display: flex;
  align-items: center;
  justify-content: center;
  width: 44px;
  height: 44px;
  border-radius: 50%;
  background: var(--ink);
  color: #fff;
  font-size: 15px;
  font-weight: 700;
}
.profile__main { flex: 1; min-width: 0; }
.profile__name {
  font-size: 16px;
  font-weight: 700;
  letter-spacing: -0.3px;
  color: var(--ink);
}
.profile__meta { margin-top: 5px; }
.nav { margin-top: 12px; }
.nav-wrap { display: block; }
.logout { margin-top: 20px; }
</style>
