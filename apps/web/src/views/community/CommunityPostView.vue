<template>
  <div class="content-area" style="max-width:860px;margin:0 auto">
    <p><RouterLink to="/community">← 返回社区</RouterLink></p>
    <p v-if="error" class="err">{{ error }}</p>
    <article v-if="post" class="panel">
      <h1 style="font-family:var(--font-serif);margin-top:0">{{ post.title }}</h1>
      <p class="muted">{{ post.authorName }} · {{ post.categoryCode || '综合' }} · {{ post.createdAt }}</p>
      <pre class="body">{{ post.bodyMd }}</pre>
    </article>
    <section v-if="post" class="panel" style="margin-top:1rem">
      <h3>评论</h3>
      <div v-for="c in post.comments || []" :key="c.id" class="cmt">
        <strong>{{ c.authorName }}</strong>
        <span class="muted"> · {{ c.createdAt }}</span>
        <p>{{ c.bodyMd }}</p>
      </div>
      <div v-if="auth.token">
        <textarea class="input" v-model="comment" rows="3" placeholder="写下评论"></textarea>
        <button class="btn" :disabled="busy" @click="send">发送</button>
      </div>
      <p v-else class="muted">登录后可评论</p>
    </section>
  </div>
</template>

<script setup lang="ts">
import { onMounted, ref } from 'vue'
import { useRoute } from 'vue-router'
import { http } from '../../api/http'
import { useAuthStore } from '../../stores/auth'

const route = useRoute()
const auth = useAuthStore()
const post = ref<any>(null)
const error = ref('')
const comment = ref('')
const busy = ref(false)

async function load() {
  error.value = ''
  try {
    const { data } = await http.get(`/community/posts/${route.params.id}`)
    post.value = data
  } catch (e: any) {
    error.value = e?.message || '加载失败'
  }
}

async function send() {
  busy.value = true
  try {
    await http.post(`/community/posts/${route.params.id}/comments`, { body: comment.value })
    comment.value = ''
    await load()
  } catch (e: any) {
    error.value = e?.message || '评论失败'
  } finally {
    busy.value = false
  }
}

onMounted(load)
</script>

<style scoped>
.body { white-space: pre-wrap; font-family: inherit; }
.cmt { border-top: 1px solid #e5e7eb; padding: 0.75rem 0; }
.input { display: block; width: 100%; margin: 0.5rem 0; }
</style>
