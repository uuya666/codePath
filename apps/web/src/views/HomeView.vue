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

        <div class="visual" :class="{ 'visual--mono': theme.isDark }">
          <BalatroCanvas
            v-if="theme.isDark"
            class="visual__mono"
            color1="#141418"
            color2="#f4f4f6"
            color3="#000000"
            :contrast="3.4"
            :lighting="0.32"
            :swirl="0.3"
            :speed="0.7"
            :scale="1.15"
            :detail="5"
            :pixel-size="1"
            :mouse-strength="1.1"
          />
          <IridescenceCanvas v-else variant="hero" />
          <div class="float float--quote">
            <blockquote class="quote">
              <p>{{ dailyQuote.quote.text }}</p>
            </blockquote>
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
      <p v-else class="empty">
        分类数据暂不可用，可直接进入
        <RouterLink to="/learn">课程中心</RouterLink>
        或
        <RouterLink to="/practice">练习沙箱</RouterLink>
        。
      </p>
    </section>

    <!-- ④ 本周精选 -->
    <section id="pick" class="wrap section">
      <div class="sec-head">
        <div>
          <h2>本周精选</h2>
          <p>优先挑你已经开过头的课，接着往下走。</p>
        </div>
        <div class="more-row">
          <RouterLink class="more" to="/favorites">我的收藏</RouterLink>
          <RouterLink class="more" to="/learn">
            查看全部
            <AppIcon name="arrow-right" :size="14" />
          </RouterLink>
        </div>
      </div>

      <div v-if="featured.length" class="grid">
        <article v-for="course in featured" :key="course.id" class="card">
          <div class="top">
            <span class="lg">
              <img
                :src="courseIconSrc(course.slug, course.categoryCode)"
                :alt="course.title"
                width="24"
                height="24"
                loading="lazy"
                decoding="async"
              />
            </span>
            <div class="ttl">
              <h3>{{ course.title }}</h3>
              <div class="src">{{ course.slug }}</div>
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
      <p v-else class="empty">
        {{ featuredEmpty }}
        <RouterLink to="/problems">题库</RouterLink>
        ·
        <RouterLink to="/practice">练习沙箱</RouterLink>
        ·
        <RouterLink to="/learn">学习站</RouterLink>
      </p>
    </section>

    <!-- ④.5 项目集训营 -->
    <section id="camps" class="wrap section">
      <div class="sec-head">
        <div>
          <h2>项目集训营</h2>
          <p>按阶段刷题与复盘，也可用 AI 生成专属营。</p>
        </div>
        <div class="more-row">
          <RouterLink class="more" to="/camps#ai-camp">AI 生成</RouterLink>
          <RouterLink class="more" to="/camps">
            查看全部
            <AppIcon name="arrow-right" :size="14" />
          </RouterLink>
        </div>
      </div>

      <div v-if="campStrip.length" class="camp-strip">
        <RouterLink
          v-for="c in campStrip"
          :key="c.id"
          class="camp-chip"
          :to="`/camps/${c.slug}`"
        >
          <div class="camp-chip__top">
            <span class="camp-diff" :data-d="c.difficulty">{{ campDiffLabel(c.difficulty) }}</span>
            <span v-if="c.mine" class="camp-mark">我的</span>
            <span v-else-if="c.source === 'AI'" class="camp-mark">AI</span>
            <span v-if="(c.progressPercent || 0) >= 100" class="camp-mark ok">完成</span>
            <span v-else-if="c.started" class="camp-mark">进行中</span>
          </div>
          <strong>{{ c.title }}</strong>
          <span class="camp-meta">
            {{ c.problemDone || 0 }}/{{ c.problemTotal || 0 }} 题 · {{ c.progressPercent || 0 }}%
          </span>
          <i class="camp-bar" aria-hidden="true"><b :style="{ width: `${c.progressPercent || 0}%` }" /></i>
        </RouterLink>
      </div>
      <p v-else-if="campsError" class="empty">
        集训营暂不可用
        <button type="button" class="retry" @click="retryCamps">重试</button>
      </p>
      <p v-else class="empty">
        {{ campsEmpty }}
        <RouterLink to="/camps#ai-camp">用 AI 生成</RouterLink>
      </p>
    </section>

    <!-- ⑤ CTA -->
    <section class="wrap">
      <div class="cta">
        <BalatroCanvas
          v-if="theme.isDark"
          class="cta__mono"
          color1="#141418"
          color2="#f4f4f6"
          color3="#000000"
          :contrast="3.2"
          :lighting="0.3"
          :swirl="0.26"
          :speed="0.55"
          :scale="1.05"
          :detail="5"
          :pixel-size="1"
          :mouse-strength="0.9"
        />
        <IridescenceCanvas v-else variant="cta" />
        <div class="veil" aria-hidden="true" />
        <div class="cta-inner">
          <h2>把今天学到的那一步<br />立刻练成手感</h2>
          <p>今日一题跟课程走；练习沙箱随便试；打卡把坚持攒下来。判题、错题与面试复盘都在同一条线上。</p>
          <div class="btns">
            <RouterLink class="b1" :to="daily ? `/problems/${daily.slug}` : '/problems'">
              开始今日一题
              <AppIcon name="arrow-right" :size="14" />
            </RouterLink>
            <RouterLink class="b2" to="/practice">
              练习沙箱
              <AppIcon name="code" :size="14" />
            </RouterLink>
            <RouterLink class="b2" to="/camps">
              项目集训营
              <AppIcon name="arrow-right" :size="14" />
            </RouterLink>
            <RouterLink class="b2" to="/growth">
              打卡日历
              <AppIcon name="calendar" :size="14" />
            </RouterLink>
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
import BalatroCanvas from '../components/home/BalatroCanvas.vue'
import IridescenceCanvas from '../components/home/IridescenceCanvas.vue'
import { fetchCategories, type Category, type CourseCard } from '../api/content'
import { http } from '../api/http'
import { useFavoritesStore } from '../stores/favorites'
import { useThemeStore } from '../stores/theme'
import { dailyQuoteMeta } from '../data/dailyQuotes'
import { categoryIconSrc } from '../utils/categoryIcons'
import { courseIconSrc } from '../utils/courseIcons'

interface ProblemBrief {
  id: number
  slug: string
  title: string
  difficulty: string
}

interface CampBrief {
  id: number
  slug: string
  title: string
  difficulty?: string
  source?: string
  mine?: boolean
  started?: boolean
  progressPercent?: number
  problemDone?: number
  problemTotal?: number
}

/* 方向墙里的一个格子：真实分类，或补位空框 */
interface WallItem {
  cat?: Category
}

const DASH = '—'
/* 分类卡计数与「本周精选」都基于同一批课程，取 60 门做聚合，避免只看第一页 12 门 */
const AGGREGATE_SIZE = 60

const router = useRouter()
const iconSrc = categoryIconSrc

const categories = ref<Category[]>([])
const courses = ref<CourseCard[]>([])
const problems = ref<ProblemBrief[]>([])
const daily = ref<ProblemBrief | null>(null)
const courseTotal = ref<number | null>(null)
const categoriesOk = ref(false)
const problemsOk = ref(false)
const featuredError = ref(false)
const camps = ref<CampBrief[]>([])
const campsError = ref(false)
const loading = ref(true)
const keyword = ref('')
const searchInput = ref<HTMLInputElement | null>(null)
const pendingSlug = ref('')
const favorites = useFavoritesStore()
/* 深色皮肤下虹彩面板换成黑白流体（Balatro 着色器），浅色主题保持原样 */
const theme = useThemeStore()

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

/* Hero 浮卡：按本地日期固定推送一条编程鸡汤 */
const dailyQuote = dailyQuoteMeta()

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

const featuredEmpty = computed(() => (loading.value ? '课程加载中…' : '暂无已发布课程。'))

const campStrip = computed(() =>
  [...camps.value]
    .sort((a, b) => {
      const am = a.mine ? 1 : 0
      const bm = b.mine ? 1 : 0
      if (am !== bm) return bm - am
      const aa = a.started && (a.progressPercent || 0) < 100 ? 1 : 0
      const ba = b.started && (b.progressPercent || 0) < 100 ? 1 : 0
      if (aa !== ba) return ba - aa
      return (b.progressPercent || 0) - (a.progressPercent || 0)
    })
    .slice(0, 4),
)

const campsEmpty = computed(() => (loading.value ? '集训营加载中…' : '暂无集训营。'))

function campDiffLabel(d?: string) {
  return d === 'EASY' ? '简单' : d === 'MEDIUM' ? '中等' : d === 'HARD' ? '困难' : d || '—'
}

/* —— 方向墙：两行跑马灯，分类不足时用空框补足长度 —— */
const HUES: Record<string, number> = {
  frontend: 246,
  backend: 191,
  interview: 333,
  api: 155,
  middleware: 33,
  ops: 262,
  testing: 173,
  ai: 268,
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

function isFav(slug: string): boolean {
  return favorites.isFav(slug)
}

function toggleFav(slug: string) {
  void favorites.toggle(slug)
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

async function loadCamps() {
  campsError.value = false
  try {
    const { data } = await http.get<CampBrief[]>('/camps')
    camps.value = Array.isArray(data) ? data : []
  } catch {
    campsError.value = true
    camps.value = []
  }
}

function retryCamps() {
  void loadCamps()
}

onMounted(async () => {
  const [, categoryRes, problemRes, dailyRes] = await Promise.allSettled([
    loadCourses(),
    fetchCategories(),
    http.get<ProblemBrief[]>('/problems'),
    http.get<ProblemBrief>('/problems/daily'),
    loadCamps(),
  ])

  if (categoryRes.status === 'fulfilled') {
    categories.value = Array.isArray(categoryRes.value) ? categoryRes.value : []
    categoriesOk.value = true
  }
  if (problemRes.status === 'fulfilled') {
    problems.value = Array.isArray(problemRes.value.data) ? problemRes.value.data : []
    problemsOk.value = true
  }
  if (dailyRes.status === 'fulfilled' && dailyRes.value.data?.slug) {
    daily.value = dailyRes.value.data
  } else if (problems.value.length) {
    daily.value = problems.value[0]
  }
  loading.value = false
})
</script>

<style scoped>
.hp {
  --hp-bg: var(--bg);
  --hp-ink: var(--ink);
  --hp-ink2: var(--ink2);
  --hp-muted: var(--muted);
  --hp-faint: var(--faint);
  --hp-line: var(--line);
  --hp-line2: var(--line-soft);
  --hp-card: var(--panel);
  --hp-brand: var(--brand);
  --hp-brand-ink: var(--brand-ink);
  --hp-brand-soft: var(--brand-soft);
  --hp-violet: var(--violet);
  --hp-cyan: var(--cyan);
  --hp-rose: var(--rose);
  --hp-sans: var(--font-sans);
  --hp-mono: var(--font-mono);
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
.hp .empty {
  margin: 0;
  padding: 20px 0;
  font-size: 13px;
  color: var(--hp-muted);
}
.hp .empty a {
  color: var(--hp-brand, var(--brand));
  text-decoration: none;
}
.hp .empty a:hover { text-decoration: underline; }
.hp .retry {
  margin-left: 10px;
  height: 26px;
  padding: 0 12px;
  border: 1px solid var(--hp-line);
  border-radius: 7px;
  background: var(--hp-card);
  color: var(--hp-ink2);
  font-size: 12px;
  cursor: pointer;
  transition: background 140ms ease, border-color 140ms ease;
}
.hp .retry:hover {
  background: var(--hp-line2);
  border-color: var(--ghost-border-hover);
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
  background: var(--hp-card);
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
  background: var(--hp-card);
  border: 1px solid var(--hp-line);
  border-radius: 13px;
  box-shadow: 0 1px 2px rgba(16, 20, 30, 0.04), 0 12px 28px -18px rgba(16, 20, 30, 0.22);
  transition: border-color 180ms ease, box-shadow 180ms ease;
}
.hp .search:focus-within {
  border-color: var(--focus-border);
  box-shadow: 0 0 0 4px var(--focus-ring), 0 14px 30px -20px rgba(16, 20, 30, 0.3);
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
  background: var(--solid-bg);
  color: var(--solid-ink);
  font-size: 13px;
  font-weight: 500;
  cursor: pointer;
  transition: background 140ms ease;
}
.hp .search .go:hover {
  background: var(--solid-bg-hover);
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
  background: var(--hp-card);
  color: var(--hp-ink2);
  font-size: 12px;
  cursor: pointer;
  transition: background 140ms ease, border-color 140ms ease;
}
.hp .hot-pill:hover {
  background: var(--hp-line2);
  border-color: var(--ghost-border-hover);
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
  background: var(--hp-card);
  box-shadow: 0 1px 2px rgba(16, 20, 30, 0.05), 0 30px 60px -34px rgba(48, 40, 110, 0.42);
}
/* 黑白流体铺满面板：绝对定位后由 ::before / ::after 两层叠加收边 */
.hp .visual__mono {
  position: absolute;
  inset: 0;
  z-index: 0;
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
  padding: 16px 18px;
  border: 1px solid var(--glass-border);
  border-radius: 16px;
  background: var(--glass-bg);
  backdrop-filter: blur(20px) saturate(120%);
  box-shadow: 0 14px 32px -20px rgba(20, 22, 40, 0.5);
}
.hp .float--quote .quote {
  margin: 0;
  position: relative;
  padding-left: 14px;
}
.hp .float--quote .quote::before {
  content: "";
  position: absolute;
  left: 0;
  top: 3px;
  bottom: 3px;
  width: 3px;
  border-radius: 999px;
  background: linear-gradient(180deg, var(--brand), color-mix(in srgb, var(--brand) 35%, #9b8cff));
}
.hp .float--quote .quote p {
  margin: 0;
  font-size: 14px;
  font-weight: 600;
  line-height: 1.6;
  letter-spacing: -0.2px;
  color: var(--hp-ink);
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
.hp .more-row {
  display: flex;
  align-items: center;
  gap: 14px;
  flex: 0 0 auto;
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
  background: linear-gradient(90deg, var(--hp-bg) 0%, transparent 100%);
}
.hp .wall::after {
  right: 0;
  background: linear-gradient(270deg, var(--hp-bg) 0%, transparent 100%);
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
  background: var(--hp-card);
  color: var(--hp-ink2);
  font-size: 14px;
  font-weight: 500;
  white-space: nowrap;
  text-decoration: none;
  transition: background 160ms ease, border-color 160ms ease, box-shadow 160ms ease, color 160ms ease;
}
.hp .pill:hover {
  border-color: var(--ghost-border-hover);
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
  border-color: var(--hp-line);
  background: var(--surface-soft);
  pointer-events: none;
}
.hp .ghost-sq {
  flex: none;
  width: 22px;
  height: 22px;
  border-radius: 50%;
  background: var(--surface-chip);
}
.hp .ghost-bar {
  width: 46px;
  height: 9px;
  border-radius: 5px;
  background: var(--surface-chip);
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
  border-color: var(--link-hover-border);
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
  border: 1px solid var(--hp-line);
  border-radius: 11px;
  background: var(--surface-soft);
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
  color: var(--hp-faint);
  cursor: pointer;
  transition: color 140ms ease, background 140ms ease;
}
.hp .fav:hover {
  background: var(--surface-chip);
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
  background: var(--surface-chip);
  font-family: var(--hp-sans);
  font-size: 11.5px;
  font-weight: 500;
  line-height: 1;
  letter-spacing: 0;
  color: var(--hp-ink2);
  white-space: nowrap;
}
.hp .tag--lv {
  border-color: var(--hp-line);
  background: transparent;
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
  background: var(--hp-line);
}
.hp .lvl i.on {
  background: var(--hp-faint);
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
/* CTA 里的黑白流体：铺满整条灯箱，左侧渐隐给文字让位 */
.hp .cta .cta__mono {
  position: absolute;
  inset: 0;
  z-index: 0;
  width: 100%;
  height: 100%;
  -webkit-mask-image: linear-gradient(100deg, transparent 8%, rgba(0, 0, 0, 0.34) 44%, #000 76%);
  mask-image: linear-gradient(100deg, transparent 8%, rgba(0, 0, 0, 0.34) 44%, #000 76%);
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
/* CTA 是一条固定深色灯箱，两套主题下都是深底，所以按钮色值固定、不跟主题令牌 */
.hp .cta .b1 {
  display: inline-flex;
  align-items: center;
  gap: 7px;
  height: 40px;
  padding: 0 18px;
  border-radius: 10px;
  background: #f2f5fb;
  color: #0a0c12;
  font-size: 13.5px;
  font-weight: 600;
  text-decoration: none;
  transition: background 160ms ease;
}
.hp .cta .b1:hover {
  background: #ffffff;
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
/* ---------------- 深色主题微调 ----------------
   深空底上把高饱和色块压一档、给暗底补细描边，避免整页只剩一块亮斑 */
html[data-theme="dark"] .hp .hero h1 .grad {
  background: linear-gradient(96deg, #9aa6ff 0%, #6fd0e4 46%, #b9a6ff 100%);
  -webkit-background-clip: text;
  background-clip: text;
}
html[data-theme="dark"] .hp .visual {
  box-shadow: 0 30px 60px -34px rgba(0, 0, 0, 0.9), 0 1px 2px rgba(0, 0, 0, 0.4);
}
html[data-theme="dark"] .hp .visual::before {
  background: linear-gradient(148deg, rgba(6, 9, 16, 0.34) 0%, rgba(6, 9, 16, 0.16) 46%, rgba(6, 9, 16, 0.32) 100%);
}
/* 虹彩画布本身也压一档：深空底上纯亮色面会像贴了块灯片 */
html[data-theme="dark"] .hp .visual :deep(.iri) {
  filter: saturate(0.86) brightness(0.82);
}
html[data-theme="dark"] .hp .cta :deep(.iri) {
  filter: saturate(0.8) brightness(0.72);
}
/* 黑白流体面板：只加一层收边暗角让它融进深空，不再整块压亮 */
html[data-theme="dark"] .hp .visual--mono::before {
  background:
    radial-gradient(126% 104% at 50% 40%, rgba(4, 6, 11, 0) 40%, rgba(4, 6, 11, 0.52) 100%),
    linear-gradient(180deg, rgba(4, 6, 11, 0.08), rgba(4, 6, 11, 0.24));
}
html[data-theme="dark"] .hp .visual--mono .float {
  background: rgba(4, 6, 11, 0.86);
  border-color: rgba(255, 255, 255, 0.16);
}
html[data-theme="dark"] .hp .visual::after {
  box-shadow: inset 0 0 0 1px rgba(255, 255, 255, 0.1), inset 0 1px 0 rgba(255, 255, 255, 0.14);
}
html[data-theme="dark"] .hp .card .lg {
  background: rgba(255, 255, 255, 0.1);
  border-color: rgba(255, 255, 255, 0.08);
}
/* MySQL / Jest 这类深色 Logo 在近黑底板上会糊掉，整体提亮一档 */
html[data-theme="dark"] .hp .card .lg img {
  filter: brightness(1.2) saturate(1.05);
}
/* MySQL 的海豚是深蓝描边，统一提亮仍偏暗，单独再提一档 */
html[data-theme="dark"] .hp .card .lg img[src$="/courses/mysql.svg"] {
  filter: brightness(1.55) saturate(1.1);
}
/* 方向墙胶囊不铺底色：深空底上实底会变成一排灰块盖住星场，只留细边与图标 */
html[data-theme="dark"] .hp .pill,
html[data-theme="dark"] .hp .pill--ghost {
  background: transparent;
}
html[data-theme="dark"] .hp .pill:hover {
  background: rgba(255, 255, 255, 0.045);
  box-shadow: none;
}
html[data-theme="dark"] .hp .pill--ghost {
  border-color: rgba(255, 255, 255, 0.07);
}
html[data-theme="dark"] .hp .search {
  box-shadow: 0 18px 40px -26px rgba(0, 0, 0, 0.9), inset 0 1px 0 rgba(255, 255, 255, 0.04);
}
html[data-theme="dark"] .hp .cta {
  background: #080c14;
  box-shadow: inset 0 0 0 1px rgba(255, 255, 255, 0.07), 0 30px 60px -40px rgba(0, 0, 0, 0.9);
}
/* 黑白流体比虹彩亮得多：左侧压一层实底渐变，保住正文对比度，只让右半边露图案 */
html[data-theme="dark"] .hp .cta .veil {
  background:
    linear-gradient(94deg, #080c14 0%, rgba(8, 12, 20, 0.97) 24%, rgba(8, 12, 20, 0.8) 40%, rgba(8, 12, 20, 0.34) 56%, rgba(8, 12, 20, 0) 72%),
    radial-gradient(70% 120% at 100% 50%, rgba(8, 12, 20, 0) 46%, rgba(8, 12, 20, 0.4) 100%);
}

/* ---------------- ④.5 集训营条 ---------------- */
.hp .camp-strip {
  display: grid;
  grid-template-columns: repeat(4, minmax(0, 1fr));
  gap: 12px;
}
.hp .camp-chip {
  display: grid;
  gap: 8px;
  padding: 14px 15px 13px;
  border: 1px solid var(--hp-line);
  border-radius: var(--hp-r);
  background: var(--hp-card);
  text-decoration: none;
  color: inherit;
  transition: transform 180ms ease, box-shadow 180ms ease, border-color 180ms ease;
}
.hp .camp-chip:hover {
  border-color: var(--link-hover-border);
  transform: translateY(-2px);
  box-shadow: 0 16px 32px -22px rgba(16, 20, 30, 0.45);
}
.hp .camp-chip__top {
  display: flex;
  flex-wrap: wrap;
  gap: 6px;
  align-items: center;
}
.hp .camp-diff {
  font-size: 11px;
  font-weight: 650;
  padding: 1px 7px;
  border-radius: 999px;
  border: 1px solid var(--hp-line);
  color: var(--hp-muted);
}
.hp .camp-diff[data-d='EASY'] { color: var(--ok); }
.hp .camp-diff[data-d='MEDIUM'] { color: #b7791f; }
.hp .camp-diff[data-d='HARD'] { color: var(--danger); }
.hp .camp-mark {
  font-size: 11px;
  font-weight: 650;
  padding: 1px 7px;
  border-radius: 999px;
  border: 1px solid var(--hp-line);
  color: var(--hp-muted);
  background: var(--surface-soft);
}
.hp .camp-mark.ok { color: var(--ok); }
.hp .camp-chip strong {
  font-size: 14px;
  font-weight: 600;
  letter-spacing: -0.2px;
  color: var(--hp-ink);
  white-space: nowrap;
  overflow: hidden;
  text-overflow: ellipsis;
}
.hp .camp-meta {
  font-size: 12px;
  color: var(--hp-muted);
}
.hp .camp-bar {
  display: block;
  height: 5px;
  border-radius: 99px;
  background: color-mix(in srgb, var(--hp-line) 80%, transparent);
  overflow: hidden;
}
.hp .camp-bar b {
  display: block;
  height: 100%;
  border-radius: 99px;
  background: var(--brand, #1677ff);
}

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
  /* CTA 收到单列后文字占满整卡，右半边没有留白：改为整卡淡纹 + 均匀压暗，正文对比度优先 */
  html[data-theme="dark"] .hp .cta .cta__mono {
    -webkit-mask-image: linear-gradient(180deg, #000 0%, rgba(0, 0, 0, 0.6) 62%, transparent 100%);
    mask-image: linear-gradient(180deg, #000 0%, rgba(0, 0, 0, 0.6) 62%, transparent 100%);
    opacity: 0.72;
  }
  html[data-theme="dark"] .hp .cta .veil {
    background:
      linear-gradient(180deg, rgba(8, 12, 20, 0.34) 0%, rgba(8, 12, 20, 0.56) 58%, rgba(8, 12, 20, 0.86) 100%),
      linear-gradient(96deg, rgba(8, 12, 20, 0.5) 0%, rgba(8, 12, 20, 0.22) 52%, rgba(8, 12, 20, 0) 86%);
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
  .hp .camp-strip {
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
  /* 黑白流体在窄屏需要更多纵向空间，否则底部引文卡会盖掉近一半画面 */
  .hp .visual--mono {
    height: 236px;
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
  .hp .camp-strip {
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
  .hp .float {
    left: 12px;
    right: 12px;
    bottom: 12px;
    padding: 11px 12px;
  }
}
</style>
