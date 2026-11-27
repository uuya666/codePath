<template>
  <div class="learn-layout">
    <aside class="sidebar" :class="{ open: drawerOpen }">
      <h2>内容域</h2>
      <button
        type="button"
        class="nav-item"
        :class="{ active: category === 'all' }"
        @click="selectCategory('all')"
      >全部课程</button>
      <button
        v-for="c in categories"
        :key="c.code"
        type="button"
        class="nav-item"
        :class="{ active: category === c.code }"
        @click="selectCategory(c.code)"
      >{{ c.name }}</button>
    </aside>

    <section class="content-area">
      <div class="page-head">
        <div>
          <h1>{{ categoryLabel }}</h1>
          <p class="muted">共 {{ total }} 门课程</p>
        </div>
        <div class="toolbar" style="margin:0">
          <button class="btn ghost drawer-toggle" type="button" @click="drawerOpen = !drawerOpen">目录</button>
          <input class="input" style="max-width: 280px" v-model="keyword" placeholder="搜索课程…" @keyup.enter="load" />
          <button class="btn" type="button" @click="load">搜索</button>
        </div>
      </div>
      <p v-if="error" class="err">{{ error }} <button class="btn ghost" @click="load">重试</button></p>

      <div v-if="loading" class="muted">课程加载中…</div>
      <div v-else class="course-grid">
        <a
          v-for="course in courses"
          :key="course.id"
          class="panel course-card"
          href="#"
          @click.prevent="openCourse(course.slug)"
        >
          <div class="card-top">
            <span class="icon-box" :data-cat="course.categoryCode || 'default'">
              <img
                class="icon-img"
                :src="iconSrc(course.categoryCode)"
                :alt="course.categoryName || '课程'"
                width="24"
                height="24"
                loading="lazy"
                decoding="async"
              />
            </span>
            <span class="tag blue">{{ course.categoryName }}</span>
          </div>
          <p class="slug muted">{{ course.slug }}</p>
          <h3>{{ course.title }}</h3>
          <p class="muted desc">{{ course.summary }}</p>
          <div class="foot muted">
            <span>进度 {{ course.progressPercent || 0 }}%</span>
            <span>{{ formatDate(course.updatedAt) }}</span>
          </div>
        </a>
      </div>
    </section>
  </div>
</template>

<script setup lang="ts">
import { computed, onMounted, ref } from 'vue'
import { useRouter } from 'vue-router'
import { fetchCategories, fetchCourses, type Category, type CourseCard } from '../../api/content'
import { http } from '../../api/http'
import { categoryIconSrc } from '../../utils/categoryIcons'

const iconSrc = categoryIconSrc
const router = useRouter()
const categories = ref<Category[]>([])
const courses = ref<CourseCard[]>([])
const category = ref('all')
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
  return v ? String(v).slice(0, 10) : ''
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
</script>

<style scoped>
.page-head {
  display: flex; justify-content: space-between; align-items: flex-end;
  gap: 1rem; flex-wrap: wrap; margin-bottom: 1rem;
}
.page-head h1 { margin: 0 0 0.2rem; font-size: 1.45rem; letter-spacing: -0.02em; }
.page-head .muted { margin: 0; }
.card-top { display: flex; justify-content: space-between; align-items: center; margin-bottom: 0.45rem; }
.icon-box {
  width: 40px; height: 40px; border-radius: 10px; border: 1px solid #eef0f3;
  background: #fafbfc; display: grid; place-items: center; overflow: hidden;
}
.icon-img { width: 24px; height: 24px; object-fit: contain; display: block; }
.icon-box[data-cat="frontend"] { background: #e6f9fe; border-color: #b8eef9; }
.icon-box[data-cat="backend"] { background: #eef3f8; border-color: #d0dce8; }
.icon-box[data-cat="interview"] { background: #f5eefe; border-color: #e0cffa; }
.icon-box[data-cat="api"] { background: #e6fffb; border-color: #b5f5ec; }
.icon-box[data-cat="middleware"] { background: #fff2e8; border-color: #ffd8bf; }
.icon-box[data-cat="ops"] { background: #f0f5ff; border-color: #d6e4ff; }
.icon-box[data-cat="testing"] { background: #f6ffed; border-color: #d9f7be; }
.slug { margin: 0 0 0.2rem; font-size: 0.75rem; }
.desc {
  margin: 0 0 0.75rem; font-size: 0.88rem; line-height: 1.5;
  display: -webkit-box; -webkit-line-clamp: 2; -webkit-box-orient: vertical; overflow: hidden; min-height: 2.6em;
}
.foot {
  display: flex; justify-content: space-between; font-size: 0.78rem;
  border-top: 1px solid var(--line-soft); padding-top: 0.55rem;
}
</style>
