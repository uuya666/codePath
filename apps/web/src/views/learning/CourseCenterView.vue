<template>
  <div class="learn-layout">
    <aside class="sidebar" :class="{ open: drawerOpen }">
      <h2>内容域</h2>
      <button
        type="button"
        class="nav-item"
        :class="{ active: category === 'all' }"
        @click="selectCategory('all')"
      >
        全部课程
        <span class="nav-n">{{ courses.length }}</span>
      </button>
      <button
        v-for="c in categories"
        :key="c.code"
        type="button"
        class="nav-item"
        :class="{ active: category === c.code }"
        @click="selectCategory(c.code)"
      >
        {{ c.name }}
        <span class="nav-n">{{ countOf(c.code) }}</span>
      </button>
    </aside>

    <section class="content-area">
      <header class="page-head">
        <div>
          <h1>{{ categoryLabel }}</h1>
          <p class="sub">共 <b>{{ visibleCourses.length }}</b> 门{{ filterHint }} · 每门按章节拆好，带代码示例与关联题目</p>
        </div>
        <div class="page-actions">
          <button class="btn ghost drawer-toggle" type="button" @click="drawerOpen = !drawerOpen">目录</button>
          <RouterLink class="btn ghost" to="/practice">练习沙箱</RouterLink>
          <RouterLink class="btn ghost" to="/favorites">我的收藏</RouterLink>
          <button
            class="btn ghost"
            type="button"
            :aria-pressed="onlyFavs"
            @click="onlyFavs = !onlyFavs"
          >{{ onlyFavs ? '显示全部' : '仅看收藏' }}</button>
          <AppSelect
            v-model="difficulty"
            class="diff-select"
            :options="difficultyOptions"
            aria-label="按难度筛选"
            @change="syncLearnQuery"
          />
          <div class="head-search">
            <input
              v-model="keyword"
              class="input"
              placeholder="搜索课程…"
              aria-label="搜索课程"
              @keyup.enter="runSearch"
            />
            <button class="btn" type="button" @click="runSearch">搜索</button>
          </div>
        </div>
      </header>

      <div v-if="error" class="notice notice--err">
        <div class="row">
          <span>{{ error }}</span>
          <button class="btn ghost sm" type="button" @click="load">重试</button>
        </div>
      </div>

      <p v-if="loading" class="empty">课程加载中…</p>
      <div v-else-if="visibleCourses.length" class="course-grid">
        <a
          v-for="course in visibleCourses"
          :key="course.id"
          class="panel is-link course-card"
          :data-cat="course.categoryCode || 'default'"
          href="#"
          @click.prevent="openCourse(course.slug)"
        >
          <div class="ctop">
            <span class="icbox">
              <img
                :src="courseIconSrc(course.slug, course.categoryCode)"
                :alt="course.title"
                width="24"
                height="24"
                loading="lazy"
                decoding="async"
              />
            </span>
            <span class="tag">{{ course.categoryName || '课程' }}</span>
            <span class="tag plain">{{ diffLabel(course.difficulty) }}</span>
            <button
              type="button"
              class="fav"
              :class="{ on: isFav(course.slug) }"
              :aria-pressed="isFav(course.slug)"
              :aria-label="`${isFav(course.slug) ? '取消收藏' : '收藏'} ${course.title}`"
              @click.stop="toggleFav(course.slug)"
            >
              <AppIcon name="heart" :size="14" :filled="isFav(course.slug)" />
            </button>
          </div>

          <h3>{{ course.title }}</h3>
          <p class="slug">{{ course.slug }}</p>
          <p class="desc">{{ course.summary || '暂无简介，进入课程查看章节正文与代码示例。' }}</p>

          <div class="foot">
            <span class="st">进度 {{ course.progressPercent || 0 }}%</span>
            <i class="sep" aria-hidden="true" />
            <span>{{ formatDate(course.updatedAt) }}</span>
            <AppIcon class="arrow" name="arrow-right" :size="14" />
          </div>
        </a>
      </div>
      <p v-else class="empty">
        {{ emptyHint }}
        <template v-if="onlyFavs">
          <button class="btn ghost sm" type="button" @click="onlyFavs = false">显示全部</button>
        </template>
        <template v-else-if="keyword.trim() || difficulty">
          <button class="btn ghost sm" type="button" @click="clearCourseFilters">清空筛选</button>
        </template>
        <template v-else>
          也可去
          <RouterLink to="/practice">练习沙箱</RouterLink>
          或
          <RouterLink to="/problems">题库</RouterLink>
          。
        </template>
      </p>
    </section>
  </div>
</template>

<script setup lang="ts">
import { computed, onMounted, ref, watch } from 'vue'
import AppIcon from '../../components/AppIcon.vue'
import AppSelect from '../../components/AppSelect.vue'
import { useRoute, useRouter } from 'vue-router'
import { fetchCategories, fetchCourses, type Category, type CourseCard } from '../../api/content'
import { http } from '../../api/http'
import { useFavoritesStore } from '../../stores/favorites'
import { courseIconSrc } from '../../utils/courseIcons'

const router = useRouter()
const route = useRoute()
const categories = ref<Category[]>([])
const courses = ref<CourseCard[]>([])
/* 支持首页分类卡 /learn?category=frontend 直接落到对应内容域 */
const category = ref(typeof route.query.category === 'string' ? route.query.category : 'all')
const keyword = ref(typeof route.query.q === 'string' ? route.query.q : '')
const difficulty = ref(typeof route.query.difficulty === 'string' ? route.query.difficulty : '')
const difficultyOptions = [
  { value: '', label: '全部难度' },
  { value: 'BEGINNER', label: '入门' },
  { value: 'INTERMEDIATE', label: '进阶' },
  { value: 'ADVANCED', label: '进阶加深' },
]
const loading = ref(false)
const error = ref('')
const drawerOpen = ref(false)
const favorites = useFavoritesStore()
const onlyFavs = ref(false)

function isFav(slug: string) {
  return favorites.isFav(slug)
}

function toggleFav(slug: string) {
  void favorites.toggle(slug)
}

function countOf(code: string) {
  return courses.value.filter((c) => c.categoryCode === code).length
}

function diffLabel(d?: string) {
  return d === 'BEGINNER' ? '入门' : d === 'INTERMEDIATE' ? '进阶' : d === 'ADVANCED' ? '加深' : d || '—'
}

const visibleCourses = computed(() => {
  const key = keyword.value.trim().toLowerCase()
  return courses.value.filter((c) => {
    if (category.value !== 'all' && c.categoryCode !== category.value) return false
    if (difficulty.value && c.difficulty !== difficulty.value) return false
    if (onlyFavs.value && !isFav(c.slug)) return false
    if (key) {
      const hay = `${c.title} ${c.summary || ''} ${c.slug} ${c.categoryName || ''}`.toLowerCase()
      if (!hay.includes(key)) return false
    }
    return true
  })
})

const categoryLabel = computed(() => {
  if (category.value === 'all') return '全部课程'
  return categories.value.find((c) => c.code === category.value)?.name || category.value
})

const filterHint = computed(() => {
  const bits: string[] = []
  if (category.value !== 'all') bits.push(categoryLabel.value)
  if (difficulty.value) bits.push(diffLabel(difficulty.value))
  if (keyword.value.trim()) bits.push(`「${keyword.value.trim()}」`)
  if (onlyFavs.value) bits.push('收藏')
  return bits.length ? `（${bits.join(' · ')}）` : ''
})

const emptyHint = computed(() => {
  if (onlyFavs.value) return '当前筛选下没有收藏课程。'
  if (keyword.value.trim() || difficulty.value) return '没有匹配的课程，试试换关键词或难度。'
  return '该方向暂无已发布课程，换个内容域看看。'
})

function syncLearnQuery() {
  const query: Record<string, string> = {}
  if (category.value !== 'all') query.category = category.value
  const q = keyword.value.trim()
  if (q) query.q = q
  if (difficulty.value) query.difficulty = difficulty.value
  void router.replace({ query })
}

function selectCategory(code: string) {
  category.value = code
  drawerOpen.value = false
  syncLearnQuery()
}

function runSearch() {
  syncLearnQuery()
}

function clearCourseFilters() {
  keyword.value = ''
  difficulty.value = ''
  onlyFavs.value = false
  syncLearnQuery()
}

async function openCourse(slug: string) {
  try {
    const { data } = await http.get<{ courseSlug: string; lessonSlug: string }>(`/courses/${slug}/entry`)
    router.push(`/learn/${data.courseSlug}/${data.lessonSlug}`)
  } catch (e: any) {
    error.value = e?.message || '无法打开课程'
  }
}

function formatDate(v?: string) {
  return v ? String(v).slice(0, 10) : '—'
}

async function load() {
  loading.value = true
  error.value = ''
  try {
    const data = await fetchCourses({ page: 1, size: 80 })
    courses.value = data.items || []
  } catch (e: any) {
    error.value = e?.message || '课程加载失败'
  } finally {
    loading.value = false
  }
}

onMounted(async () => {
  try {
    categories.value = await fetchCategories()
  } catch {
    /* ignore */
  }
  await load()
})

watch(
  () => [route.query.category, route.query.q, route.query.difficulty] as const,
  ([cat, q, diff]) => {
    category.value = typeof cat === 'string' ? cat : 'all'
    keyword.value = typeof q === 'string' ? q : ''
    difficulty.value = typeof diff === 'string' ? diff : ''
    drawerOpen.value = false
  },
)
</script>

<style scoped>
.content-area .page-head { margin-bottom: 22px; }
/* 下拉框在工具栏里按内容取宽，否则共享的 width:100% 会让它单独占满一行 */
.content-area .page-actions .diff-select { width: auto; min-width: 148px; }

.nav-n {
  margin-left: auto;
  font-family: var(--font-sans);
  font-size: 11px;
  font-variant-numeric: tabular-nums;
  color: var(--faint);
}
.sidebar button.nav-item.active .nav-n { color: var(--muted); }

.head-search { display: flex; align-items: center; gap: 8px; }
.head-search .input { width: 220px; }

.course-card { overflow: hidden; }
.course-card::after {
  content: "";
  position: absolute;
  left: 0;
  right: 0;
  bottom: 0;
  height: 2px;
  background: var(--cat, var(--muted));
  opacity: 0;
  transition: opacity 200ms var(--ease);
}
.course-card:hover::after { opacity: 1; }
.course-card[data-cat="frontend"] { --cat: #5b4bff; }
.course-card[data-cat="backend"] { --cat: #0f9fc0; }
.course-card[data-cat="api"] { --cat: #22a06b; }
.course-card[data-cat="middleware"] { --cat: #e08a1e; }
.course-card[data-cat="ops"] { --cat: #6b46c1; }
.course-card[data-cat="interview"] { --cat: #e0478c; }
.course-card[data-cat="testing"] { --cat: #2f9e8f; }
.course-card[data-cat="ai"] { --cat: #7c5cfc; }

.ctop {
  display: flex;
  align-items: center;
  gap: 10px;
  margin-bottom: 12px;
}
.ctop .tag { }
.ctop .tag.plain { margin-right: auto; }
.fav {
  position: relative;
  z-index: 2;
  display: grid;
  place-items: center;
  flex: 0 0 auto;
  width: 28px;
  height: 28px;
  border: 0;
  border-radius: 8px;
  background: transparent;
  color: var(--faint);
  cursor: pointer;
  transition: color 140ms var(--ease), background 140ms var(--ease);
}
.fav:hover { background: var(--surface-chip); color: var(--ink2); }
.fav.on { color: #e2564d; }
.icbox {
  display: grid;
  place-items: center;
  flex: 0 0 auto;
  width: 40px;
  height: 40px;
  border: 1px solid var(--line);
  border-radius: 11px;
  background: var(--surface-soft);
}
.icbox img { width: 22px; height: 22px; object-fit: contain; display: block; }
/* 深色底板上给 Logo 一点浅色承载：MySQL / Jest 这类深色标识否则会糊成一团 */
html[data-theme="dark"] .icbox {
  background: rgba(255, 255, 255, 0.1);
  border-color: rgba(255, 255, 255, 0.08);
}
html[data-theme="dark"] .icbox img {
  filter: brightness(1.2) saturate(1.05);
}
/* MySQL 的海豚是深蓝描边，统一提亮仍偏暗，单独再提一档 */
html[data-theme="dark"] .icbox img[src$="/courses/mysql.svg"] {
  filter: brightness(1.55) saturate(1.1);
}

.course-card h3 { margin-bottom: 3px; }
.course-card .slug {
  margin: 0 0 9px;
  font-size: 11.5px;
  color: var(--muted);
  white-space: nowrap;
  overflow: hidden;
  text-overflow: ellipsis;
}
.course-card .desc { margin-bottom: 10px; }
.course-card .foot .sep { width: 1px; height: 10px; background: var(--line); }
.course-card .foot .arrow {
  margin-left: auto;
  color: var(--faint);
  transition: color 180ms var(--ease), transform 180ms var(--ease);
}
.course-card:hover .foot .arrow { color: var(--ink); transform: translateX(2px); }

@media (max-width: 900px) {
  .content-area .page-head { margin-bottom: 18px; }
  .head-search { flex: 1; }
  .head-search .input { width: 100%; min-width: 0; }
}
@media (max-width: 680px) {
  .head-search { width: 100%; }
  /* 窄屏还原整行：下拉与搜索各自独占一行，更好点按 */
  .content-area .page-actions .diff-select { width: 100%; }
}
</style>
