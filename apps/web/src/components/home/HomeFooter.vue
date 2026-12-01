<template>
  <footer class="hf">
    <div class="hf-wrap">
      <div class="hf-cols">
        <div class="hf-brand">
          <div class="hf-mark-row">
            <img class="hf-mark" src="/favicon.svg" alt="" width="27" height="27" aria-hidden="true" />
            <b>CodePath</b>
            <span class="hf-ver">v0.1</span>
          </div>
          <p>课程、题库、AI 面试与社区串成一条学习线：进得去章节，也练得到题。</p>
        </div>

        <nav class="hf-col" aria-label="内容">
          <b>内容</b>
          <RouterLink to="/learn">课程中心</RouterLink>
          <RouterLink to="/favorites">我的收藏</RouterLink>
          <RouterLink to="/problems">题库</RouterLink>
          <RouterLink to="/camps">项目集训营</RouterLink>
          <RouterLink to="/practice">练习沙箱</RouterLink>
        </nav>

        <nav class="hf-col" aria-label="产品">
          <b>产品</b>
          <RouterLink to="/path">学习路径</RouterLink>
          <RouterLink to="/interview">模拟面试</RouterLink>
          <RouterLink to="/mistakes">错题本</RouterLink>
          <RouterLink to="/growth">打卡日历</RouterLink>
          <RouterLink to="/community">社区</RouterLink>
        </nav>

        <nav class="hf-col" aria-label="工具">
          <b>工具</b>
          <RouterLink to="/training">训练反馈</RouterLink>
          <RouterLink to="/submissions">提交记录</RouterLink>
          <RouterLink to="/resume">简历 / JD</RouterLink>
          <RouterLink to="/plan">学习计划</RouterLink>
          <RouterLink to="/account">我的资料</RouterLink>
        </nav>
      </div>

      <div class="hf-bar">
        <span>{{ totalText }}</span>
        <span>© {{ year }} CodePath</span>
        <span class="hf-r">⌘K 聚焦搜索</span>
      </div>
    </div>
  </footer>
</template>

<script setup lang="ts">
import { computed } from 'vue'

const props = defineProps<{ total?: number | null }>()

const year = new Date().getFullYear()

const totalText = computed(() =>
  typeof props.total === 'number' ? `在库 ${props.total.toLocaleString('en-US')} 门课程` : '课程持续更新中',
)
</script>

<style scoped>
.hf {
  margin-top: 56px;
  border-top: 1px solid var(--hp-line, #e8eaf0);
  background: transparent;
}
.hf-wrap {
  max-width: 1200px;
  margin: 0 auto;
  padding: 44px 24px 0;
}
.hf-cols {
  display: grid;
  grid-template-columns: 1.6fr 1fr 1fr 1fr;
  gap: 32px;
  padding-bottom: 38px;
}
.hf-mark-row {
  display: flex;
  align-items: center;
  gap: 9px;
  margin-bottom: 12px;
}
.hf-mark {
  width: 27px;
  height: 27px;
  border-radius: 8px;
  display: block;
}
.hf-mark-row b {
  font-size: 15px;
  font-weight: 700;
  letter-spacing: -0.25px;
  color: var(--hp-ink, #0d1017);
}
.hf-ver {
  font-family: var(--hp-mono, ui-monospace, monospace);
  font-size: 10.5px;
  color: var(--hp-muted, #6a7180);
  border: 1px solid var(--hp-line, #e8eaf0);
  border-radius: 999px;
  padding: 1px 7px;
  background: var(--hp-card, var(--panel));
  font-variant-numeric: tabular-nums;
}
.hf-brand p {
  margin: 0;
  max-width: 280px;
  font-size: 12.8px;
  line-height: 1.75;
  color: var(--hp-muted, #6a7180);
}
.hf-col b {
  display: block;
  margin-bottom: 11px;
  font-size: 12px;
  font-weight: 500;
  letter-spacing: 0.05em;
  color: var(--hp-muted, #6a7180);
}
.hf-col a {
  display: block;
  padding: 4px 0;
  font-size: 13px;
  color: var(--hp-ink2, #39404e);
  text-decoration: none;
}
.hf-col a:hover {
  color: var(--hp-ink, #0d1017);
}
.hf-bar {
  display: flex;
  align-items: center;
  gap: 16px;
  height: 56px;
  border-top: 1px solid var(--hp-line, #e8eaf0);
  font-size: 11.5px;
  color: var(--hp-muted, #6a7180);
  font-variant-numeric: tabular-nums;
}
.hf-r {
  margin-left: auto;
  font-family: var(--hp-mono, ui-monospace, monospace);
  font-size: 11px;
}

@media (max-width: 900px) {
  .hf-cols {
    grid-template-columns: 1fr 1fr;
    gap: 28px 24px;
  }
}
@media (max-width: 680px) {
  .hf-wrap {
    padding: 32px 18px 0;
  }
  .hf-cols {
    grid-template-columns: 1fr;
    gap: 24px;
    padding-bottom: 28px;
  }
  .hf-bar {
    height: auto;
    padding: 16px 0;
    flex-wrap: wrap;
    gap: 6px 14px;
  }
  .hf-r {
    margin-left: 0;
  }
}
</style>
