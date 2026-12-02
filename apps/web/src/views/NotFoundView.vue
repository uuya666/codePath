<template>
  <div class="page page--narrow">
    <section class="panel not-found">
      <h1>页面不存在</h1>
      <p class="sub">链接可能无效，或内容尚未发布。</p>
      <div class="acts">
        <RouterLink class="btn" to="/">回首页</RouterLink>
        <RouterLink class="btn ghost" to="/learn">学习站</RouterLink>
        <RouterLink class="btn ghost" to="/problems">题库</RouterLink>
      </div>
    </section>
  </div>
</template>

<style scoped>
.not-found { padding: 28px 24px; }
.not-found h1 { margin: 0 0 8px; font-size: 22px; }
.sub { margin: 0 0 16px; color: var(--muted); }
.acts { display: flex; flex-wrap: wrap; gap: 8px; }
</style>
