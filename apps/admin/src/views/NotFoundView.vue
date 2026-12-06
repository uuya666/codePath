<template>
  <div class="wrap">
    <h1>页面不存在</h1>
    <p>该后台路径无效。</p>
    <RouterLink to="/dashboard">返回仪表盘</RouterLink>
  </div>
</template>

<style scoped>
.wrap { padding: 32px 24px; }
h1 { margin: 0 0 8px; font-size: 20px; }
p { margin: 0 0 14px; color: var(--muted); }
</style>
