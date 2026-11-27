<template>
  <div class="content-area" style="max-width:860px;margin:0 auto">
    <h1 style="font-family:var(--font-serif)">社区</h1>
    <p class="muted">分享学习笔记与刷题心得（首版骨架，无排行榜）</p>
    <p v-if="error" class="err">{{ error }}</p>

    <section v-if="auth.token" class="panel" style="margin-bottom:1rem">
      <h3 style="margin-top:0">发帖</h3>
      <input class="input" v-model="title" placeholder="标题" />
      <textarea class="input" v-model="body" rows="5" placeholder="正文（Markdown 纯文本）"></textarea>
      <input class="input" v-model="category" placeholder="内容域 code，如 backend（可选）" />
      <button class="btn" :disabled="busy" @click="create">发布</button>
    </section>

    <div v-for="p in posts" :key="p.id" class="panel" style="padding:1rem;margin:0.75rem 0">
      <h3 style="margin:0 0 0.35rem">
        <RouterLink :to="`/community/${p.id}`">{{ p.title }}</RouterLink>
      </h3>
      <p class="muted">{{ p.authorName || p.authorUsername }} · {{ p.categoryCode || '综合' }} · {{ p.createdAt }}</p>
      <p>{{ p.preview }}</p>
    </div>
    <p v-if="!posts.length && !error" class="muted">暂无帖子</p>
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
const title = ref('')
const body = ref('')
const category = ref('')

async function load() {
  error.value = ''
  try {
    const { data } = await http.get('/community/posts', { params: { limit: 30 } })
    posts.value = data || []
  } catch (e: any) {
    error.value = e?.message || '加载失败'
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
.input { display: block; width: 100%; margin: 0.4rem 0 0.75rem; }
</style>
