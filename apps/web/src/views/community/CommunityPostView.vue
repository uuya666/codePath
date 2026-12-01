<template>
  <div class="page page--narrow">
    <RouterLink
      class="crumb"
      :to="post?.categoryCode ? { path: '/community', query: { category: post.categoryCode } } : '/community'"
    >
      <AppIcon name="arrow-left" :size="13" />
      返回社区
    </RouterLink>

    <p v-if="loading" class="empty">帖子加载中…</p>
    <div v-else-if="notFound" class="panel not-found">
      <h1>帖子不存在</h1>
      <p class="sub">可能已被删除，或链接无效。</p>
      <RouterLink class="btn ghost" to="/community">返回社区</RouterLink>
    </div>
    <div v-else-if="error" class="notice notice--err">
      <div class="row">
        <span>{{ error }}</span>
        <button class="btn ghost sm" @click="load">重试</button>
      </div>
    </div>

    <template v-else-if="post">
      <article class="panel article">
        <div class="atop">
          <span class="tag">{{ categoryLabel }}</span>
          <div class="atop-actions">
            <button class="btn ghost sm" type="button" @click="copyLink">
              {{ linkCopied ? '已复制链接' : '复制本页链接' }}
            </button>
            <button
              v-if="isOwner"
              class="btn ghost sm"
              type="button"
              :disabled="deleting"
              @click="remove"
            >{{ deleting ? '删除中…' : '删除帖子' }}</button>
          </div>
        </div>
        <h1>{{ post.title }}</h1>
        <p class="meta">
          <span>{{ post.authorName }}</span>
          <i class="dot" aria-hidden="true">·</i>
          <span class="mono">{{ post.createdAt }}</span>
        </p>
        <pre class="body">{{ post.bodyMd }}</pre>
      </article>

      <section class="panel comments">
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
        <p v-else class="empty">
          还没有评论。
          <button
            v-if="auth.token"
            class="linkish"
            type="button"
            @click="focusComment"
          >写下第一条</button>
          <RouterLink
            v-else
            :to="{ path: '/login', query: { redirect: route.fullPath } }"
          >登录后评论</RouterLink>
        </p>

        <div v-if="auth.token" id="comment" class="cmt-form">
          <textarea class="textarea" v-model="comment" rows="3" placeholder="写下评论…" />
          <div class="cmt-foot">
            <button class="btn" :disabled="busy" @click="send">{{ busy ? '发送中…' : '发送' }}</button>
          </div>
        </div>
        <p v-else class="notice notice--info">
          <RouterLink :to="{ path: '/login', query: { redirect: route.fullPath } }">登录</RouterLink>
          后可评论
        </p>
      </section>
    </template>
  </div>
</template>

<script setup lang="ts">
import { computed, nextTick, onMounted, ref } from 'vue'
import AppIcon from '../../components/AppIcon.vue'
import { useRoute, useRouter } from 'vue-router'
import { fetchCategories, type Category } from '../../api/content'
import { http } from '../../api/http'
import { useAuthStore } from '../../stores/auth'

const route = useRoute()
const router = useRouter()
const auth = useAuthStore()
const post = ref<any>(null)
const categories = ref<Category[]>([])
const error = ref('')
const notFound = ref(false)
const loading = ref(false)
const comment = ref('')
const busy = ref(false)
const deleting = ref(false)
const linkCopied = ref(false)

const isOwner = computed(
  () => !!auth.token && !!post.value?.userId && Number(post.value.userId) === Number(auth.userId),
)

const categoryLabel = computed(() => {
  const code = post.value?.categoryCode
  if (!code) return '综合'
  return categories.value.find((c) => c.code === code)?.name || code
})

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
  error.value = ''
  notFound.value = false
  loading.value = true
  try {
    const { data } = await http.get(`/community/posts/${route.params.id}`)
    if (!data) {
      notFound.value = true
      post.value = null
      return
    }
    post.value = data
    if (data?.title) document.title = `${data.title} · CodePath`
  } catch (e: any) {
    const status = e?.response?.status ?? e?.status
    if (status === 404) {
      notFound.value = true
      post.value = null
    } else {
      error.value = e?.message || '加载失败'
    }
  } finally {
    loading.value = false
  }
}

function focusComment() {
  if (!auth.token) return
  const el = document.getElementById('comment')
  if (!el) return
  el.scrollIntoView({ behavior: 'smooth', block: 'center' })
  const input = el.querySelector('textarea') as HTMLTextAreaElement | null
  input?.focus()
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

async function remove() {
  if (!window.confirm('确定删除这篇帖子？删除后列表中不再显示。')) return
  deleting.value = true
  error.value = ''
  try {
    await http.delete(`/community/posts/${route.params.id}`)
    await router.replace('/community')
  } catch (e: any) {
    error.value = e?.message || '删除失败'
  } finally {
    deleting.value = false
  }
}

onMounted(async () => {
  try {
    categories.value = await fetchCategories()
  } catch {
    /* ignore */
  }
  await load()
  if (route.hash === '#comment') {
    await nextTick()
    focusComment()
  }
})
</script>

<style scoped>
.atop-actions { display: flex; gap: 8px; flex-wrap: wrap; margin-left: auto; }
.crumb {
  display: inline-flex;
  align-items: center;
  gap: 4px;
  margin-bottom: 16px;
  font-size: 12.5px;
  color: var(--muted);
}
.crumb:hover { color: var(--ink); }

.not-found {
  padding: 28px 24px;
  text-align: center;
}
.not-found h1 {
  margin: 0 0 8px;
  font-size: 22px;
  letter-spacing: -0.4px;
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

.article { padding: 26px 26px 22px; }
.atop {
  display: flex;
  align-items: center;
  justify-content: space-between;
  gap: 12px;
  flex-wrap: wrap;
  min-height: 28px;
}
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

@media (max-width: 680px) {
  .article { padding: 20px 18px; }
  .article h1 { font-size: 22px; }
  .comments { padding: 16px; }
}
</style>
