<template>
  <view class="page">
    <view class="page-head">
      <view class="page-head__main">
        <view class="eyebrow">
          <view class="eyebrow__pip" />
          <text>移动端 · 精简版</text>
        </view>
        <view class="page-title">求职训练随身版</view>
        <view class="page-sub">学习站 · 刷题 · AI 面试 · 成长打卡</view>
      </view>
    </view>

    <view class="section-head">
      <view class="section-title">快捷入口</view>
      <text class="section-note mono">06</text>
    </view>

    <view class="entries">
      <navigator
        v-for="e in entries"
        :key="e.url"
        :url="e.url"
        class="entry"
        hover-class="card--press"
        hover-stay-time="80"
      >
        <view class="entry__mark">{{ e.mark }}</view>
        <view class="entry__title">{{ e.label }}</view>
        <view class="entry__hint">{{ e.hint }}</view>
      </navigator>
    </view>
  </view>
</template>

<script setup lang="ts">
const entries = [
  { mark: '课', label: '七域课程', hint: '按内容域浏览', url: '/pages/learn/learn' },
  { mark: '计', label: '学习计划', hint: '按薄弱点生成', url: '/pages/plan/plan' },
  { mark: '面', label: 'AI 面试', hint: '精简文本流程', url: '/pages/interview/interview' },
  { mark: '错', label: '错题本', hint: '最近做错的题', url: '/pages/mistakes/mistakes' },
  { mark: '成', label: '成长打卡', hint: '连续天数与排行榜', url: '/pages/growth/growth' },
  { mark: '我', label: '我的', hint: '账号与退出', url: '/pages/me/me' },
]
</script>

<style scoped>
.entries {
  display: flex;
  flex-wrap: wrap;
  gap: 10px;
}
.entry {
  display: flex;
  flex-direction: column;
  width: calc(50% - 5px);
  padding: 14px;
  border: 1px solid var(--line);
  border-radius: var(--radius);
  background: var(--panel);
  transition: border-color 180ms var(--ease), background 180ms var(--ease);
}
.entry__mark {
  display: flex;
  align-items: center;
  justify-content: center;
  width: 36px;
  height: 36px;
  border: 1px solid var(--line);
  border-radius: 10px;
  background: #fbfcfe;
  font-size: 14px;
  font-weight: 600;
  color: var(--ink2);
}
.entry__title {
  margin-top: 10px;
  font-size: 14.5px;
  font-weight: 600;
  letter-spacing: -0.2px;
  color: var(--ink);
}
.entry__hint {
  margin-top: 3px;
  font-size: 12px;
  line-height: 1.5;
  color: var(--muted);
}
</style>
