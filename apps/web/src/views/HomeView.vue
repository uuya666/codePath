<template>
  <div class="hp">
    <!-- ① Hero -->
    <section class="hero">
      <div class="wrap hero-inner">
        <div class="hero-copy">
          <span class="eyebrow">
            <i class="pip" aria-hidden="true" />
            在库 <b>{{ courseCountText }}</b> 门课程 · 覆盖 <b>{{ categoryCountText }}</b> 个方向
          </span>

          <h1>找到下一步该学什么<br /><span class="grad">然后真正写出来</span></h1>

          <p class="lede">
            课程按章节拆好，题库跟着章节走，AI 面试最后压一遍。<b>每一步都有明确的下一步</b>，不用再自己拼学习计划。
          </p>

          <form class="search" role="search" @submit.prevent="submitSearch">
            <AppIcon class="search-ico" name="search" :size="16" />
            <input
              ref="searchInput"
              v-model="keyword"
              type="search"
              autocomplete="off"
              placeholder="搜索课程、题目、知识点…"
              aria-label="站内搜索"
              @keydown.esc="onEsc"
            />
            <span class="enter-hint" aria-hidden="true">↵</span>
            <button class="go" type="submit">
              搜索
              <AppIcon name="arrow-right" :size="14" />
            </button>
          </form>

          <div v-if="hotTags.length" class="hot">
            <span>热门</span>
            <button v-for="tag in hotTags" :key="tag" type="button" class="hot-pill" @click="pickTag(tag)">{{ tag }}</button>
          </div>
        </div>

        <div class="visual">
          <IridescenceCanvas variant="hero" />
          <div v-if="heroCourse" class="float">
            <div class="cap"><i class="live" aria-hidden="true" />最近更新 · {{ relativeTime(heroCourse.updatedAt) }}</div>
            <div class="row">
              <span class="lg-sm">
                <img
                  :src="iconSrc(heroCourse.categoryCode)"
                  :alt="heroCourse.categoryName || '课程'"
                  width="20"
                  height="20"
                  loading="lazy"
                  decoding="async"
                />
              </span>
              <span class="t">
                <b>{{ heroCourse.title }}</b>
                <i>{{ heroCourse.categoryName || '课程' }} · {{ heroCourse.slug }}</i>
              </span>
              <span v-if="heroCourse.progressPercent" class="n">{{ heroCourse.progressPercent }}%</span>
            </div>
          </div>
        </div>
      </div>
    </section>

    <!-- ② 数据条 -->
    <section class="wrap">
      <div class="stats">
        <div v-for="item in statItems" :key="item.label" class="stat">
          <b>{{ item.value }}</b>
          <span>{{ item.label }}</span>
        </div>
      </div>
    </section>

    <!-- ③ 按方向浏览 -->
    <section id="cats" class="wrap section">
      <div class="sec-head split">
        <h2>按方向浏览</h2>
        <div class="split-side">
          <p>内容域都在这里，每个方向都有配套课程与练习。</p>
          <RouterLink class="more" to="/learn">
            全部课程
            <AppIcon name="arrow-right" :size="14" />
          </RouterLink>
        </div>
      </div>

      <div v-if="categories.length" class="wall">
        <div
          v-for="(row, i) in wallRows"
          :key="i"
          class="marquee"
          :data-direction="i === 0 ? 'left' : 'right'"
        >
          <div class="track" :style="`--dur: ${i === 0 ? '58s' : '76s'}`">
            <div v-for="copy in 2" :key="copy" class="half" :aria-hidden="copy === 2 ? 'true' : undefined">
              <template v-for="(item, k) in row" :key="k">
                <RouterLink
                  v-if="item.cat"
                  class="pill"
                  :to="{ path: '/learn', query: { category: item.cat.code } }"
                  :style="`--h: ${hueOf(item.cat.code)}`"
                >
                  <span class="mark">
                    <img :src="iconSrc(item.cat.code)" alt="" width="14" height="14" loading="lazy" decoding="async" />
                  </span>
                  <span class="nm">{{ item.cat.name }}</span>
                </RouterLink>
                <span v-else class="pill pill--ghost" aria-hidden="true">
                  <i class="ghost-sq" />
                  <i class="ghost-bar" />
                </span>
              </template>
            </div>
          </div>
        </div>
      </div>
      <p v-else class="empty">分类数据暂不可用，可直接进入课程中心浏览。</p>
    </section>

    <!-- ④ 本周精选 -->
    <section id="pick" class="wrap section">
      <div class="sec-head">
        <div>
          <h2>本周精选</h2>
          <p>优先挑你已经开过头的课，接着往下走。</p>
        </div>
        <RouterLink class="more" to="/learn">
          查看全部
          <AppIcon name="arrow-right" :size="14" />
        </RouterLink>
      </div>

      <div v-if="featured.length" class="grid">
        <article v-for="course in featured" :key="course.id" class="card">
          <div class="top">
            <span class="lg">
              <img
                :src="iconSrc(course.categoryCode)"
                :alt="course.categoryName || '课程'"
                width="24"
                height="24"
                loading="lazy"
                decoding="async"
              />
            </span>
            <div class="ttl">
              <h3>{{ course.title }}</h3>
              <div class="src mono">{{ course.slug }}</div>
            </div>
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

          <p class="desc">{{ course.summary || '暂无简介，进入课程查看章节正文与代码示例。' }}</p>

          <div class="tags">
            <span class="tag">{{ course.categoryName || '课程' }}</span>
            <span class="tag tag--lv">{{ difficultyLabel(course.difficulty) }}</span>
          </div>

          <div class="meta">
            <span class="st">{{ progressText(course) }}</span>
            <i class="sep" aria-hidden="true" />
            <span>课程</span>
            <i class="sep" aria-hidden="true" />
            <span>{{ relativeTime(course.updatedAt) }}</span>
            <span class="lvl" aria-hidden="true">
              <i v-for="n in 3" :key="n" :class="{ on: n <= levelOf(course.difficulty) }" />
            </span>
          </div>

          <RouterLink
            class="stretch"
            to="/learn"
            :aria-label="`打开课程 ${course.title}`"
            @click="openCourse($event, course.slug)"
          />
        </article>
      </div>
      <p v-else-if="featuredError" class="empty">
        课程数据暂不可用
        <button type="button" class="retry" @click="retryFeatured">重试</button>
      </p>
      <p v-else class="empty">{{ featuredEmpty }}</p>
    </section>

    <!-- ⑤ CTA -->
    <section class="wrap">
      <div class="cta">
        <IridescenceCanvas variant="cta" />
        <div class="veil" aria-hidden="true" />
        <div class="cta-inner">
          <h2>把今天学到的那一步<br />立刻练成手感</h2>
          <p>今日一题跟着课程走：判题结果、错题回流、面试复盘都在同一条线上。做完不用自己记，系统会告诉你下一步练什么。</p>
          <div class="btns">
            <RouterLink class="b1" :to="daily ? `/problems/${daily.slug}` : '/problems'">
              开始今日一题
              <AppIcon name="arrow-right" :size="14" />
            </RouterLink>
            <RouterLink class="b2" to="/plan">
              查看学习计划
              <AppIcon name="arrow-right" :size="14" />
            </RouterLink>
          </div>
        </div>
        <div v-if="daily" class="cta-card">
          <div class="cap"><i class="live" aria-hidden="true" />今日一题</div>
          <div class="row">
            <div class="t">
              <b>{{ daily.title }}</b>
              <i class="mono">{{ daily.slug }}</i>
            </div>
            <span class="diff mono" :data-d="daily ? levelOf(daily.difficulty) : 0">{{ difficultyLabel(daily.difficulty) }}</span>
          </div>
        </div>
      </div>
    </section>

    <HomeFooter :total="courseTotal" />
  </div>
</template>

<script setup lang="ts">
import { computed, onMounted, ref } from 'vue'
import { useRouter } from 'vue-router'
import AppIcon from '../components/AppIcon.vue'
import HomeFooter from '../components/home/HomeFooter.vue'
import IridescenceCanvas from '../components/home/IridescenceCanvas.vue'
import { fetchCategories, type Category, type CourseCard } from '../api/content'
import { http } from '../api/http'
import { categoryIconSrc } from '../utils/categoryIcons'

interface ProblemBrief {
  id: number
  slug: string
  title: string
  difficulty: string
}

/* 方向墙里的一个格子：真实分类，或补位空框 */
interface WallItem {
  cat?: Category
}

const FAV_KEY = 'cp.home.favs'
const DASH = '—'
/* 分类卡计数与「本周精选」都基于同一批课程，取 60 门做聚合，避免只看第一页 12 门 */
const AGGREGATE_SIZE = 60

const router = useRouter()
const iconSrc = categoryIconSrc

const categories = ref<Category[]>([])
const courses = ref<CourseCard[]>([])
const problems = ref<ProblemBrief[]>([])
const courseTotal = ref<number | null>(null)
const categoriesOk = ref(false)
const problemsOk = ref(false)
const featuredError = ref(false)
const loading = ref(true)
const keyword = ref('')
const searchInput = ref<HTMLInputElement | null>(null)
const pendingSlug = ref('')
const favs = ref<string[]>(loadFavs())

/* —— 数字：全部走同一条格式化路径，缺失统一显示 — —— */
function numText(value: number | null): string {
  return typeof value === 'number' && Number.isFinite(value) ? value.toLocaleString('en-US') : DASH
}

const categoryCount = computed(() => (categoriesOk.value ? categories.value.length : null))
const problemCount = computed(() => (problemsOk.value ? problems.value.length : null))

const courseCountText = computed(() => numText(courseTotal.value))
const categoryCountText = computed(() => numText(categoryCount.value))

const latestUpdate = computed(() => {
  let max = 0
  for (const course of courses.value) {
    const t = Date.parse(String(course.updatedAt || ''))
    if (!Number.isNaN(t) && t > max) max = t
  }
  return max ? relativeTime(max) : null
})

const statItems = computed(() => [
  { label: '在库课程', value: numText(courseTotal.value) },
  { label: '覆盖方向', value: numText(categoryCount.value) },
  { label: '在线题目', value: numText(problemCount.value) },
  { label: '最近更新', value: latestUpdate.value || DASH },
])

const hotTags = computed(() => categories.value.slice(0, 5).map((c) => c.name))

/* 最近更新的一门课，用于 hero 玻璃卡 */
const heroCourse = computed<CourseCard | null>(() => {
  let best: CourseCard | null = null
  let bestAt = -1
  for (const course of courses.value) {
    const t = Date.parse(String(course.updatedAt || ''))
    if (!Number.isNaN(t) && t > bestAt) {
      bestAt = t
      best = course
    }
  }
  return best
})

/* 本周精选：优先有学习进度的，其次按更新时间倒序 */
const featured = computed(() =>
  [...courses.value]
    .sort((a, b) => {
      const pa = a.progressPercent || 0
      const pb = b.progressPercent || 0
      if (pa !== pb) return pb - pa
      return String(b.updatedAt || '').localeCompare(String(a.updatedAt || ''))
    })
    .slice(0, 6),
)

const featuredEmpty = computed(() => (loading.value ? '课程加载中…' : '暂无已发布课程，可先去题库练两道。'))

const daily = computed<ProblemBrief | null>(() => problems.value[0] || null)

/* —— 方向墙：两行跑马灯，分类不足时用空框补足长度 —— */
const HUES: Record<string, number> = {
  frontend: 246,
  backend: 191,
  interview: 333,
  api: 155,
  middleware: 33,
  ops: 262,
  testing: 173,
}
/* 所有格子等宽等高，空框数量按需补位 */
const GHOST_COUNT = 5

function hueOf(code?: string | null): number {
  return (code && HUES[code]) || 220
}

const wallRows = computed<WallItem[][]>(() => {
  const list = categories.value
  if (!list.length) return []
  const rotate = (offset: number) => {
    const at = list.length ? offset % list.length : 0
    return [...list.slice(at), ...list.slice(0, at)]
  }
  return [rotate(0), rotate(3)].map((cats) => [
    ...cats.map((cat) => ({ cat })),
    ...Array.from({ length: GHOST_COUNT }, () => ({})),
  ])
})

function difficultyLabel(value?: string): string {
  const v = (value || '').toUpperCase()
  if (v === 'BEGINNER' || v === 'EASY') return '入门'
  if (v === 'INTERMEDIATE' || v === 'MEDIUM') return '进阶'
  if (v === 'ADVANCED' || v === 'HARD') return '挑战'
  return value || '课程'
}

function levelOf(value?: string): number {
  const v = (value || '').toUpperCase()
  if (v === 'BEGINNER' || v === 'EASY') return 1
  if (v === 'INTERMEDIATE' || v === 'MEDIUM') return 2
  if (v === 'ADVANCED' || v === 'HARD') return 3
  return 0
}

function progressText(course: CourseCard): string {
  const p = course.progressPercent || 0
  return p > 0 ? `进度 ${p}%` : '未开始'
}

function relativeTime(value?: string | number | null): string {
  if (value == null || value === '') return '近期'
  const time = typeof value === 'number' ? value : Date.parse(String(value))
  if (Number.isNaN(time)) return String(value).slice(0, 10)
  const diff = Date.now() - time
  if (diff < 3600_000) return '刚刚'
  const hours = Math.floor(diff / 3600_000)
  if (hours < 24) return `${hours} 小时前`
  const days = Math.floor(hours / 24)
  if (days < 30) return `${days} 天前`
  if (days < 365) return `${Math.floor(days / 30)} 个月前`
  return `${new Date(time).getFullYear()} 年`
}

/* —— 收藏：localStorage 持久化，值为 slug 数组 —— */
function loadFavs(): string[] {
  try {
    const raw = localStorage.getItem(FAV_KEY)
    const parsed = raw ? JSON.parse(raw) : []
    return Array.isArray(parsed) ? parsed.filter((item) => typeof item === 'string') : []
  } catch {
    return []
  }
}

function isFav(slug: string): boolean {
  return favs.value.includes(slug)
}

function toggleFav(slug: string) {
  const index = favs.value.indexOf(slug)
  if (index >= 0) favs.value.splice(index, 1)
  else favs.value.push(slug)
  try {
    localStorage.setItem(FAV_KEY, JSON.stringify(favs.value))
  } catch {
    /* 存储不可用时仅本次会话生效 */
  }
}

/* —— 搜索 —— */
function submitSearch() {
  const q = keyword.value.trim()
  if (!q) {
    searchInput.value?.focus()
    return
  }
  router.push({ path: '/search', query: { q } })
}

function pickTag(name: string) {
  keyword.value = name
  searchInput.value?.focus()
}

function onEsc() {
  searchInput.value?.blur()
}

/* —— 进课程：先拿 entry，失败回课程中心 —— */
async function openCourse(event: Event, slug: string) {
  event.preventDefault()
  if (pendingSlug.value) return
  pendingSlug.value = slug
  try {
    const { data } = await http.get<{ courseSlug: string; lessonSlug: string }>(`/courses/${slug}/entry`)
    router.push(`/learn/${data.courseSlug}/${data.lessonSlug}`)
  } catch {
    router.push('/learn')
  } finally {
    pendingSlug.value = ''
  }
}

/* —— 课程：首屏与「重试」共用同一条请求，失败时只影响精选区 —— */
async function loadCourses() {
  featuredError.value = false
  try {
    const { data } = await http.get<{ total: number; items: CourseCard[] }>('/courses', {
      params: { page: 1, size: AGGREGATE_SIZE },
    })
    courses.value = Array.isArray(data?.items) ? data.items : []
    /* 只取了第一页，拿条数冒充「在库课程」会低报，缺 total 时宁可显示 — */
    courseTotal.value = typeof data?.total === 'number' ? data.total : null
  } catch {
    featuredError.value = true
    courses.value = []
    courseTotal.value = null
  }
}

function retryFeatured() {
  void loadCourses()
}

onMounted(async () => {
  const [, categoryRes, problemRes] = await Promise.allSettled([
    loadCourses(),
    fetchCategories(),
    http.get<ProblemBrief[]>('/problems'),
  ])

  if (categoryRes.status === 'fulfilled') {
    categories.value = Array.isArray(categoryRes.value) ? categoryRes.value : []
    categoriesOk.value = true
  }
  if (problemRes.status === 'fulfilled') {
    problems.value = Array.isArray(problemRes.value.data) ? problemRes.value.data : []
    problemsOk.value = true
  }
  loading.value = false
})
</script>

<style scoped>
.hp {
  --hp-bg: #fbfbfd;
  --hp-ink: #0d1017;
  --hp-ink2: #39404e;
  --hp-muted: #6a7180;
  --hp-faint: #8d94a3;
  --hp-line: #e8eaf0;
  --hp-line2: #f1f3f7;
  --hp-card: #fff;
  --hp-brand: #1677ff;
  --hp-brand-ink: #0958d9;
  --hp-brand-soft: #eef2fe;
  --hp-violet: #7268d8;
  --hp-cyan: #38a5b8;
  --hp-rose: #e2668f;
  --hp-sans: "Plus Jakarta Sans", -apple-system, "PingFang SC", "Hiragino Sans GB", "Microsoft YaHei", sans-serif;
  --hp-mono: "JetBrains Mono", ui-monospace, Menlo, Consolas, monospace;
  --hp-r: 12px;
  --hp-r-sm: 9px;

  background: var(--hp-bg);
  color: var(--hp-ink);
  font-family: var(--hp-sans);
  font-size: 14px;
  line-height: 1.6;
  overflow-x: clip;
}

.hp .wrap {
  max-width: 1200px;
  margin: 0 auto;
  padding: 0 24px;
}
.hp .mono {
  font-family: var(--hp-mono);
  font-variant-numeric: tabular-nums;
}
.hp .empty {
  margin: 0;
  padding: 20px 0;
  font-size: 13px;
  color: var(--hp-muted);
}
.hp .retry {
  margin-left: 10px;
  height: 26px;
  padding: 0 12px;
  border: 1px solid var(--hp-line);
  border-radius: 7px;
  background: #fff;
  color: var(--hp-ink2);
  font-size: 12px;
  cursor: pointer;
  transition: background 140ms ease, border-color 140ms ease;
}
.hp .retry:hover {
  background: #fcfcfe;
  border-color: #d4d8e1;
}
.hp :is(a, button):focus-visible {
  outline: 2px solid var(--hp-brand);
  outline-offset: 2px;
}

/* ---------------- ① hero ---------------- */
.hp .hero {
  position: relative;
  padding: 56px 0 0;
}
.hp .hero::before {
  content: "";
  position: absolute;
  inset: -120px 0 auto;
  height: 560px;
  pointer-events: none;
  background:
    radial-gradient(680px 340px at 88% 12%, rgba(106, 92, 255, 0.1), transparent 70%),
    radial-gradient(560px 300px at 62% 0%, rgba(18, 176, 201, 0.09), transparent 72%),
    radial-gradient(520px 280px at 20% 6%, rgba(239, 95, 150, 0.06), transparent 74%);
}
.hp .hero-inner {
  position: relative;
  display: grid;
  grid-template-columns: minmax(0, 1fr) 428px;
  gap: 48px;
  align-items: center;
  min-width: 0;
}
.hp .hero-copy {
  min-width: 0;
}

.hp .eyebrow {
  display: inline-flex;
  align-items: center;
  gap: 8px;
  height: 26px;
  padding: 0 11px 0 9px;
  margin-bottom: 20px;
  border: 1px solid var(--hp-line);
  border-radius: 999px;
  background: #fff;
  font-size: 11.5px;
  color: var(--hp-ink2);
  letter-spacing: 0.01em;
  white-space: nowrap;
}
.hp .eyebrow .pip {
  width: 6px;
  height: 6px;
  border-radius: 50%;
  background: linear-gradient(135deg, var(--hp-violet), var(--hp-cyan));
}
.hp .eyebrow b {
  font-family: var(--hp-mono);
  font-variant-numeric: tabular-nums;
  font-weight: 600;
  color: var(--hp-ink);
}

.hp .hero h1 {
  margin: 0 0 18px;
  font-size: 50px;
  line-height: 1.1;
  letter-spacing: -2.1px;
  font-weight: 700;
  color: var(--hp-ink);
}
.hp .hero h1 .grad {
  background: linear-gradient(96deg, #5a63c8 0%, #3d8aa6 46%, #6f6fb2 100%);
  -webkit-background-clip: text;
  background-clip: text;
  color: transparent;
}
.hp .lede {
  margin: 0 0 30px;
  max-width: 26em;
  font-size: 15px;
  line-height: 1.78;
  color: var(--hp-muted);
}
.hp .lede b {
  font-weight: 600;
  color: var(--hp-ink2);
}

.hp .search {
  display: flex;
  align-items: center;
  gap: 10px;
  max-width: 520px;
  height: 52px;
  padding: 0 8px 0 16px;
  background: #fff;
  border: 1px solid var(--hp-line);
  border-radius: 13px;
  box-shadow: 0 1px 2px rgba(16, 20, 30, 0.04), 0 12px 28px -18px rgba(16, 20, 30, 0.22);
  transition: border-color 180ms ease, box-shadow 180ms ease;
}
.hp .search:focus-within {
  border-color: #c3cdf5;
  box-shadow: 0 0 0 4px rgba(22, 119, 255, 0.12), 0 14px 30px -20px rgba(16, 20, 30, 0.3);
}
.hp .search input {
  flex: 1;
  min-width: 0;
  border: 0;
  outline: none;
  background: none;
  font-size: 14px;
  color: var(--hp-ink);
}
.hp .search input::placeholder {
  color: var(--hp-faint);
}
.hp .search .search-ico {
  color: var(--hp-faint);
}
.hp .search .enter-hint {
  font-family: var(--hp-mono);
  font-size: 11px;
  color: var(--hp-muted);
}
.hp .search .go {
  display: flex;
  align-items: center;
  gap: 6px;
  flex: 0 0 auto;
  height: 36px;
  padding: 0 16px;
  border: 0;
  border-radius: 9px;
  background: var(--hp-ink);
  color: #fff;
  font-size: 13px;
  font-weight: 500;
  cursor: pointer;
  transition: background 140ms ease;
}
.hp .search .go:hover {
  background: #22262f;
}

.hp .hot {
  display: flex;
  align-items: center;
  flex-wrap: wrap;
  gap: 8px;
  margin-top: 14px;
  font-size: 12.5px;
  color: var(--hp-muted);
}
.hp .hot-pill {
  padding: 3px 10px;
  border: 1px solid var(--hp-line);
  border-radius: 999px;
  background: #fff;
  color: var(--hp-ink2);
  font-size: 12px;
  cursor: pointer;
  transition: background 140ms ease, border-color 140ms ease;
}
.hp .hot-pill:hover {
  background: #fcfcfe;
  border-color: #d4d8e1;
}

/* 虹彩面板：尺寸由 .visual 控制，canvas 由子组件铺满 */
.hp .visual {
  position: relative;
  width: 100%;
  max-width: 100%;
  min-width: 0;
  height: 428px;
  border-radius: 24px;
  overflow: hidden;
  isolation: isolate;
  background: #fff;
  box-shadow: 0 1px 2px rgba(16, 20, 30, 0.05), 0 30px 60px -34px rgba(48, 40, 110, 0.42);
}
.hp .visual::before {
  content: "";
  position: absolute;
  inset: 0;
  z-index: 1;
  pointer-events: none;
  background: linear-gradient(148deg, rgba(255, 255, 255, 0.14) 0%, rgba(255, 255, 255, 0.05) 46%, rgba(255, 255, 255, 0.1) 100%);
}
.hp .visual::after {
  content: "";
  position: absolute;
  inset: 0;
  z-index: 3;
  border-radius: 24px;
  pointer-events: none;
  box-shadow: inset 0 0 0 1px rgba(255, 255, 255, 0.5), inset 0 1px 0 rgba(255, 255, 255, 0.75);
}
.hp .float {
  position: absolute;
  left: 16px;
  right: 16px;
  bottom: 16px;
  z-index: 2;
  padding: 13px 14px;
  border: 1px solid rgba(255, 255, 255, 0.7);
  border-radius: 15px;
  background: rgba(255, 255, 255, 0.78);
  backdrop-filter: blur(18px) saturate(118%);
  box-shadow: 0 12px 30px -18px rgba(20, 22, 40, 0.45);
}
.hp .float .cap {
  display: flex;
  align-items: center;
  gap: 7px;
  margin-bottom: 9px;
  font-size: 11px;
  color: #4b5160;
  letter-spacing: 0.02em;
}
.hp .live {
  width: 6px;
  height: 6px;
  border-radius: 50%;
  background: #22a06b;
  box-shadow: 0 0 0 3px rgba(34, 160, 107, 0.16);
}
.hp .float .row {
  display: flex;
  align-items: center;
  gap: 10px;
}
.hp .float .lg-sm {
  display: grid;
  place-items: center;
  flex: 0 0 auto;
  width: 26px;
  height: 26px;
  padding: 3px;
  border: 1px solid rgba(255, 255, 255, 0.9);
  border-radius: 7px;
  background: #fff;
}
.hp .float .lg-sm img {
  object-fit: contain;
  display: block;
}
.hp .float .t {
  flex: 1;
  min-width: 0;
}
.hp .float .t b {
  display: block;
  font-size: 13px;
  font-weight: 600;
  letter-spacing: -0.1px;
  white-space: nowrap;
  overflow: hidden;
  text-overflow: ellipsis;
  color: var(--hp-ink);
}
.hp .float .t i {
  font-style: normal;
  font-family: var(--hp-mono);
  font-size: 10.5px;
  color: #5d6472;
  white-space: nowrap;
  overflow: hidden;
  text-overflow: ellipsis;
  display: block;
}
.hp .float .n {
  flex: 0 0 auto;
  padding: 2px 7px;
  border: 1px solid rgba(255, 255, 255, 0.9);
  border-radius: 6px;
  background: rgba(255, 255, 255, 0.8);
  font-family: var(--hp-mono);
  font-size: 11px;
  font-variant-numeric: tabular-nums;
  color: #3d4453;
}

/* ---------------- ② 数据条 ---------------- */
.hp .stats {
  display: grid;
  grid-template-columns: repeat(4, 1fr);
  margin-top: 56px;
  border-top: 1px solid var(--hp-line);
  border-bottom: 1px solid var(--hp-line);
}
.hp .stat {
  position: relative;
  padding: 24px 0 24px 26px;
}
.hp .stat:first-child {
  padding-left: 0;
}
.hp .stat + .stat::before {
  content: "";
  position: absolute;
  left: 0;
  top: 26px;
  bottom: 26px;
  width: 1px;
  background: var(--hp-line);
}
.hp .stat b {
  display: block;
  font-family: var(--hp-mono);
  font-size: 26px;
  font-weight: 700;
  letter-spacing: -1px;
  font-variant-numeric: tabular-nums;
  color: var(--hp-ink);
}
.hp .stat span {
  font-size: 12.5px;
  color: var(--hp-muted);
}

/* ---------------- section 通用 ---------------- */
.hp .section {
  padding-top: 56px;
}
.hp .sec-head {
  display: flex;
  align-items: flex-end;
  justify-content: space-between;
  gap: 20px;
  margin-bottom: 20px;
}
.hp .sec-head h2 {
  margin: 0;
  font-size: 21px;
  font-weight: 700;
  letter-spacing: -0.6px;
  color: var(--hp-ink);
}
.hp .sec-head p {
  margin: 6px 0 0;
  font-size: 13.5px;
  color: var(--hp-muted);
}
.hp .more {
  display: inline-flex;
  align-items: center;
  gap: 5px;
  flex: 0 0 auto;
  font-size: 13px;
  color: var(--hp-ink2);
  text-decoration: none;
}
.hp .more:hover {
  color: var(--hp-brand-ink);
}

/* ---------------- ③ 方向墙（跑马灯） ---------------- */
/* 头部：标题靠左、说明与入口右对齐，底部对齐（参考稿版式） */
.hp .sec-head.split {
  display: grid;
  grid-template-columns: minmax(220px, 0.62fr) minmax(0, 1fr);
  gap: 36px;
  align-items: end;
}
.hp .split-side {
  display: flex;
  align-items: center;
  justify-content: flex-end;
  gap: 20px;
  text-align: right;
}
.hp .split-side p {
  margin: 0;
  max-width: 30em;
}

.hp .wall {
  position: relative;
  display: grid;
  gap: 14px;
  padding: 4px 0;
}
/* 两侧渐隐用背景色渐变兜底：mask-image 在部分软件渲染下不生效 */
.hp .wall::before,
.hp .wall::after {
  content: "";
  position: absolute;
  top: 0;
  bottom: 0;
  width: 56px;
  z-index: 2;
  pointer-events: none;
}
.hp .wall::before {
  left: 0;
  background: linear-gradient(90deg, var(--hp-bg) 0%, rgba(251, 251, 253, 0) 100%);
}
.hp .wall::after {
  right: 0;
  background: linear-gradient(270deg, var(--hp-bg) 0%, rgba(251, 251, 253, 0) 100%);
}
.hp .marquee {
  display: flex;
  overflow: hidden;
}
.hp .track {
  display: flex;
  width: max-content;
  animation: hp-slide var(--dur, 60s) linear infinite;
  will-change: transform;
}
.hp .marquee[data-direction="right"] .track {
  animation-direction: reverse;
}
/* 第二行错开起步位置，两行不会整齐对缝 */
.hp .marquee:nth-child(2) .track {
  margin-left: -70px;
}
.hp .marquee:hover .track {
  animation-play-state: paused;
}
.hp .half {
  display: flex;
}
@keyframes hp-slide {
  from { transform: translate3d(0, 0, 0); }
  to { transform: translate3d(-50%, 0, 0); }
}

.hp .pill {
  display: inline-flex;
  align-items: center;
  justify-content: center;
  gap: 10px;
  box-sizing: border-box;
  width: 128px;
  height: 46px;
  padding: 0 14px;
  margin-right: 14px;
  border: 1px solid var(--hp-line);
  border-radius: 999px;
  background: #fff;
  color: var(--hp-ink2);
  font-size: 14px;
  font-weight: 500;
  white-space: nowrap;
  text-decoration: none;
  transition: border-color 160ms ease, box-shadow 160ms ease, color 160ms ease;
}
.hp .pill:hover {
  border-color: #cfd4de;
  color: var(--hp-ink);
  box-shadow: 0 2px 8px -4px rgba(16, 20, 30, 0.25);
}
.hp .mark {
  display: grid;
  place-items: center;
  flex: none;
  width: 22px;
  height: 22px;
  border-radius: 50%;
  background: hsl(var(--h, 220) 72% 52% / 0.1);
}
.hp .mark img {
  object-fit: contain;
  display: block;
}
.hp .pill .nm {
  letter-spacing: -0.1px;
}
/* 补位空框：虚线 + 骨架块，不抢真实内容 */
.hp .pill--ghost {
  gap: 10px;
  padding: 0 14px;
  border-style: dashed;
  border-color: #ebeef4;
  background: #fcfcfe;
  pointer-events: none;
}
.hp .ghost-sq {
  flex: none;
  width: 22px;
  height: 22px;
  border-radius: 50%;
  background: #f1f3f8;
}
.hp .ghost-bar {
  width: 46px;
  height: 9px;
  border-radius: 5px;
  background: #f1f3f8;
}
@media (prefers-reduced-motion: reduce) {
  .hp .track {
    animation: none;
  }
  .hp .marquee {
    overflow-x: auto;
  }
}

/* ---------------- ④ 课程卡 ---------------- */
.hp .grid {
  display: grid;
  grid-template-columns: repeat(3, minmax(0, 1fr));
  gap: 14px;
}
.hp .card {
  position: relative;
  display: flex;
  flex-direction: column;
  padding: 16px 17px 0;
  border: 1px solid var(--hp-line);
  border-radius: var(--hp-r);
  background: var(--hp-card);
  transition: transform 180ms ease, box-shadow 180ms ease, border-color 180ms ease;
}
.hp .card:hover {
  border-color: #d8dce6;
  transform: translateY(-2px);
  box-shadow: 0 16px 32px -22px rgba(16, 20, 30, 0.45);
}
.hp .card .top {
  display: flex;
  gap: 12px;
  align-items: flex-start;
}
.hp .card .lg {
  display: grid;
  place-items: center;
  flex: 0 0 auto;
  width: 40px;
  height: 40px;
  border: 1px solid #eef0f5;
  border-radius: 11px;
  background: #f6f7fa;
}
.hp .card .lg img {
  object-fit: contain;
  display: block;
}
.hp .ttl {
  flex: 1;
  min-width: 0;
}
.hp .ttl h3 {
  margin: 0;
  font-size: 14.5px;
  font-weight: 600;
  letter-spacing: -0.2px;
  color: var(--hp-ink);
  white-space: nowrap;
  overflow: hidden;
  text-overflow: ellipsis;
}
.hp .ttl .src {
  margin-top: 2px;
  font-size: 11.5px;
  color: var(--hp-muted);
  white-space: nowrap;
  overflow: hidden;
  text-overflow: ellipsis;
}
.hp .fav {
  position: relative;
  z-index: 2;
  display: grid;
  place-items: center;
  flex: 0 0 auto;
  width: 26px;
  height: 26px;
  border: 0;
  border-radius: 7px;
  background: transparent;
  color: #c4c9d2;
  cursor: pointer;
  transition: color 140ms ease, background 140ms ease;
}
.hp .fav:hover {
  background: #f3f4f8;
  color: var(--hp-ink2);
}
.hp .fav.on {
  color: #e2564d;
}
.hp .desc {
  margin: 11px 0 0;
  min-height: 43px;
  font-size: 12.8px;
  line-height: 1.66;
  color: var(--hp-muted);
  display: -webkit-box;
  -webkit-line-clamp: 2;
  -webkit-box-orient: vertical;
  overflow: hidden;
}
.hp .tags {
  display: flex;
  flex-wrap: wrap;
  align-items: center;
  gap: 6px;
  margin: 12px 0 2px;
  min-height: 21px;
}
/* 标签走正文字体：等宽字体会把中文压成点阵感，字距也被拉散 */
.hp .tag {
  display: inline-flex;
  align-items: center;
  box-sizing: border-box;
  height: 21px;
  padding: 0 9px;
  border: 1px solid transparent;
  border-radius: 999px;
  background: #f4f5f9;
  font-family: var(--hp-sans);
  font-size: 11.5px;
  font-weight: 500;
  line-height: 1;
  letter-spacing: 0;
  color: var(--hp-ink2);
  white-space: nowrap;
}
.hp .tag--lv {
  border-color: #e9ebf2;
  background: #fff;
  color: var(--hp-muted);
}
.hp .meta {
  display: flex;
  align-items: center;
  gap: 8px;
  margin: auto -17px 0;
  padding: 10px 17px;
  border-top: 1px solid var(--hp-line2);
  font-family: var(--hp-sans);
  font-size: 12px;
  font-variant-numeric: tabular-nums;
  letter-spacing: 0;
  color: var(--hp-muted);
}
.hp .meta .st {
  font-weight: 500;
  color: var(--hp-ink2);
}
.hp .meta .sep {
  width: 1px;
  height: 10px;
  background: var(--hp-line);
}
.hp .lvl {
  display: flex;
  align-items: center;
  gap: 2px;
  margin-left: auto;
}
.hp .lvl i {
  width: 3px;
  height: 9px;
  border-radius: 1px;
  background: #e5e7ec;
}
.hp .lvl i.on {
  background: #a9b0bd;
}
.hp .stretch {
  position: absolute;
  inset: 0;
  z-index: 1;
  border-radius: var(--hp-r);
  text-decoration: none;
}
.hp .stretch:focus-visible {
  outline: 2px solid var(--hp-brand);
  outline-offset: 2px;
}

/* ---------------- ⑤ CTA ---------------- */
.hp .cta {
  position: relative;
  display: grid;
  grid-template-columns: minmax(0, 1fr) 400px;
  align-items: center;
  min-height: 264px;
  margin-top: 56px;
  border-radius: 22px;
  overflow: hidden;
  isolation: isolate;
  background: #0a0c12;
  box-shadow: 0 30px 60px -40px rgba(10, 12, 20, 0.6);
}
.hp .cta .veil {
  position: absolute;
  inset: 0;
  z-index: 1;
  pointer-events: none;
  background: radial-gradient(120% 100% at 0% 50%, rgba(10, 12, 18, 0.95) 0%, rgba(10, 12, 18, 0) 46%);
}
.hp .cta-inner {
  position: relative;
  z-index: 2;
  max-width: 560px;
  padding: 44px 0 44px 44px;
  color: #fff;
}
.hp .cta h2 {
  margin: 0 0 12px;
  font-size: 29px;
  line-height: 1.24;
  letter-spacing: -1px;
  font-weight: 700;
  color: #fff;
}
.hp .cta p {
  margin: 0 0 24px;
  font-size: 14px;
  line-height: 1.75;
  color: rgba(255, 255, 255, 0.66);
}
.hp .cta .btns {
  display: flex;
  flex-wrap: wrap;
  gap: 10px;
}
.hp .cta .b1 {
  display: inline-flex;
  align-items: center;
  gap: 7px;
  height: 40px;
  padding: 0 18px;
  border-radius: 10px;
  background: #fff;
  color: #0a0c12;
  font-size: 13.5px;
  font-weight: 600;
  text-decoration: none;
  transition: background 160ms ease;
}
.hp .cta .b1:hover {
  background: #f0f2f7;
  color: #0a0c12;
}
.hp .cta .b2 {
  display: inline-flex;
  align-items: center;
  gap: 7px;
  height: 40px;
  padding: 0 16px;
  border: 1px solid rgba(255, 255, 255, 0.24);
  border-radius: 10px;
  color: #fff;
  font-size: 13.5px;
  text-decoration: none;
  transition: background 160ms ease;
}
.hp .cta .b2:hover {
  background: rgba(255, 255, 255, 0.08);
  color: #fff;
}
.hp .cta-card {
  position: absolute;
  right: 22px;
  bottom: 22px;
  z-index: 2;
  width: 320px;
  padding: 13px 14px;
  border: 1px solid rgba(255, 255, 255, 0.18);
  border-radius: 15px;
  background: rgba(8, 10, 16, 0.55);
  backdrop-filter: blur(16px) saturate(120%);
  box-shadow: 0 18px 40px -24px rgba(0, 0, 0, 0.85);
}
.hp .cta-card .cap {
  display: flex;
  align-items: center;
  gap: 7px;
  margin-bottom: 9px;
  font-size: 11px;
  color: rgba(255, 255, 255, 0.66);
  letter-spacing: 0.02em;
}
.hp .cta-card .row {
  display: flex;
  align-items: center;
  gap: 10px;
}
.hp .cta-card .t {
  flex: 1;
  min-width: 0;
}
.hp .cta-card .t b {
  display: block;
  font-size: 13px;
  font-weight: 600;
  letter-spacing: -0.1px;
  color: #fff;
  white-space: nowrap;
  overflow: hidden;
  text-overflow: ellipsis;
}
.hp .cta-card .t i {
  display: block;
  font-style: normal;
  font-size: 10.5px;
  color: rgba(255, 255, 255, 0.58);
  white-space: nowrap;
  overflow: hidden;
  text-overflow: ellipsis;
}
/* 深色面板上不用红字表达难度，改用左竖条 */
.hp .cta-card .diff {
  flex: 0 0 auto;
  padding-left: 6px;
  border-left: 2px solid #58b8ff;
  font-size: 10.5px;
  color: #fff;
  white-space: nowrap;
}
.hp .cta-card .diff[data-d="1"] { border-left-color: #4ed3a0; }
.hp .cta-card .diff[data-d="2"] { border-left-color: #f0bd63; }
.hp .cta-card .diff[data-d="3"] { border-left-color: #ff8a7a; }

/* ---------------- 响应式 ---------------- */
@media (max-width: 1180px) {
  .hp .hero-inner {
    grid-template-columns: minmax(0, 1fr) 380px;
    gap: 36px;
  }
  .hp .visual {
    width: 100%;
    max-width: 380px;
  }
  .hp .hero h1 {
    font-size: 44px;
    letter-spacing: -1.8px;
  }
  .hp .visual {
    height: 380px;
  }
}
@media (max-width: 1080px) {
  .hp .hero-inner {
    grid-template-columns: minmax(0, 1fr) 360px;
    gap: 32px;
  }
  .hp .visual {
    width: 100%;
    max-width: 360px;
    height: 360px;
  }
  .hp .sec-head.split {
    grid-template-columns: minmax(0, 1fr);
    gap: 8px;
    align-items: start;
  }
  .hp .split-side {
    justify-content: flex-start;
    gap: 14px;
    flex-wrap: wrap;
    text-align: left;
  }
  .hp .split-side p {
    max-width: none;
  }
  .hp .cta {
    grid-template-columns: minmax(0, 1fr);
  }
  .hp .cta-inner {
    max-width: none;
  }
  .hp .cta-card {
    position: static;
    width: auto;
    margin: 0 44px 32px;
    justify-self: start;
  }
}
@media (max-width: 900px) {
  .hp .hero-inner {
    grid-template-columns: minmax(0, 1fr);
    gap: 28px;
  }
  .hp .visual {
    order: 2;
    width: 100%;
    max-width: 100%;
    height: 240px;
  }
  .hp .hero h1 {
    font-size: 33px;
    letter-spacing: -1.3px;
  }
  .hp .lede {
    max-width: none;
  }
  .hp .grid {
    grid-template-columns: repeat(2, minmax(0, 1fr));
  }
  .hp .stats {
    grid-template-columns: repeat(2, 1fr);
  }
  .hp .stat {
    padding-left: 0;
  }
  .hp .stat + .stat::before {
    display: none;
  }
  .hp .stat:nth-child(3) {
    border-top: 1px solid var(--hp-line);
  }
  .hp .stat:nth-child(3),
  .hp .stat:nth-child(4) {
    padding-top: 22px;
  }
  .hp .cta-card {
    margin: 0 22px 26px;
  }
}
@media (max-width: 680px) {
  .hp .wrap {
    padding: 0 18px;
  }
  .hp .hero {
    padding-top: 40px;
  }
  .hp .visual {
    width: 100%;
    max-width: 100%;
    height: 200px;
  }
  .hp .lede {
    font-size: 14px;
  }
  .hp .search {
    max-width: none;
    width: 100%;
  }
  .hp .search .enter-hint {
    display: none;
  }
  .hp .stats {
    margin-top: 44px;
  }
  .hp .section {
    padding-top: 44px;
  }
  .hp .wall {
    gap: 10px;
  }
  .hp .grid {
    grid-template-columns: minmax(0, 1fr);
  }
  .hp .cta {
    margin-top: 44px;
  }
  .hp .cta-inner {
    padding: 32px 22px;
  }
  .hp .cta h2 {
    font-size: 23px;
  }
  .hp .cta-card {
    margin: 0 22px 22px;
  }
  .hp .float {
    left: 12px;
    right: 12px;
    bottom: 12px;
    padding: 11px 12px;
  }
}
</style>
