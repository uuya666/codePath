<template>
  <div class="page page--narrow">
    <header class="page-head">
      <div>
        <h1>{{ data?.knowledgeName || code }}</h1>
        <p class="sub">
          <span>{{ code }}</span>
          <template v-if="data?.categoryCode"> · {{ data.categoryCode }}</template>
        </p>
        <p v-if="data?.description" class="sub">{{ data.description }}</p>
      </div>
      <div class="page-actions">
        <RouterLink class="btn ghost" to="/practice">练习沙箱</RouterLink>
        <RouterLink class="btn ghost" to="/mistakes">错题本</RouterLink>
        <RouterLink class="btn ghost" to="/learn">去学习站</RouterLink>
        <button class="btn ghost" type="button" @click="copyLink">
          {{ linkCopied ? '已复制链接' : '复制本页链接' }}
        </button>
      </div>
    </header>

    <p v-if="loading" class="empty">知识点加载中…</p>
    <div v-else-if="notFound" class="panel not-found">
      <h2>未找到该知识点</h2>
      <p class="sub">编码 <span>{{ code }}</span> 可能无效，或尚未入库。</p>
      <RouterLink class="btn ghost" to="/learn">去学习站</RouterLink>
    </div>
    <div v-else-if="error" class="notice notice--err">
      <div class="row">
        <span>{{ error }}</span>
        <button class="btn ghost sm" @click="load">重试</button>
      </div>
    </div>

    <template v-else-if="data">
      <section class="block">
        <div class="section-head">
          <h2>关联章节</h2>
          <span class="tag plain">{{ data.lessons?.length || 0 }} 条</span>
        </div>
        <p v-if="!data.lessons?.length" class="empty">
          暂无已发布章节。去
          <RouterLink to="/learn">学习站</RouterLink>
          看看。
        </p>
        <div v-else class="chips">
          <RouterLink
            v-for="l in data.lessons || []"
            :key="`${l.courseSlug}/${l.lessonSlug}`"
            class="chip panel"
            :to="`/learn/${l.courseSlug}/${l.lessonSlug}`"
          >
            <b>{{ l.lessonTitle }}</b>
            <span>{{ l.courseSlug }}</span>
          </RouterLink>
        </div>
      </section>

      <section class="block">
        <div class="section-head">
          <h2>关联题目</h2>
          <span class="tag plain">{{ data.problems?.length || 0 }} 条</span>
        </div>
        <p v-if="!data.problems?.length" class="empty">
          暂无已发布题目。可先
          <RouterLink to="/practice">练习沙箱</RouterLink>
          或
          <RouterLink to="/problems">题库</RouterLink>
          。
        </p>
        <div v-else class="chips">
          <RouterLink
            v-for="p in data.problems || []"
            :key="p.id"
            class="chip panel"
            :to="`/problems/${p.slug}`"
          >
            <b>{{ p.title }}</b>
            <span>{{ p.difficulty }}</span>
          </RouterLink>
        </div>
      </section>
    </template>
  </div>
</template>

<script setup lang="ts">
import { computed, ref, watch } from 'vue'
import { useRoute } from 'vue-router'
import { http } from '../../api/http'

const route = useRoute()
const code = computed(() => String(route.params.code || ''))
const data = ref<any>(null)
const loading = ref(false)
const error = ref('')
const notFound = ref(false)
const linkCopied = ref(false)

async function copyLink() {
  try {
    await navigator.clipboard.writeText(window.location.href)
    linkCopied.value = true
    window.setTimeout(() => {
      linkCopied.value = false
    }, 1600)
  } catch {
    error.value = '复制链接失败'
  }
}

async function load() {
  if (!code.value) return
  loading.value = true
  error.value = ''
  notFound.value = false
  try {
    const { data: d } = await http.get(`/knowledge-points/${encodeURIComponent(code.value)}/related`)
    if (!d) {
      notFound.value = true
      data.value = null
      return
    }
    data.value = d
    const name = d?.knowledgeName || code.value
    if (name) document.title = `${name} · CodePath`
  } catch (e: any) {
    const status = e?.response?.status ?? e?.status
    if (status === 404) {
      notFound.value = true
      data.value = null
    } else {
      error.value = e?.message || '加载失败'
    }
  } finally {
    loading.value = false
  }
}

watch(code, load, { immediate: true })
</script>

<style scoped>
.not-found {
  padding: 28px 24px;
  text-align: center;
}
.not-found h2 {
  margin: 0 0 8px;
  font-size: 20px;
  letter-spacing: -0.3px;
}
.not-found .sub {
  margin: 0 0 18px;
  font-size: 13.5px;
  color: var(--muted);
}
.notice .row {
  display: flex;
  align-items: center;
  justify-content: space-between;
  gap: 12px;
  flex-wrap: wrap;
}
.block { margin-top: 30px; }
.block:first-of-type { margin-top: 0; }
.chips { display: grid; grid-template-columns: repeat(2, minmax(0, 1fr)); gap: 10px; }
.chip {
  display: grid;
  gap: 2px;
  padding: 12px 14px;
  text-decoration: none;
  color: inherit;
  transition: transform 180ms var(--ease), box-shadow 180ms var(--ease), border-color 180ms var(--ease);
}
.chip:hover {
  border-color: var(--link-hover-border);
  transform: translateY(-2px);
  box-shadow: var(--shadow-md);
  color: inherit;
}
.chip b {
  font-size: 13.5px;
  font-weight: 600;
  letter-spacing: -0.15px;
  color: var(--ink);
  overflow: hidden;
  text-overflow: ellipsis;
  white-space: nowrap;
}
.chip span { font-size: 11.5px; color: var(--muted); }

@media (max-width: 680px) {
  .chips { grid-template-columns: minmax(0, 1fr); }
}
</style>
