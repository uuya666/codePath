<template>
  <div class="shell">
    <aside class="side">
      <h1>CodePath 运营</h1>
      <RouterLink to="/dashboard">运营看板</RouterLink>
      <RouterLink to="/lessons">章节审核</RouterLink>
      <RouterLink to="/problems">题目管理</RouterLink>
      <RouterLink to="/contests">比赛</RouterLink>
      <RouterLink to="/categories">内容域</RouterLink>
      <RouterLink to="/users">用户</RouterLink>
      <RouterLink to="/audit">审计日志</RouterLink>
      <RouterLink to="/ai-logs">AI 调用</RouterLink>
      <RouterLink to="/retention">数据保留</RouterLink>
      <RouterLink to="/link-check">外链巡检</RouterLink>
      <RouterLink to="/growth">成长值配置</RouterLink>
      <RouterLink to="/system">系统状态</RouterLink>
      <button class="btn ghost" style="margin-top:1rem;color:#dce8e3;border-color:#4a6b61" @click="onLogout">退出</button>
    </aside>
    <main class="main">
      <RouterView />
    </main>
  </div>
</template>

<script setup lang="ts">
import { useRouter } from 'vue-router'
import { logout } from '../api'
const router = useRouter()
function onLogout() {
  logout()
  router.push('/login')
}
</script>
