<template>
  <div class="page page--narrow">
    <RouterLink class="crumb" to="/community">
      <AppIcon name="arrow-left" :size="13" />
      返回社区
    </RouterLink>

    <div v-if="error" class="notice notice--err">{{ error }}</div>

    <article v-if="post" class="panel article">
      <span v-if="post.categoryCode" class="tag">{{ post.categoryCode }}</span>
      <h1>{{ post.title }}</h1>
      <p class="meta">
        <span>{{ post.authorName }}</span>
        <i class="dot" aria-hidden="true">·</i>
        <span class="mono">{{ post.createdAt }}</span>
      </p>
      <pre class="body">{{ post.bodyMd }}</pre>
    </article>

    <section v-if="post" class="panel comments">
      <div class="section-head">
        <h2>评论</h2>
        <span class="tag plain">{{ post.comments?.length || 0 }} 条</span>
      </div>

      <div v-if="post.comments?.length" class="cmt-list">
        <div v-for="c in post.comments || []" :key="c.id" class="cmt">
          <p class="cmt-top">
            <b>{{ c.authorName }}</b>
            <span class="mono">{{ c.createdAt }}</span>
          </p>
          <p class="cmt-body">{{ c.bodyMd }}</p>
        </div>
      </div>
      <p v-else class="empty">还没有评论。</p>

      <div v-if="auth.token" class="cmt-form">
        <textarea class="textarea" v-model="comment" rows="3" placeholder="写下评论…" />
        <div class="cmt-foot">
          <button class="btn" :disabled="busy" @click="send">{{ busy ? '发送中…' : '发送' }}</button>
        </div>
      </div>
      <p v-else class="notice notice--info">登录后可评论</p>
    </section>
  </div>
</template>

<script setup lang="ts">
import { onMounted, ref } from 'vue'
import AppIcon from '../../components/AppIcon.vue'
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
    if (!data) {
      error.value = '帖子不存在或已被删除'
      post.value = null
      return
    }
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
.crumb {
  display: inline-flex;
  align-items: center;
  gap: 4px;
  margin-bottom: 16px;
  font-size: 12.5px;
  color: var(--muted);
}
.crumb:hover { color: var(--ink); }

.article { padding: 26px 26px 22px; }
.article h1 {
  margin: 10px 0 8px;
  font-size: 27px;
  line-height: 1.28;
  letter-spacing: -0.9px;
  font-weight: 700;
}
.article .meta { margin: 0 0 18px; font-size: 11.5px; color: var(--faint); }
.article .meta .dot { margin: 0 5px; font-style: normal; }
.body {
  margin: 0;
  white-space: pre-wrap;
  font-family: var(--font-sans);
  font-size: 14px;
  line-height: 1.85;
  color: var(--ink2);
}

.comments { margin-top: 14px; padding: 20px 22px 22px; }
.cmt-list { display: grid; gap: 0; }
.cmt { padding: 12px 0; border-top: 1px solid var(--line-soft); }
.cmt-list .cmt:first-child { border-top: 0; padding-top: 4px; }
.cmt-top { margin: 0 0 4px; display: flex; align-items: baseline; gap: 10px; }
.cmt-top b { font-size: 12.8px; font-weight: 600; color: var(--ink); }
.cmt-top span { font-size: 11px; color: var(--faint); }
.cmt-body { margin: 0; font-size: 13.2px; line-height: 1.75; color: var(--ink2); }
.cmt-form { margin-top: 14px; }
.cmt-foot { display: flex; justify-content: flex-end; margin-top: 9px; }

@media (max-width: 680px) {
  .article { padding: 20px 18px; }
  .article h1 { font-size: 22px; }
  .comments { padding: 16px; }
}
</style>
