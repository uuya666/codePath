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
      </button>
    </aside>

    <section class="content-area">
      <header class="page-head">
        <div>
          <span class="eyebrow"><i class="pip" aria-hidden="true" />学习站 · 课程中心</span>
          <h1>{{ categoryLabel }}</h1>
          <p class="sub">共 <b>{{ total }}</b> 门课程 · 每门按章节拆好，带代码示例与关联题目</p>
        </div>
        <div class="page-actions">
          <button class="btn ghost drawer-toggle" type="button" @click="drawerOpen = !drawerOpen">目录</button>
          <div class="head-search">
            <input
              v-model="keyword"
              class="input"
              placeholder="搜索课程…"
              aria-label="搜索课程"
              @keyup.enter="load"
            />
            <button class="btn" type="button" @click="load">搜索</button>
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
      <div v-else-if="courses.length" class="course-grid">
        <a
          v-for="course in courses"
          :key="course.id"
          class="panel is-link course-card"
          :data-cat="course.categoryCode || 'default'"
          href="#"
          @click.prevent="openCourse(course.slug)"
        >
          <div class="ctop">
            <span class="icbox">
              <img
                :src="iconSrc(course.categoryCode)"
                :alt="course.categoryName || '课程'"
                width="24"
                height="24"
                loading="lazy"
                decoding="async"
              />
            </span>
            <span class="tag">{{ course.categoryName || '课程' }}</span>
          </div>

          <h3>{{ course.title }}</h3>
          <p class="slug mono">{{ course.slug }}</p>
          <p class="desc">{{ course.summary || '暂无简介，进入课程查看章节正文与代码示例。' }}</p>

          <div class="foot">
            <span class="st">进度 {{ course.progressPercent || 0 }}%</span>
            <i class="sep" aria-hidden="true" />
            <span>{{ formatDate(course.updatedAt) }}</span>
            <AppIcon class="arrow" name="arrow-right" :size="14" />
          </div>
        </a>
      </div>
      <p v-else class="empty">该方向暂无已发布课程，换个内容域看看。</p>
    </section>
  </div>
</template>

<script setup lang="ts">
import { computed, onMounted, ref, watch } from 'vue'
import AppIcon from '../../components/AppIcon.vue'
import { useRoute, useRouter } from 'vue-router'
import { fetchCategories, fetchCourses, type Category, type CourseCard } from '../../api/content'
import { http } from '../../api/http'
import { categoryIconSrc } from '../../utils/categoryIcons'

const iconSrc = categoryIconSrc
const router = useRouter()
const route = useRoute()
const categories = ref<Category[]>([])
const courses = ref<CourseCard[]>([])
/* 支持首页分类卡 /learn?category=frontend 直接落到对应内容域 */
const category = ref(typeof route.query.category === 'string' ? route.query.category : 'all')
const keyword = ref('')
const total = ref(0)
const loading = ref(false)
const error = ref('')
const drawerOpen = ref(false)
const categoryLabel = computed(() => {
  if (category.value === 'all') return '全部课程'
  return categories.value.find((c) => c.code === category.value)?.name || category.value
})

function selectCategory(code: string) {
  category.value = code
  drawerOpen.value = false
  load()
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
    const data = await fetchCourses({
      category: category.value === 'all' ? undefined : category.value,
      q: keyword.value || undefined,
      page: 1,
    })
    courses.value = data.items || []
    total.value = data.total || courses.value.length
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
  () => route.query.category,
  (value) => {
    const next = typeof value === 'string' ? value : 'all'
    if (next !== category.value) selectCategory(next)
  },
)
</script>

<style scoped>
.content-area .page-head { margin-bottom: 22px; }

.nav-n {
  margin-left: auto;
  font-family: var(--font-mono);
  font-size: 11px;
  color: var(--faint);
}
.sidebar button.nav-item.active .nav-n { color: rgba(255, 255, 255, 0.55); }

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

.ctop {
  display: flex;
  align-items: center;
  justify-content: space-between;
  gap: 10px;
  margin-bottom: 12px;
}
.icbox {
  display: grid;
  place-items: center;
  flex: 0 0 auto;
  width: 40px;
  height: 40px;
  border: 1px solid #eef0f5;
  border-radius: 11px;
  background: #f6f7fa;
}
.icbox img { width: 22px; height: 22px; object-fit: contain; display: block; }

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
}
</style>
