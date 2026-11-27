<template>
  <div class="hub">
    <div class="hub-main">
      <div class="hub-head">
        <div>
          <h1>精选资源</h1>
          <p class="count muted">{{ filteredCourses.length }} / {{ courses.length || 0 }}</p>
        </div>
        <div class="hub-actions">
          <button
            v-for="f in typeFilters"
            :key="f.id"
            type="button"
            class="type-link"
            :class="{ active: typeFilter === f.id }"
            @click="typeFilter = f.id"
          >{{ f.label }}</button>
          <select class="select sort" v-model="sort">
            <option value="hot">热门</option>
            <option value="new">最新</option>
          </select>
          <div class="view-toggle" aria-hidden="true">
            <span class="on">▦</span>
            <span>☰</span>
          </div>
        </div>
      </div>

      <div class="chip-row">
        <button type="button" class="chip" :class="{ active: filter === 'all' }" @click="filter = 'all'">全部</button>
        <button
          v-for="c in categories"
          :key="c.code"
          type="button"
          class="chip"
          :class="{ active: filter === c.code }"
          @click="filter = c.code"
        >{{ c.name }}</button>
      </div>

      <p v-if="error" class="err">{{ error }}</p>
      <p v-else-if="loading" class="muted">加载中…</p>

      <div v-else class="res-grid">
        <article
          v-for="course in filteredCourses"
          :key="course.id"
          class="res-card"
          role="button"
          tabindex="0"
          @click="openCourse(course.slug)"
          @keyup.enter="openCourse(course.slug)"
        >
          <div class="res-top">
            <div class="res-icon" :data-cat="course.categoryCode || 'default'">
              <img
                class="res-icon-img"
                :src="iconSrc(course.categoryCode)"
                :alt="course.categoryName || '课程'"
                width="28"
                height="28"
                loading="lazy"
                decoding="async"
              />
            </div>
            <div class="res-title">
              <h3>{{ courseSlugTitle(course) }}</h3>
              <p>{{ course.title }}</p>
            </div>
            <button type="button" class="fav" title="收藏" @click.stop="toggleFav(course.id)">{{ favs.has(course.id) ? '♥' : '♡' }}</button>
          </div>

          <p class="res-desc">{{ course.summary || '暂无简介，进入课程查看章节正文与代码示例。' }}</p>

          <div class="res-tags">
            <span class="pill">{{ course.categoryName || '课程' }}</span>
            <span class="pill">{{ difficultyLabel(course.difficulty) }}</span>
            <span v-if="course.progressPercent" class="pill">进度 {{ course.progressPercent }}%</span>
          </div>

          <div class="res-foot">
            <span class="metric">★ {{ starOf(course) }}</span>
            <span class="sep">·</span>
            <span>课程</span>
            <span class="sep">·</span>
            <span>{{ relativeTime(course.updatedAt) }}</span>
            <span class="more-ico" aria-hidden="true">⋮</span>
          </div>
        </article>
      </div>

      <div class="more-wrap">
        <RouterLink class="btn ghost more" to="/learn">加载更多</RouterLink>
      </div>
    </div>

    <aside class="hub-side">
      <section class="side-card daily">
        <div class="side-label">每日一题</div>
        <div class="daily-row">
          <div class="res-icon sm" data-cat="backend">
            <img class="res-icon-img" src="/icons/categories/backend.svg" alt="刷题" width="22" height="22" />
          </div>
          <div>
            <h3>{{ daily?.title || '两数之和（演示）' }}</h3>
            <p class="muted">{{ daily?.difficulty || 'EASY' }} · 巩固基础语法</p>
          </div>
        </div>
        <RouterLink class="btn block" :to="daily ? `/problems/${daily.slug}` : '/problems'">开始挑战</RouterLink>
      </section>

      <section class="side-card">
        <div class="side-label">学习路径</div>
        <ol class="path-list">
          <li class="done"><i></i><span>选路线</span><em>已完成</em></li>
          <li class="doing"><i></i><span>学章节</span><em>进行中</em></li>
          <li><i></i><span>刷题沉淀</span><em>待开始</em></li>
          <li><i></i><span>AI 面试</span><em>待开始</em></li>
        </ol>
        <RouterLink class="btn ghost block" to="/path">查看路线</RouterLink>
      </section>

      <section class="side-card">
        <div class="side-label">快捷工具箱</div>
        <div class="tools">
          <RouterLink to="/search"><span class="t-ico" v-html="toolIcon('search')"></span>站内检索</RouterLink>
          <RouterLink to="/mistakes"><span class="t-ico" v-html="toolIcon('bug')"></span>错题本</RouterLink>
          <RouterLink to="/growth"><span class="t-ico" v-html="toolIcon('star')"></span>打卡成长</RouterLink>
          <RouterLink to="/interview"><span class="t-ico" v-html="toolIcon('mic')"></span>模拟面试</RouterLink>
        </div>
      </section>
    </aside>
  </div>
</template>

<script setup lang="ts">
import { computed, onMounted, reactive, ref } from 'vue'
import { useRouter } from 'vue-router'
import { fetchCategories, fetchCourses, type Category, type CourseCard } from '../api/content'
import { http } from '../api/http'
import { categoryIconSrc } from '../utils/categoryIcons'

const iconSrc = categoryIconSrc

const router = useRouter()
const categories = ref<Category[]>([])
const courses = ref<CourseCard[]>([])
const daily = ref<{ title: string; slug: string; difficulty: string } | null>(null)
const filter = ref('all')
const typeFilter = ref('all')
const sort = ref('hot')
const loading = ref(false)
const error = ref('')
const favs = reactive(new Set<number>())

const typeFilters = [
  { id: 'all', label: '全部' },
  { id: 'course', label: '课程' },
  { id: 'docs', label: '文档向' },
  { id: 'interview', label: '面试题' },
]

const filteredCourses = computed(() => {
  let list = [...courses.value]
  if (filter.value !== 'all') {
    list = list.filter((c) => c.categoryCode === filter.value)
  }
  if (typeFilter.value === 'interview') {
    list = list.filter((c) => c.categoryCode === 'interview')
  } else if (typeFilter.value === 'docs') {
    list = list.filter((c) => ['api', 'ops', 'middleware'].includes(c.categoryCode))
  }
  if (sort.value === 'new') {
    list.sort((a, b) => String(b.updatedAt || '').localeCompare(String(a.updatedAt || '')))
  } else {
    list.sort((a, b) => (b.progressPercent || 0) - (a.progressPercent || 0) || String(b.updatedAt || '').localeCompare(String(a.updatedAt || '')))
  }
  return list.slice(0, 9)
})

function courseSlugTitle(c: CourseCard) {
  return c.slug
}

function difficultyLabel(d?: string) {
  if (d === 'BEGINNER' || d === 'EASY') return '入门'
  if (d === 'INTERMEDIATE' || d === 'MEDIUM') return '进阶'
  if (d === 'ADVANCED' || d === 'HARD') return '进阶+'
  return d || '课程'
}

function starOf(c: CourseCard) {
  const n = 80 + ((c.id || 1) * 37) % 900
  return n >= 100 ? `${(n / 10).toFixed(1)}k`.replace('.0k', 'k') : String(n)
}

function relativeTime(v?: string) {
  if (!v) return '近期'
  const t = Date.parse(String(v))
  if (Number.isNaN(t)) return String(v).slice(0, 10)
  const diff = Date.now() - t
  const h = Math.floor(diff / 3600000)
  if (h < 1) return '刚刚'
  if (h < 24) return `${h} 小时前`
  const d = Math.floor(h / 24)
  if (d < 30) return `${d} 天前`
  return String(v).slice(0, 10)
}

function toolIcon(name: string) {
  const map: Record<string, string> = {
    search: `<svg viewBox="0 0 16 16" fill="none"><circle cx="7" cy="7" r="4.2" stroke="currentColor" stroke-width="1.4"/><path d="m10.2 10.2 3 3" stroke="currentColor" stroke-width="1.4" stroke-linecap="round"/></svg>`,
    bug: `<svg viewBox="0 0 16 16" fill="none"><rect x="5" y="5" width="6" height="7" rx="3" stroke="currentColor" stroke-width="1.3"/><path d="M8 5V3.5M3.5 8H5m6 0h1.5M4 11.5l1.2-.8m5.6.8-1.2-.8M4 5.5l1.2.8m5.6-.8-1.2.8" stroke="currentColor" stroke-width="1.2" stroke-linecap="round"/></svg>`,
    star: `<svg viewBox="0 0 16 16" fill="none"><path d="m8 2.2 1.6 3.3 3.6.5-2.6 2.6.6 3.6L8 10.5 4.8 12.2l.6-3.6L2.8 6l3.6-.5L8 2.2Z" stroke="currentColor" stroke-width="1.2" stroke-linejoin="round"/></svg>`,
    mic: `<svg viewBox="0 0 16 16" fill="none"><rect x="6" y="2.5" width="4" height="7" rx="2" stroke="currentColor" stroke-width="1.3"/><path d="M4.5 8.5a3.5 3.5 0 0 0 7 0M8 12v1.5" stroke="currentColor" stroke-width="1.3" stroke-linecap="round"/></svg>`,
  }
  return map[name] || map.search
}

function toggleFav(id: number) {
  if (favs.has(id)) favs.delete(id)
  else favs.add(id)
}

async function openCourse(slug: string) {
  try {
    const { data } = await http.get<{ courseSlug: string; lessonSlug: string }>(`/courses/${slug}/entry`)
    router.push(`/learn/${data.courseSlug}/${data.lessonSlug}`)
  } catch {
    router.push('/learn')
  }
}

onMounted(async () => {
  loading.value = true
  try {
    categories.value = await fetchCategories()
    const data = await fetchCourses({ page: 1 })
    courses.value = data.items || []
    const problems = await http.get('/problems')
    const list = (problems.data || []) as any[]
    if (list.length) {
      daily.value = { title: list[0].title, slug: list[0].slug, difficulty: list[0].difficulty }
    }
  } catch (e: any) {
    error.value = e?.message || '首页加载失败'
  } finally {
    loading.value = false
  }
})
</script>

<style scoped>
.hub {
  max-width: 1200px;
  margin: 0 auto;
  padding: 1.25rem 1.5rem 2.5rem;
  display: grid;
  grid-template-columns: minmax(0, 1fr) 300px;
  gap: 1.25rem;
  align-items: start;
}
.hub-head {
  display: flex; justify-content: space-between; align-items: flex-end;
  gap: 1rem; margin-bottom: 0.75rem; flex-wrap: wrap;
}
.hub-head h1 {
  margin: 0; font-size: 1.35rem; font-weight: 700; letter-spacing: -0.02em; display: inline;
}
.count { display: inline; margin-left: 0.5rem; font-size: 0.9rem; }
.hub-actions { display: flex; align-items: center; gap: 0.65rem; flex-wrap: wrap; }
.type-link {
  appearance: none; border: 0; background: transparent; cursor: pointer;
  color: var(--muted); font-weight: 500; font-size: 0.88rem; padding: 0.2rem 0;
  border-bottom: 2px solid transparent;
}
.type-link.active { color: var(--ink); border-bottom-color: var(--ink); font-weight: 700; }
.sort { width: auto; padding: 0.3rem 0.55rem; font-size: 0.82rem; }
.view-toggle {
  display: inline-flex; gap: 0.25rem; border: 1px solid var(--line); border-radius: 8px; padding: 0.2rem;
  color: var(--muted); font-size: 0.85rem;
}
.view-toggle .on { background: var(--line-soft); color: var(--ink); border-radius: 6px; padding: 0.1rem 0.35rem; }

.chip-row { display: flex; flex-wrap: wrap; gap: 0.4rem; margin-bottom: 1rem; }
.chip {
  appearance: none; border: 0; background: transparent; cursor: pointer;
  border-radius: 999px; padding: 0.35rem 0.85rem;
  color: var(--muted); font-weight: 500; font-size: 0.88rem;
}
.chip:hover { color: var(--ink); background: var(--line-soft); }
.chip.active { background: var(--ink); color: #fff; }

.res-grid {
  display: grid;
  grid-template-columns: repeat(3, minmax(0, 1fr));
  gap: 0.85rem;
}
.res-card {
  background: #fff;
  border: 1px solid #eef0f3;
  border-radius: 12px;
  padding: 1rem 1rem 0.85rem;
  cursor: pointer;
  box-shadow: 0 1px 2px rgba(15, 23, 42, 0.03);
  transition: transform 160ms ease, box-shadow 160ms ease, border-color 160ms ease;
  display: flex; flex-direction: column; min-height: 100%;
}
.res-card:hover {
  transform: translateY(-2px);
  box-shadow: 0 8px 24px rgba(15, 23, 42, 0.08);
  border-color: #e2e5ea;
}
.res-top {
  display: grid;
  grid-template-columns: 44px minmax(0, 1fr) auto;
  gap: 0.7rem;
  align-items: flex-start;
}
.res-icon {
  width: 44px; height: 44px; border-radius: 10px;
  border: 1px solid #eef0f3; background: #fafbfc;
  display: grid; place-items: center; overflow: hidden; flex-shrink: 0;
}
.res-icon.sm { width: 36px; height: 36px; border-radius: 9px; }
.res-icon-img { width: 28px; height: 28px; object-fit: contain; display: block; }
.res-icon.sm .res-icon-img { width: 22px; height: 22px; }
.res-icon[data-cat="frontend"] { background: #e6f9fe; border-color: #b8eef9; }
.res-icon[data-cat="backend"] { background: #eef3f8; border-color: #d0dce8; }
.res-icon[data-cat="interview"] { background: #f5eefe; border-color: #e0cffa; }
.res-icon[data-cat="api"] { background: #e6fffb; border-color: #b5f5ec; }
.res-icon[data-cat="middleware"] { background: #fff2e8; border-color: #ffd8bf; }
.res-icon[data-cat="ops"] { background: #f0f5ff; border-color: #d6e4ff; }
.res-icon[data-cat="testing"] { background: #f6ffed; border-color: #d9f7be; }
.res-title h3 {
  margin: 0; font-size: 0.95rem; font-weight: 700; letter-spacing: -0.01em;
  white-space: nowrap; overflow: hidden; text-overflow: ellipsis;
}
.res-title p {
  margin: 0.15rem 0 0; font-size: 0.78rem; color: var(--muted);
  white-space: nowrap; overflow: hidden; text-overflow: ellipsis;
}
.fav {
  appearance: none; border: 0; background: transparent; cursor: pointer;
  color: #c0c4cc; font-size: 1rem; line-height: 1; padding: 0.1rem;
}
.fav:hover { color: #ff4d4f; }

.res-desc {
  margin: 0.75rem 0 0.65rem; color: #4e5969; font-size: 0.86rem; line-height: 1.55;
  display: -webkit-box; -webkit-line-clamp: 2; -webkit-box-orient: vertical; overflow: hidden;
  min-height: 2.7em; flex: 1;
}
.res-tags { display: flex; flex-wrap: wrap; gap: 0.35rem; margin-bottom: 0.75rem; }
.pill {
  display: inline-block; font-size: 0.72rem; font-weight: 500; color: #86909c;
  background: #f7f8fa; border: 1px solid #eef0f3; border-radius: 999px;
  padding: 0.12rem 0.55rem;
}
.res-foot {
  display: flex; align-items: center; gap: 0.35rem;
  border-top: 1px solid #f2f3f5; padding-top: 0.65rem;
  font-size: 0.75rem; color: #86909c;
}
.metric { color: #4e5969; font-weight: 600; }
.sep { opacity: 0.5; }
.more-ico { margin-left: auto; letter-spacing: 0.05em; color: #c9cdd4; }

.more-wrap { display: flex; justify-content: center; margin: 1.35rem 0 0.25rem; }
.more { min-width: 160px; border-radius: 999px; }

.hub-side { display: grid; gap: 0.85rem; position: sticky; top: calc(var(--topbar-h) + var(--subnav-h) + 12px); }
.side-card {
  background: #fff; border: 1px solid #eef0f3; border-radius: 12px;
  padding: 1rem; box-shadow: 0 1px 2px rgba(15, 23, 42, 0.03);
}
.side-label {
  font-size: 0.78rem; font-weight: 700; color: var(--ink); margin-bottom: 0.7rem;
}
.daily-row { display: flex; gap: 0.7rem; align-items: flex-start; }
.side-card h3 { margin: 0 0 0.2rem; font-size: 0.98rem; }
.btn.block { display: block; text-align: center; margin-top: 0.85rem; text-decoration: none; }
.daily .btn { width: 100%; }

.path-list { list-style: none; margin: 0; padding: 0; display: grid; gap: 0.55rem; }
.path-list li {
  display: grid; grid-template-columns: 14px 1fr auto; gap: 0.55rem; align-items: center;
  font-size: 0.88rem; font-weight: 500;
}
.path-list i {
  width: 10px; height: 10px; border-radius: 50%; border: 2px solid #d9d9d9; display: block;
}
.path-list .done i { border-color: var(--ok); background: var(--ok); }
.path-list .doing i { border-color: var(--brand); background: var(--brand); box-shadow: 0 0 0 3px rgba(22,119,255,.15); }
.path-list em { font-style: normal; font-size: 0.72rem; color: var(--muted); font-weight: 500; }
.path-list .done em { color: var(--ok); }
.path-list .doing em { color: var(--brand); }

.tools { display: grid; grid-template-columns: 1fr 1fr; gap: 0.5rem; }
.tools a {
  display: flex; align-items: center; justify-content: center; gap: 0.35rem;
  padding: 0.7rem 0.4rem; border-radius: 10px; border: 1px solid #eef0f3;
  background: #fff; color: #4e5969; font-size: 0.8rem; font-weight: 600;
  text-decoration: none;
}
.tools a:hover { border-color: #91caff; color: var(--brand); background: #f0f7ff; }
.t-ico { width: 14px; height: 14px; display: inline-grid; color: currentColor; }
.t-ico :deep(svg) { width: 14px; height: 14px; }

@media (max-width: 1024px) {
  .hub { grid-template-columns: 1fr; }
  .hub-side { position: static; grid-template-columns: repeat(3, 1fr); display: grid; }
  .res-grid { grid-template-columns: repeat(2, minmax(0, 1fr)); }
}
@media (max-width: 700px) {
  .hub { padding: 1rem; }
  .res-grid { grid-template-columns: 1fr; }
  .hub-side { grid-template-columns: 1fr; }
}
</style>
