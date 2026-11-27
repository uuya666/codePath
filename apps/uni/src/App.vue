<template>
  <div class="app">
    <header class="top">
      <strong>码路</strong>
      <span class="muted">移动端</span>
    </header>
    <main class="body">
      <RouterView />
    </main>
    <nav class="tab">
      <RouterLink to="/">首页</RouterLink>
      <RouterLink to="/learn">学习</RouterLink>
      <RouterLink to="/growth">成长</RouterLink>
      <RouterLink to="/me">我的</RouterLink>
    </nav>
  </div>
</template>
