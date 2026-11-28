<template>
  <view class="page-pad">
    <view class="title">求职训练随身版</view>
    <view class="muted" style="margin:0 24rpx 16rpx">学习站 · 刷题 · AI 面试 · 成长打卡</view>
    <view class="card">
      <view style="font-weight:600;margin-bottom:12rpx">快捷入口</view>
      <navigator url="/pages/learn/learn">七域课程</navigator>
      <navigator url="/pages/plan/plan">个性化学习计划</navigator>
      <navigator url="/pages/interview/interview">AI 面试</navigator>
      <navigator url="/pages/mistakes/mistakes">错题本</navigator>
      <navigator url="/pages/growth/growth">打卡 / 排行榜</navigator>
      <navigator url="/pages/me/me">我的</navigator>
    </view>
  </view>
</template>

<style scoped>
navigator { display: block; color: #2f6f5e; padding: 12rpx 0; }
</style>
