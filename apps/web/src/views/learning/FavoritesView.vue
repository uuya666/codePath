<template>
  <div class="page page--narrow">
    <header class="page-head">
      <div>
        <h1>我的收藏</h1>
        <p class="sub">
          {{ auth.token ? '已登录：收藏会同步到云端' : '未登录：收藏仅保存在本机；登录后自动合并同步' }}
        </p>
      </div>
      <div class="page-actions">
        <button
          v-if="auth.token"
          class="btn ghost"
          type="button"
          :disabled="favorites.syncing"
          @click="refresh"
        >{{ favorites.syncing ? '同步中…' : '立即同步' }}</button>
        <RouterLink class="btn ghost" to="/learn">课程中心</RouterLink>
      </div>
    </header>

    <p v-if="!slugs.length" class="empty">
      还没有收藏。去
      <RouterLink to="/">首页</RouterLink>
      或
      <RouterLink to="/learn">课程中心</RouterLink>
      点收藏即可。
    </p>

    <p v-else-if="loading" class="empty">收藏课程加载中…</p>
    <div v-else-if="error" class="notice notice--err">
      <div class="row">
        <span>{{ error }}</span>
        <button class="btn ghost sm" type="button" @click="load">重试</button>
      </div>
    </div>
    <template v-else>
      <div v-if="catOptions.length" class="filters">
        <button type="button" class="chip" :class="{ on: catFilter === '' }" @click="catFilter = ''">全部</button>
        <button
          v-for="c in catOptions"
          :key="c.code"
          type="button"
          class="chip"
          :class="{ on: catFilter === c.code }"
          @click="catFilter = c.code"
        >{{ c.name }}</button>
      </div>
      <div class="list">
        <article v-for="c in visibleCourses" :key="c.slug" class="panel item">
          <div class="meta">
            <span class="tag">{{ c.categoryName || '课程' }}</span>
            <span class="muted">{{ c.slug }}</span>
          </div>
          <h2>{{ c.title }}</h2>
          <p class="desc">{{ c.summary || '暂无简介' }}</p>
          <div class="actions">
            <button class="btn sm" type="button" :disabled="opening === c.slug" @click="open(c.slug)">
              {{ opening === c.slug ? '打开中…' : '继续学习' }}
            </button>
            <button class="btn ghost sm" type="button" @click="remove(c.slug)">取消收藏</button>
          </div>
        </article>
        <p v-if="courses.length && !visibleCourses.length" class="empty">
          该内容域下暂无收藏。
          <button class="linkish" type="button" @click="catFilter = ''">看全部</button>
          或去
          <RouterLink to="/learn">课程中心</RouterLink>
          。
        </p>
        <div v-if="missing.length" class="tip-row">
          <p class="muted tip">
            {{ missing.length }} 门收藏课程已下架或不可用：{{ missing.join('、') }}
          </p>
          <button class="btn ghost sm" type="button" @click="clearMissing">清理失效项</button>
        </div>
      </div>
    </template>
  </div>
</template>

<script setup lang="ts">
import { computed, onMounted, ref, watch } from 'vue'
import { useRouter } from 'vue-router'
import { http } from '../../api/http'
import { useAuthStore } from '../../stores/auth'
import { useFavoritesStore } from '../../stores/favorites'

const router = useRouter()
const auth = useAuthStore()
const favorites = useFavoritesStore()
const slugs = computed(() => favorites.slugs)
const courses = ref<any[]>([])
const missing = ref<string[]>([])
const loading = ref(false)
const error = ref('')
const opening = ref('')
const catFilter = ref('')

const catOptions = computed(() => {
  const map = new Map<string, string>()
  for (const c of courses.value) {
    const code = c.categoryCode || ''
    if (code && !map.has(code)) map.set(code, c.categoryName || code)
  }
  return [...map.entries()].map(([code, name]) => ({ code, name }))
})

const visibleCourses = computed(() => {
  if (!catFilter.value) return courses.value
  return courses.value.filter((c) => c.categoryCode === catFilter.value)
})

async function refresh() {
  await favorites.syncWithCloud()
  await load()
}

async function load() {
  favorites.hydrateLocal()
  if (!slugs.value.length) {
    courses.value = []
    missing.value = []
    return
  }
  loading.value = true
  error.value = ''
  try {
    const { data } = await http.get<{ total: number; items: any[] }>('/courses', {
      params: { page: 1, size: 100 },
    })
    const all = data?.items || []
    const bySlug = new Map(all.map((c) => [c.slug, c]))
    const found: any[] = []
    const gone: string[] = []
    for (const s of slugs.value) {
      const c = bySlug.get(s)
      if (c) found.push(c)
      else gone.push(s)
    }
    courses.value = found
    missing.value = gone
  } catch (e: any) {
    error.value = e?.message || '加载失败'
  } finally {
    loading.value = false
  }
}

async function open(slug: string) {
  opening.value = slug
  try {
    const { data } = await http.get<{ courseSlug: string; lessonSlug: string }>(`/courses/${slug}/entry`)
    router.push(`/learn/${data.courseSlug}/${data.lessonSlug}`)
  } catch (e: any) {
    error.value = e?.message || '无法打开课程'
  } finally {
    opening.value = ''
  }
}

async function remove(slug: string) {
  if (!window.confirm('确定取消收藏这门课程？')) return
  await favorites.toggle(slug)
  courses.value = courses.value.filter((c) => c.slug !== slug)
  missing.value = missing.value.filter((s) => s !== slug)
}

async function clearMissing() {
  if (!missing.value.length) return
  if (!window.confirm(`清理 ${missing.value.length} 门已失效的收藏？`)) return
  const gone = new Set(missing.value)
  favorites.persist(favorites.slugs.filter((s) => !gone.has(s)))
  if (auth.token) {
    try {
      await http.put('/favorites/courses', { slugs: favorites.slugs })
    } catch {
      /* 本机已清，下次同步再对齐 */
    }
  }
  missing.value = []
}

onMounted(async () => {
  if (auth.token) await favorites.syncWithCloud()
  await load()
})

watch(slugs, () => {
  void load()
})
</script>

<style scoped>
.filters {
  display: flex;
  flex-wrap: wrap;
  gap: 8px;
  margin: 0 0 16px;
}
.chip {
  border: 1px solid var(--line);
  background: var(--panel);
  color: var(--ink2);
  border-radius: 999px;
  padding: 5px 12px;
  font-size: 12.5px;
  font-weight: 550;
  cursor: pointer;
  transition: border-color 160ms var(--ease), background 160ms var(--ease), color 160ms var(--ease);
}
.chip:hover { border-color: var(--link-hover-border, var(--line)); }
.chip.on {
  color: var(--brand-ink, var(--ink));
  border-color: color-mix(in srgb, var(--brand, #1677ff) 35%, var(--line));
  background: color-mix(in srgb, var(--brand, #1677ff) 10%, transparent);
}
.list { display: grid; gap: 12px; }
.item { padding: 16px 18px; }
.meta { display: flex; align-items: center; gap: 8px; margin-bottom: 6px; }
.item h2 { margin: 0 0 6px; font-size: 17px; letter-spacing: -0.3px; }
.desc { margin: 0 0 12px; font-size: 13px; line-height: 1.65; color: var(--muted); }
.actions { display: flex; gap: 8px; flex-wrap: wrap; }
.row { display: flex; align-items: center; justify-content: space-between; gap: 12px; }
.tip { font-size: 12.5px; margin: 0; }
.linkish {
  appearance: none;
  border: 0;
  padding: 0;
  margin: 0;
  background: transparent;
  color: var(--brand);
  font: inherit;
  cursor: pointer;
}
.linkish:hover { text-decoration: underline; }
.tip-row {
  display: flex;
  align-items: flex-start;
  justify-content: space-between;
  gap: 12px;
  flex-wrap: wrap;
  margin-top: 10px;
}
</style>
