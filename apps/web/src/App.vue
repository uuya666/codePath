<template>
  <div class="app-shell">
    <!-- 深色主题的星系背景：贴视口底部，正文层在 #app 之上（见 main.css） -->
    <Teleport to="body">
      <GalaxyBackdrop v-if="showGalaxy" />
    </Teleport>

    <header class="topbar">
      <RouterLink class="brand" to="/">
        <img class="logo-mark" src="/favicon.svg" alt="" width="26" height="26" aria-hidden="true" />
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
        <button class="top-search__go" type="submit" :title="searchHint" aria-label="搜索">
          <AppIcon name="search" :size="14" />
        </button>
      </form>

      <div class="top-actions">
        <a
          class="icon-btn"
          :href="REPO_URL"
          target="_blank"
          rel="noopener noreferrer"
          title="GitHub 仓库"
          aria-label="GitHub 仓库（新标签页打开）"
        >
          <AppIcon name="github" :size="16" />
        </a>
        <RouterLink class="icon-btn" to="/practice" title="练习沙箱" aria-label="练习沙箱">
          <AppIcon name="code" :size="16" />
        </RouterLink>
        <RouterLink class="icon-btn" to="/growth" title="打卡日历" aria-label="打卡日历">
          <AppIcon name="calendar" :size="16" />
        </RouterLink>
        <button
          type="button"
          class="icon-btn settings-toggle"
          :title="settings.label"
          :aria-label="settings.label"
          @click="settings.openPicker()"
        >
          <AppIcon name="settings" :size="16" />
        </button>
        <template v-if="auth.token">
          <RouterLink class="top-user" to="/account" :title="auth.displayName || '我的资料'">
            {{ auth.displayName || '账户' }}
          </RouterLink>
          <button type="button" class="btn ghost" @click="auth.logout()">退出</button>
          <RouterLink class="avatar" to="/account" :title="'我的资料'" aria-label="我的资料">
            <img v-if="auth.avatarUrl" class="avatar__img" :src="auth.avatarUrl" alt="" />
            <AppIcon v-else name="user" :size="16" />
          </RouterLink>
        </template>
        <template v-else>
          <RouterLink class="btn ghost" :to="authTo('/login')">登录</RouterLink>
          <StarBorder
            :as="RouterLink"
            :to="authTo('/register')"
            class="top-register"
            theme="dark"
            background-color="#0d1017"
            :radius="9"
            :thickness="1"
            :bleed="8"
            :duration="5"
            :trail-length="0.55"
            :glow="0.7"
            hover="lap"
          >
            注册
          </StarBorder>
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
      <RouterLink to="/problems">题库</RouterLink>
      <RouterLink to="/interview">AI 面试</RouterLink>
      <RouterLink to="/path">学习路线</RouterLink>
      <RouterLink to="/plan">学习计划</RouterLink>
      <RouterLink to="/community">社区</RouterLink>
      <RouterLink to="/resume">简历/岗位描述</RouterLink>
    </nav>

    <main>
      <RouterView />
    </main>

    <HomeFooter v-if="showFooter" />
    <SettingsPicker />
  </div>
</template>

<script setup lang="ts">
import { computed, onMounted, onUnmounted, ref } from 'vue'
import { RouterLink, useRoute, useRouter } from 'vue-router'
import AppIcon from './components/AppIcon.vue'
import GalaxyBackdrop from './components/GalaxyBackdrop.vue'
import SettingsPicker from './components/SettingsPicker.vue'
import StarBorder from './components/StarBorder.vue'
import HomeFooter from './components/home/HomeFooter.vue'
import { useAuthStore } from './stores/auth'
import { useFavoritesStore } from './stores/favorites'
import { useSettingsStore } from './stores/settings'
import { useThemeStore } from './stores/theme'

const auth = useAuthStore()
const favorites = useFavoritesStore()
const theme = useThemeStore()
const settings = useSettingsStore()
const router = useRouter()
const route = useRoute()
const q = ref('')

/* 源码仓库入口：顶栏 GitHub 图标指向这里，换仓库只改这一行 */
const REPO_URL = 'https://github.com/uuya666/codePath'

/* 首页自带页脚（要传课程总数），认证页保持纯净，其余页面统一挂同一个页脚 */
const AUTH_PATHS = ['/login', '/register']
const showFooter = computed(() => route.path !== '/' && !AUTH_PATHS.includes(route.path))
/* 星系背景只在深色主题 + 没选壁纸时出现：自定义壁纸已经占了底层，两层叠一起会脏 */
const showGalaxy = computed(() => theme.isDark && !theme.hasWallpaper)

/* 快捷键提示按平台取符号：Windows 键盘上没有 ⌘，写死会让人以为按不出来 */
const isMac = /Mac|iPhone|iPad|iPod/i.test(navigator.platform || navigator.userAgent)
const searchHint = isMac ? '搜索（⌘K 聚焦）' : '搜索（Ctrl K 聚焦）'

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
