<template>
  <div class="app-shell">
    <header class="topbar">
      <RouterLink class="brand" to="/">
        <span class="logo-mark">C</span>
        CodePath
        <span class="ver">v0.1</span>
      </RouterLink>

      <form class="top-search" @submit.prevent="goSearch">
        <span aria-hidden="true">⌕</span>
        <input v-model="q" type="search" placeholder="搜索课程、题目、知识点、社区…" />
        <kbd>⌘K</kbd>
      </form>

      <div class="top-actions">
        <RouterLink class="icon-btn" to="/growth" title="成长中心">★</RouterLink>
        <template v-if="auth.token">
          <span class="muted" style="font-size:0.85rem;max-width:7rem;overflow:hidden;text-overflow:ellipsis;white-space:nowrap">
            {{ auth.displayName }}
          </span>
          <button type="button" class="btn ghost" style="padding:0.35rem 0.7rem" @click="auth.logout()">退出</button>
          <span class="avatar">{{ initials }}</span>
        </template>
        <template v-else>
          <RouterLink class="btn ghost" style="padding:0.35rem 0.75rem" to="/login">登录</RouterLink>
          <RouterLink class="btn" style="padding:0.35rem 0.75rem" to="/register">注册</RouterLink>
        </template>
      </div>
    </header>

    <nav class="subnav">
      <RouterLink
        v-slot="{ href, navigate, isExactActive }"
        to="/"
        custom
      >
        <a :href="href" class="nav-pill" :class="{ active: isExactActive }" @click="navigate">全部</a>
      </RouterLink>
      <RouterLink to="/learn">学习站</RouterLink>
      <RouterLink to="/problems">刷题</RouterLink>
      <RouterLink to="/interview">AI 面试</RouterLink>
      <RouterLink to="/path">学习路线</RouterLink>
      <RouterLink to="/mistakes">错题本</RouterLink>
      <RouterLink to="/training">训练反馈</RouterLink>
      <RouterLink to="/community">社区</RouterLink>
      <RouterLink to="/resume">简历/JD</RouterLink>
      <RouterLink to="/growth">成长</RouterLink>
      <RouterLink to="/search">检索</RouterLink>
    </nav>

    <main>
      <RouterView />
    </main>
  </div>
</template>

<script setup lang="ts">
import { computed, onMounted, onUnmounted, ref } from 'vue'
import { useRoute, useRouter } from 'vue-router'
import { useAuthStore } from './stores/auth'

const auth = useAuthStore()
const router = useRouter()
const route = useRoute()
const q = ref('')

const initials = computed(() => {
  const n = (auth.displayName || 'U').trim()
  return n.slice(0, 1).toUpperCase()
})

function goSearch() {
  const keyword = q.value.trim()
  router.push(keyword ? { path: '/search', query: { q: keyword } } : '/search')
}

function onKey(e: KeyboardEvent) {
  if ((e.metaKey || e.ctrlKey) && e.key.toLowerCase() === 'k') {
    e.preventDefault()
    const el = document.querySelector('.top-search input') as HTMLInputElement | null
    el?.focus()
  }
}

onMounted(() => window.addEventListener('keydown', onKey))
onUnmounted(() => window.removeEventListener('keydown', onKey))
</script>
