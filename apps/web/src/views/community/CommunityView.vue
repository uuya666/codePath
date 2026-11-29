<template>
  <div class="page page--narrow">
    <header class="page-head">
      <div>
        <span class="eyebrow"><i class="pip" aria-hidden="true" />社区 · 讨论</span>
        <h1>社区</h1>
        <p class="sub">分享学习笔记与刷题心得（首版骨架，无排行榜）</p>
      </div>
      <div class="page-actions">
        <span class="tag">{{ posts.length }} 篇帖子</span>
      </div>
    </header>

    <div v-if="error" class="notice notice--err">{{ error }}</div>

    <section v-if="auth.token" class="panel compose">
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
          <span>内容域 code（可选）</span>
          <input class="input" v-model="category" placeholder="如 backend" />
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

    <div class="post-list">
      <article v-for="p in posts" :key="p.id" class="panel post">
        <div class="ptop">
          <h3>
            <RouterLink :to="`/community/${p.id}`">{{ p.title }}</RouterLink>
          </h3>
          <span class="tag">{{ p.categoryCode || '综合' }}</span>
        </div>
        <p class="meta">
          <span>{{ p.authorName || p.authorUsername }}</span>
          <i class="dot" aria-hidden="true">·</i>
          <span class="mono">{{ p.createdAt }}</span>
        </p>
        <p class="preview">{{ p.preview }}</p>
        <RouterLink class="more read" :to="`/community/${p.id}`">阅读全文 →</RouterLink>
      </article>
      <p v-if="loading" class="muted">加载中…</p>
      <p v-else-if="!posts.length && !error" class="empty">暂无帖子，发布第一条。</p>
    </div>
  </div>
</template>

<script setup lang="ts">
import { onMounted, ref } from 'vue'
import { http } from '../../api/http'
import { useAuthStore } from '../../stores/auth'

const auth = useAuthStore()
const posts = ref<any[]>([])
const error = ref('')
const busy = ref(false)
const loading = ref(false)
const title = ref('')
const body = ref('')
const category = ref('')

async function load() {
  error.value = ''
  loading.value = true
  try {
    const { data } = await http.get('/community/posts', { params: { limit: 30 } })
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
    await http.post('/community/posts', {
      title: title.value,
      body: body.value,
      categoryCode: category.value || undefined,
    })
    title.value = ''
    body.value = ''
    category.value = ''
    await load()
  } catch (e: any) {
    error.value = e?.message || '发帖失败'
  } finally {
    busy.value = false
  }
}

onMounted(load)
</script>

<style scoped>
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
.post:hover { border-color: var(--link-hover-border); box-shadow: var(--shadow-md); transform: translateY(-2px); }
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

@media (max-width: 900px) {
  .fields { grid-template-columns: minmax(0, 1fr); }
}
@media (max-width: 680px) {
  .compose { padding: 16px; }
  .ptop { flex-direction: column; align-items: flex-start; gap: 6px; }
}
</style>
