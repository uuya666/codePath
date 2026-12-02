<template>
  <div class="page page--narrow">
    <header class="page-head">
      <div>
        <h1>站内搜索</h1>
        <p class="sub">搜索课程、章节与题目 · 支持关键词，启用 ES 时叠加语义召回</p>
      </div>
    </header>

    <form class="searchbar" role="search" @submit.prevent="load">
      <AppIcon class="search-ico" name="search" :size="16" />
      <input
        ref="searchInput"
        v-model="q"
        type="search"
        autocomplete="off"
        placeholder="如：面向对象、两数之和、Maven…"
        aria-label="站内搜索"
      />
      <button class="btn" type="submit">搜索</button>
    </form>

    <div v-if="recent.length && !q.trim()" class="recent">
      <span class="recent-label">最近搜索</span>
      <button
        v-for="item in recent"
        :key="item"
        type="button"
        class="chip"
        @click="pickRecent(item)"
      >{{ item }}</button>
      <button type="button" class="linkish" @click="clearRecent">清空</button>
    </div>

    <div v-if="error" class="notice notice--err">
      <div class="row">
        <span>{{ error }}</span>
        <button class="btn ghost sm" type="button" @click="load">重试</button>
      </div>
    </div>
    <p v-if="loading" class="muted">搜索中…</p>
    <p v-else-if="!q.trim() && !result" class="empty idle">
      输入关键词开始搜索。也可直接去
      <RouterLink to="/learn">学习站</RouterLink>
      /
      <RouterLink to="/problems">题库</RouterLink>
      /
      <RouterLink to="/practice">练习沙箱</RouterLink>
      /
      <RouterLink to="/community">社区</RouterLink>
      。
    </p>

    <template v-if="result && !loading">
      <p v-if="result.backend" class="muted" style="margin:0 0 12px;font-size:12px">
        搜索后端：{{ backendLabel(result.backend) }}
      </p>
      <section v-if="result.courses?.length" class="group">
        <div class="section-head">
          <h2>课程</h2>
          <span class="tag plain">{{ result.courses.length }} 条</span>
        </div>
        <div class="rows">
          <RouterLink
            v-for="c in result.courses"
            :key="c.courseSlug"
            class="hit panel"
            :to="c.path || '/learn'"
          >
            <div class="hit-top">
              <strong>{{ c.title }}</strong>
              <span class="tag">{{ c.categoryName || '课程' }}</span>
            </div>
            <p>{{ c.summary }}</p>
            <AppIcon class="arr" name="arrow-right" :size="14" />
          </RouterLink>
        </div>
      </section>

      <section v-if="result.lessons?.length" class="group">
        <div class="section-head">
          <h2>章节</h2>
          <span class="tag plain">{{ result.lessons.length }} 条</span>
        </div>
        <div class="rows">
          <RouterLink v-for="l in result.lessons" :key="l.path" class="hit panel" :to="l.path">
            <div class="hit-top">
              <strong>{{ l.title }}</strong>
              <span class="tag">章节</span>
            </div>
            <p>{{ l.summary }}</p>
            <AppIcon class="arr" name="arrow-right" :size="14" />
          </RouterLink>
        </div>
      </section>

      <section v-if="result.knowledgePoints?.length" class="group">
        <div class="section-head">
          <h2>知识点</h2>
          <span class="tag plain">{{ result.knowledgePoints.length }} 条</span>
        </div>
        <div class="rows">
          <RouterLink
            v-for="k in result.knowledgePoints"
            :key="k.knowledgeCode || k.path"
            class="hit panel"
            :to="k.path || `/knowledge/${encodeURIComponent(k.knowledgeCode)}`"
          >
            <div class="hit-top">
              <strong>{{ k.title }}</strong>
              <span class="tag">知识点</span>
            </div>
            <p>{{ k.summary || k.knowledgeCode }}</p>
            <AppIcon class="arr" name="arrow-right" :size="14" />
          </RouterLink>
        </div>
      </section>

      <section v-if="result.problems?.length" class="group">
        <div class="section-head">
          <h2>题目</h2>
          <span class="tag plain">{{ result.problems.length }} 条</span>
        </div>
        <div class="rows">
          <RouterLink v-for="p in result.problems" :key="p.problemSlug" class="hit panel" :to="p.path">
            <div class="hit-top">
              <strong>{{ p.title }}</strong>
              <span class="tag">题目</span>
            </div>
            <p>{{ p.summary }}</p>
            <AppIcon class="arr" name="arrow-right" :size="14" />
          </RouterLink>
        </div>
      </section>

      <p
        v-if="q.trim() && !result.courses?.length && !result.lessons?.length && !result.problems?.length && !result.knowledgePoints?.length"
        class="empty"
      >
        无匹配结果。换个词，或去
        <RouterLink to="/learn">学习站</RouterLink>
        /
        <RouterLink to="/problems">题库</RouterLink>
        /
        <RouterLink to="/camps">项目集训营</RouterLink>
        /
        <RouterLink to="/practice">练习沙箱</RouterLink>
        。
      </p>
    </template>
  </div>
</template>

<script setup lang="ts">
import { nextTick, onMounted, ref, watch } from 'vue'
import { useRoute, useRouter } from 'vue-router'
import AppIcon from '../../components/AppIcon.vue'
import { http } from '../../api/http'

const RECENT_KEY = 'codepath.search.recent'
const route = useRoute()
const router = useRouter()
const q = ref(String(route.query.q || ''))
const result = ref<any>(null)
const error = ref('')
const loading = ref(false)
const recent = ref<string[]>(loadRecent())
const searchInput = ref<HTMLInputElement | null>(null)

function loadRecent(): string[] {
  try {
    const raw = localStorage.getItem(RECENT_KEY)
    const list = raw ? JSON.parse(raw) : []
    return Array.isArray(list) ? list.filter((x) => typeof x === 'string').slice(0, 8) : []
  } catch {
    return []
  }
}

function pushRecent(term: string) {
  const next = [term, ...recent.value.filter((x) => x !== term)].slice(0, 8)
  recent.value = next
  try {
    localStorage.setItem(RECENT_KEY, JSON.stringify(next))
  } catch {
    /* ignore */
  }
}

function clearRecent() {
  recent.value = []
  try {
    localStorage.removeItem(RECENT_KEY)
  } catch {
    /* ignore */
  }
}

function pickRecent(term: string) {
  q.value = term
  void load()
}

function backendLabel(b: string) {
  if (b === 'elasticsearch-hybrid') return 'Elasticsearch（关键词 + knn）'
  if (b === 'elasticsearch') return 'Elasticsearch'
  if (b === 'like') return 'MySQL LIKE'
  if (b === 'none') return '未查询'
  return b
}

async function load() {
  error.value = ''
  const query = q.value.trim()
  router.replace({ query: query ? { q: query } : {} })
  if (!query) {
    result.value = null
    return
  }
  loading.value = true
  try {
    const { data } = await http.get('/search', { params: { q: query, limit: 20 } })
    result.value = data
    pushRecent(query)
  } catch (e: any) {
    error.value = e?.message || '搜索失败'
    result.value = null
  } finally {
    loading.value = false
  }
}

watch(() => route.query.q, (v) => {
  q.value = String(v || '')
  load()
})

onMounted(async () => {
  await load()
  await nextTick()
  searchInput.value?.focus()
  if (q.value) searchInput.value?.select()
})
</script>

<style scoped>
.searchbar {
  display: flex;
  align-items: center;
  gap: 10px;
  height: 48px;
  padding: 0 8px 0 15px;
  margin-bottom: 26px;
  border: 1px solid var(--line);
  border-radius: 12px;
  background: var(--panel);
  box-shadow: 0 1px 2px rgba(16, 20, 30, 0.04), 0 12px 28px -22px rgba(16, 20, 30, 0.3);
  transition: border-color 180ms var(--ease), box-shadow 180ms var(--ease);
}
.searchbar .search-ico { color: var(--faint); }
.searchbar:focus-within {
  border-color: var(--focus-border);
  box-shadow: 0 0 0 4px var(--focus-ring), 0 14px 30px -22px rgba(16, 20, 30, 0.32);
}
.searchbar input {
  flex: 1;
  min-width: 0;
  border: 0;
  outline: none;
  background: none;
  font-size: 14px;
  color: var(--ink);
}
.searchbar input::placeholder { color: var(--faint); }
.searchbar .btn { --btn-h: 34px; }

.recent {
  display: flex;
  flex-wrap: wrap;
  align-items: center;
  gap: 8px;
  margin: -10px 0 18px;
}
.recent-label {
  font-size: 12px;
  color: var(--muted);
}
.chip {
  border: 1px solid var(--line);
  background: var(--panel);
  color: var(--ink2);
  border-radius: 999px;
  padding: 4px 11px;
  font-size: 12.5px;
  cursor: pointer;
}
.chip:hover { border-color: var(--link-hover-border, var(--line)); color: var(--ink); }
.linkish {
  border: 0;
  background: none;
  color: var(--muted);
  font-size: 12px;
  cursor: pointer;
  text-decoration: underline;
  text-underline-offset: 2px;
}

.group { margin-top: 30px; }
.group:first-of-type { margin-top: 0; }

.hit {
  position: relative;
  display: block;
  padding: 14px 16px;
  text-decoration: none;
  color: inherit;
  transition: transform 180ms var(--ease), box-shadow 180ms var(--ease), border-color 180ms var(--ease);
}
.hit:hover {
  border-color: var(--link-hover-border);
  transform: translateY(-2px);
  box-shadow: var(--glass-elev-2);
  color: inherit;
}
.hit-top { display: flex; align-items: center; gap: 10px; flex-wrap: wrap; }
.hit-top strong {
  font-size: 14px;
  font-weight: 600;
  letter-spacing: -0.15px;
  color: var(--ink);
}
.hit p {
  margin: 4px 0 0;
  padding-right: 24px;
  font-size: 12.8px;
  line-height: 1.66;
  color: var(--muted);
  display: -webkit-box;
  -webkit-line-clamp: 2;
  -webkit-box-orient: vertical;
  overflow: hidden;
}
.arr {
  position: absolute;
  right: 16px;
  top: 50%;
  transform: translateY(-50%);
  color: var(--faint);
  transition: color 180ms var(--ease), transform 180ms var(--ease);
}
.hit:hover .arr { color: var(--ink); transform: translate(2px, -50%); }

@media (max-width: 680px) {
  .searchbar { height: 44px; padding-left: 12px; }
  .searchbar .btn { --btn-h: 32px; padding: 0 12px; }
}
</style>
