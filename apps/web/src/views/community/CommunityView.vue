<template>
  <div class="page page--narrow">
    <header class="page-head">
      <div>
        <h1>社区</h1>
        <p class="sub">分享学习笔记与刷题心得，可按内容域筛选</p>
      </div>
      <div class="page-actions">
        <span class="tag">{{ visiblePosts.length }} 篇帖子</span>
      </div>
    </header>

    <div v-if="error" class="notice notice--err">
      <div class="row">
        <span>{{ error }}</span>
        <button class="btn ghost sm" type="button" @click="load">重试</button>
      </div>
    </div>

    <div class="filters">
      <button
        type="button"
        class="chip"
        :class="{ on: !filter && !mineOnly }"
        @click="setFilter('')"
      >全部</button>
      <button
        v-if="auth.token"
        type="button"
        class="chip"
        :class="{ on: mineOnly }"
        @click="toggleMine"
      >我的</button>
      <button
        v-for="c in categories"
        :key="c.code"
        type="button"
        class="chip"
        :class="{ on: filter === c.code && !mineOnly }"
        @click="setFilter(c.code)"
      >{{ c.name }}</button>
    </div>

    <section v-if="auth.token" id="compose" class="panel compose">
      <div class="section-head">
        <h2>发帖</h2>
        <span class="tag plain">正文支持 Markdown 纯文本</span>
      </div>
      <div class="fields">
        <label class="field">
          <span>标题</span>
          <input class="input" v-model="title" placeholder="一句话说清主题" />
        </label>
        <label class="field">
          <span>内容域</span>
          <AppSelect v-model="category" :options="categoryOptions" aria-label="内容域" />
        </label>
        <label class="field wide">
          <span>正文</span>
          <textarea class="textarea" v-model="body" rows="5" placeholder="写点具体的：踩坑、对比、结论" />
        </label>
      </div>
      <div class="compose-foot">
        <button class="btn" :disabled="busy" @click="create">{{ busy ? '发布中…' : '发布' }}</button>
      </div>
    </section>
    <p v-else class="notice notice--info">登录后可发帖</p>

    <div class="post-list">
      <article v-for="p in visiblePosts" :key="p.id" class="panel post">
        <div class="ptop">
          <h3>
            <RouterLink :to="`/community/${p.id}`">{{ p.title }}</RouterLink>
          </h3>
          <span class="tag">{{ categoryName(p.categoryCode) }}</span>
        </div>
        <p class="meta">
          <span>{{ p.authorName || p.authorUsername }}</span>
          <i class="dot" aria-hidden="true">·</i>
          <span class="mono">{{ p.createdAt }}</span>
        </p>
        <p class="preview">{{ p.preview }}</p>
        <RouterLink class="more read" :to="`/community/${p.id}`">
          阅读全文
          <AppIcon name="arrow-right" :size="14" />
        </RouterLink>
      </article>
      <p v-if="loading" class="muted">加载中…</p>
      <p v-else-if="!visiblePosts.length && !error" class="empty">
        <template v-if="mineOnly">你还没有发过帖。</template>
        <template v-else-if="filter">该内容域暂无帖子。</template>
        <template v-else>暂无帖子。</template>
        <a v-if="auth.token" href="#compose" @click.prevent="focusCompose">去发布</a>
        <RouterLink v-else :to="{ path: '/login', query: { redirect: '/community' } }">登录后发帖</RouterLink>
        <template v-if="mineOnly || filter">
          ·
          <button class="linkish" type="button" @click="clearFilters">看全部</button>
        </template>
      </p>
    </div>
  </div>
</template>

<script setup lang="ts">
import { computed, nextTick, onMounted, ref, watch } from 'vue'
import { useRoute, useRouter } from 'vue-router'
import AppIcon from '../../components/AppIcon.vue'
import AppSelect from '../../components/AppSelect.vue'
import { fetchCategories, type Category } from '../../api/content'
import { http } from '../../api/http'
import { useAuthStore } from '../../stores/auth'

const auth = useAuthStore()
const route = useRoute()
const router = useRouter()
const posts = ref<any[]>([])
const categories = ref<Category[]>([])
const error = ref('')
const busy = ref(false)
const loading = ref(false)
const title = ref('')
const body = ref('')
const category = ref('')
const categoryOptions = computed(() => [
  { value: '', label: '综合 / 不限' },
  ...categories.value.map((c) => ({ value: c.code, label: c.name })),
])
const filter = ref(typeof route.query.category === 'string' ? route.query.category : '')
const mineOnly = ref(route.query.mine === '1' || route.query.mine === 'true')

const visiblePosts = computed(() => {
  if (!mineOnly.value || !auth.userId) return posts.value
  return posts.value.filter((p) => Number(p.userId) === Number(auth.userId))
})

function categoryName(code?: string) {
  if (!code) return '综合'
  return categories.value.find((c) => c.code === code)?.name || code
}

function syncQuery() {
  const query: Record<string, string> = {}
  if (filter.value) query.category = filter.value
  if (mineOnly.value) query.mine = '1'
  void router.replace({ query })
}

function setFilter(code: string) {
  filter.value = code
  mineOnly.value = false
  syncQuery()
  void load()
}

function clearFilters() {
  filter.value = ''
  mineOnly.value = false
  syncQuery()
  void load()
}

function toggleMine() {
  mineOnly.value = !mineOnly.value
  if (mineOnly.value) filter.value = ''
  syncQuery()
  void load()
}

async function load() {
  error.value = ''
  loading.value = true
  try {
    const { data } = await http.get('/community/posts', {
      params: { limit: mineOnly.value ? 50 : 30, category: filter.value || undefined },
    })
    posts.value = data || []
  } catch (e: any) {
    error.value = e?.message || '加载失败'
  } finally {
    loading.value = false
  }
}

async function create() {
  busy.value = true
  error.value = ''
  try {
    const { data } = await http.post('/community/posts', {
      title: title.value,
      body: body.value,
      categoryCode: category.value || undefined,
    })
    title.value = ''
    body.value = ''
    category.value = ''
    if (data?.id) {
      await router.push(`/community/${data.id}`)
      return
    }
    await load()
  } catch (e: any) {
    error.value = e?.message || '发帖失败'
  } finally {
    busy.value = false
  }
}

watch(
  () => [route.query.category, route.query.mine] as const,
  ([cat, mine]) => {
    const nextCat = typeof cat === 'string' ? cat : ''
    const nextMine = mine === '1' || mine === 'true'
    const changed = nextCat !== filter.value || nextMine !== mineOnly.value
    filter.value = nextCat
    mineOnly.value = nextMine
    if (changed) void load()
  },
)

function focusCompose() {
  if (!auth.token) return
  const el = document.getElementById('compose')
  if (!el) return
  el.scrollIntoView({ behavior: 'smooth', block: 'start' })
  const input = el.querySelector('input, textarea') as HTMLElement | null
  input?.focus()
}

onMounted(async () => {
  try {
    categories.value = await fetchCategories()
  } catch {
    /* ignore */
  }
  await load()
  if (route.hash === '#compose') {
    await nextTick()
    focusCompose()
  }
})
</script>

<style scoped>
.filters {
  display: flex;
  flex-wrap: wrap;
  gap: 8px;
  margin-bottom: 16px;
}
.chip {
  border: 1px solid var(--line);
  background: var(--panel);
  color: var(--ink2);
  border-radius: 999px;
  padding: 5px 12px;
  font-size: 12.5px;
  cursor: pointer;
  transition: border-color 160ms var(--ease), background 160ms var(--ease), color 160ms var(--ease);
}
.chip:hover { border-color: var(--link-hover-border); color: var(--ink); }
.chip.on {
  border-color: var(--solid-border);
  background: var(--solid-bg);
  color: var(--solid-ink);
}

.compose { padding: 18px 20px 20px; margin-bottom: 22px; }
.fields { display: grid; grid-template-columns: repeat(2, minmax(0, 1fr)); gap: 14px; }
.field > span { font-size: 12.5px; font-weight: 600; color: var(--ink2); }
.field.wide { grid-column: 1 / -1; }
.compose-foot { margin-top: 16px; }

.post-list { display: grid; gap: 12px; }
.post {
  padding: 16px 18px 15px;
  transition: border-color 180ms var(--ease), box-shadow 180ms var(--ease), transform 180ms var(--ease);
}
.post:hover { border-color: var(--link-hover-border); box-shadow: var(--glass-elev-2); transform: translateY(-2px); }
.ptop { display: flex; align-items: baseline; justify-content: space-between; gap: 12px; }
.ptop h3 { margin: 0; font-size: 15px; font-weight: 600; letter-spacing: -0.2px; }
.ptop h3 a { color: var(--ink); }
.ptop h3 a:hover { color: var(--brand-ink); }
.meta { margin: 5px 0 0; font-size: 11.5px; color: var(--faint); }
.meta .dot { margin: 0 5px; font-style: normal; }
.preview {
  margin: 9px 0 10px;
  font-size: 12.8px;
  line-height: 1.7;
  color: var(--muted);
  display: -webkit-box;
  -webkit-line-clamp: 2;
  -webkit-box-orient: vertical;
  overflow: hidden;
}
.read { font-size: 12.5px; }
.row { display: flex; align-items: center; justify-content: space-between; gap: 12px; }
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

@media (max-width: 900px) {
  .fields { grid-template-columns: minmax(0, 1fr); }
}
@media (max-width: 680px) {
  .compose { padding: 16px; }
  .ptop { flex-direction: column; align-items: flex-start; gap: 6px; }
}
</style>
