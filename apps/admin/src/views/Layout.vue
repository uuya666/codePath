<template>
  <div class="shell">
    <aside class="side">
      <RouterLink class="brand" to="/dashboard" aria-label="CodePath 运营后台">
        <img class="brand-mark" src="/favicon.svg" alt="" width="26" height="26" aria-hidden="true" />
        <span class="brand-name">CodePath<span class="brand-sub">运营</span></span>
      </RouterLink>
      <nav class="nav">
        <RouterLink to="/dashboard">运营看板</RouterLink>
        <RouterLink to="/lessons">章节审核</RouterLink>
        <RouterLink to="/problems">题目管理</RouterLink>
        <RouterLink to="/categories">内容域</RouterLink>
        <RouterLink to="/users">用户</RouterLink>
        <RouterLink to="/feedback">问题反馈</RouterLink>
        <RouterLink to="/audit">审计日志</RouterLink>
        <RouterLink to="/ai-logs">AI 调用</RouterLink>
        <RouterLink to="/retention">数据保留</RouterLink>
        <RouterLink to="/link-check">外链巡检</RouterLink>
        <RouterLink to="/growth">成长值配置</RouterLink>
        <RouterLink to="/system">系统状态</RouterLink>
      </nav>
      <div class="side-foot">
        <button
          type="button"
          class="btn ghost theme-toggle"
          :title="theme.label"
          :aria-label="theme.label"
          @click="theme.toggle()"
        >
          <span aria-hidden="true">{{ theme.isDark ? '☀' : '☾' }}</span>
          {{ theme.isDark ? '浅色' : '深色' }}
        </button>
        <button class="btn ghost" @click="onLogout">退出</button>
      </div>
    </aside>
    <main class="main">
      <RouterView />
    </main>
  </div>
</template>

<script setup lang="ts">
import { useRouter } from 'vue-router'
import { logout } from '../api'
import { useThemeStore } from '../stores/theme'

const router = useRouter()
const theme = useThemeStore()

function onLogout() {
  logout()
  router.push('/login')
}
</script>
