<template>
  <div class="app-shell">
    <header class="topbar">
      <RouterLink class="brand" to="/">
        <img class="logo-mark" src="/favicon.svg" alt="" width="28" height="28" aria-hidden="true" />
        CodePath
        <span class="ver">v0.1</span>
      </RouterLink>

      <form class="top-search" @submit.prevent="goSearch">
        <input
          v-model="q"
          type="search"
          placeholder="搜索课程、题目、知识点、社区…"
          aria-label="搜索"
        />
        <button class="top-search__go" type="submit" title="搜索（⌘K 聚焦）" aria-label="搜索">
          <AppIcon name="search" :size="14" />
        </button>
      </form>

      <div class="top-actions">
        <RouterLink class="icon-btn" to="/growth" title="成长中心" aria-label="成长中心">
          <AppIcon name="trend" :size="16" />
        </RouterLink>
        <button
          type="button"
          class="icon-btn theme-toggle"
          :title="theme.label"
          :aria-label="theme.label"
          @click="theme.toggle()"
        >
          <span aria-hidden="true">{{ theme.isDark ? '☀' : '☾' }}</span>
        </button>
        <template v-if="auth.token">
          <RouterLink class="top-user" to="/account" :title="auth.displayName || '我的资料'">
            {{ auth.displayName || '账户' }}
          </RouterLink>
          <button type="button" class="btn ghost" @click="auth.logout()">退出</button>
          <RouterLink class="avatar" to="/account" :title="'我的资料'">{{ initials }}</RouterLink>
        </template>
        <template v-else>
          <RouterLink class="btn ghost" :to="authTo('/login')">登录</RouterLink>
          <RouterLink class="btn" :to="authTo('/register')">注册</RouterLink>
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
      <RouterLink to="/submissions">提交记录</RouterLink>
      <RouterLink to="/interview">AI 面试</RouterLink>
      <RouterLink to="/path">学习路线</RouterLink>
      <RouterLink to="/plan">学习计划</RouterLink>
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

    <HomeFooter v-if="showFooter" />
  </div>
</template>

<script setup lang="ts">
import { computed, onMounted, onUnmounted, ref } from 'vue'
import { useRoute, useRouter } from 'vue-router'
import AppIcon from './components/AppIcon.vue'
import HomeFooter from './components/home/HomeFooter.vue'
import { useAuthStore } from './stores/auth'
import { useFavoritesStore } from './stores/favorites'
import { useThemeStore } from './stores/theme'

const auth = useAuthStore()
const favorites = useFavoritesStore()
const theme = useThemeStore()
const router = useRouter()
const route = useRoute()
const q = ref('')

/* 首页自带页脚（要传课程总数），认证页保持纯净，其余页面统一挂同一个页脚 */
const AUTH_PATHS = ['/login', '/register']
const showFooter = computed(() => route.path !== '/' && !AUTH_PATHS.includes(route.path))

const initials = computed(() => {
  const n = (auth.displayName || 'U').trim()
  return n.slice(0, 1).toUpperCase()
})

function authTo(path: string) {
  if (route.path === '/login' || route.path === '/register') return path
  return { path, query: { redirect: route.fullPath } }
}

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

onMounted(() => {
  window.addEventListener('keydown', onKey)
  if (auth.token) void favorites.syncWithCloud()
})
onUnmounted(() => window.removeEventListener('keydown', onKey))
</script>
