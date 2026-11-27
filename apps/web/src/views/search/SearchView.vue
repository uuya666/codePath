<template>
  <div class="content-area" style="max-width:860px;margin:0 auto">
    <h1>站内检索</h1>
    <p class="muted">搜索课程、章节与题目</p>
    <div class="toolbar">
      <input class="input" v-model="q" placeholder="如：面向对象、两数之和、Maven…" @keyup.enter="load" />
      <button class="btn" type="button" @click="load">搜索</button>
    </div>
    <p v-if="error" class="err">{{ error }}</p>
    <template v-if="result">
      <section v-if="result.courses?.length">
        <h2>课程</h2>
        <RouterLink v-for="c in result.courses" :key="c.courseSlug" class="panel hit" :to="c.path || '/learn'">
          <strong>{{ c.title }}</strong>
          <span class="muted">{{ c.categoryName }} · {{ c.summary }}</span>
        </RouterLink>
      </section>
      <section v-if="result.lessons?.length">
        <h2>章节</h2>
        <RouterLink v-for="l in result.lessons" :key="l.path" class="panel hit" :to="l.path">
          <strong>{{ l.title }}</strong>
          <span class="muted">{{ l.summary }}</span>
        </RouterLink>
      </section>
      <section v-if="result.problems?.length">
        <h2>题目</h2>
        <RouterLink v-for="p in result.problems" :key="p.problemSlug" class="panel hit" :to="p.path">
          <strong>{{ p.title }}</strong>
          <span class="muted">{{ p.summary }}</span>
        </RouterLink>
      </section>
      <p v-if="!result.courses?.length && !result.lessons?.length && !result.problems?.length" class="muted">
        无匹配结果
      </p>
    </template>
  </div>
</template>

<script setup lang="ts">
import { onMounted, ref, watch } from 'vue'
import { useRoute, useRouter } from 'vue-router'
import { http } from '../../api/http'

const route = useRoute()
const router = useRouter()
const q = ref(String(route.query.q || ''))
const result = ref<any>(null)
const error = ref('')

async function load() {
  error.value = ''
  const query = q.value.trim()
  router.replace({ query: query ? { q: query } : {} })
  if (!query) {
    result.value = { courses: [], lessons: [], problems: [] }
    return
  }
  try {
    const { data } = await http.get('/search', { params: { q: query, limit: 12 } })
    result.value = data
  } catch (e: any) {
    error.value = e?.message || '搜索失败'
  }
}

watch(() => route.query.q, (v) => {
  q.value = String(v || '')
  load()
})

onMounted(load)
</script>

<style scoped>
h1 { margin: 0 0 0.25rem; font-size: 1.45rem; letter-spacing: -0.02em; }
.hit {
  display: grid;
  gap: 0.25rem;
  padding: 0.9rem 1rem;
  margin: 0.5rem 0;
  text-decoration: none;
  color: inherit;
  transition: box-shadow 140ms ease;
}
.hit:hover { box-shadow: var(--shadow-md); text-decoration: none; color: inherit; }
h2 { font-size: 1.05rem; margin: 1.25rem 0 0.35rem; font-weight: 700; }
</style>
