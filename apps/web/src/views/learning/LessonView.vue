<template>
  <div class="reader">
    <aside class="sidebar" :class="{ open: drawerOpen }">
      <RouterLink to="/learn">← 返回全部课程</RouterLink>
      <h2 style="margin-top:1rem">{{ lesson?.courseTitle || '课程目录' }}</h2>
      <div v-if="catalogError" class="err">{{ catalogError }} <button class="linkish" @click="reload">重试</button></div>
      <template v-else>
        <div v-for="ch in lesson?.catalog || []" :key="ch.id" style="margin-bottom:0.85rem">
          <div class="muted" style="font-size:0.8rem;margin:0.4rem 0.5rem">{{ ch.title }}</div>
          <RouterLink
            v-for="item in ch.lessons"
            :key="item.id"
            class="nav-item lesson-item"
            :class="{ current: item.current, done: item.completed }"
            :to="`/learn/${courseSlug}/${item.slug}`"
            @click="drawerOpen = false"
          >{{ item.title }}</RouterLink>
        </div>
      </template>
    </aside>

    <section class="reader-body">
      <button class="btn ghost drawer-toggle" type="button" @click="drawerOpen = !drawerOpen">目录</button>
      <div v-if="loading" class="muted">正文加载中…</div>
      <div v-else-if="error" class="err">{{ error }} <button class="btn ghost" @click="reload">重试</button></div>
      <template v-else-if="lesson">
        <p class="tag">课程标识 · {{ lesson.courseSlug }} · v{{ lesson.contentVersion }}</p>
        <h1>{{ lesson.title }}</h1>
        <p class="meta">{{ lesson.courseSummary }}</p>
        <p class="muted">
          参考资料：
          <a :href="lesson.sourceUrl" target="_blank" rel="noopener noreferrer" @click="warnExternal">官方 / 已核验来源</a>
          · {{ lesson.licenseInfo }}
        </p>

        <div class="prose">
          <template v-for="block in lesson.blocks" :key="block.id">
            <p v-if="block.blockType === 'PARAGRAPH'" style="white-space:pre-wrap">{{ block.bodyMd }}</p>
            <div v-else-if="block.blockType === 'TIP'" class="tip">
              <strong>{{ block.title || '提示' }}</strong>
              <div>{{ block.bodyMd }}</div>
            </div>
            <div v-else-if="block.blockType === 'CODE'" class="code-block">
              <header>
                <span>{{ block.language || 'code' }} · {{ block.title || '实例' }}</span>
                <button class="linkish" style="color:#cde" type="button" @click="copy(block.bodyMd || '')">复制</button>
              </header>
              <pre><code>{{ block.bodyMd }}</code></pre>
            </div>
            <div v-else-if="block.blockType === 'TABLE'" v-html="simpleTable(block.bodyMd || '')" />
            <p v-else-if="block.blockType === 'LINK'">
              <a :href="block.externalUrl" target="_blank" rel="noopener noreferrer" @click="warnExternal">{{ block.title || block.bodyMd }}</a>
              <span class="muted"> （将离开本站）</span>
            </p>
          </template>
        </div>

        <div v-if="lesson.relatedProblems?.length" style="margin-top:1.5rem">
          <h3 style="font-family:var(--font-serif)">关联题目</h3>
          <RouterLink
            v-for="p in lesson.relatedProblems"
            :key="p.id"
            class="btn ghost"
            :to="`/problems/${p.slug}`"
          >{{ p.title }}</RouterLink>
        </div>

        <div class="pager">
          <RouterLink
            v-if="lesson.prevLessonSlug"
            class="btn ghost"
            :to="`/learn/${courseSlug}/${lesson.prevLessonSlug}`"
          >上一节</RouterLink>
          <button class="btn" type="button" :disabled="completing || lesson.completed" @click="markDone">
            {{ lesson.completed ? '本节已完成' : (completing ? '保存中…' : '完成本节') }}
          </button>
          <RouterLink
            v-if="lesson.nextLessonSlug"
            class="btn"
            :to="`/learn/${courseSlug}/${lesson.nextLessonSlug}`"
          >下一节</RouterLink>
        </div>
      </template>
    </section>
  </div>
</template>

<script setup lang="ts">
import { computed, ref, watch } from 'vue'
import { useRoute } from 'vue-router'
import { completeLesson, fetchLesson, type LessonDetail } from '../../api/content'
import { useAuthStore } from '../../stores/auth'

const route = useRoute()
const auth = useAuthStore()
const lesson = ref<LessonDetail | null>(null)
const loading = ref(false)
const error = ref('')
const catalogError = ref('')
const completing = ref(false)
const drawerOpen = ref(false)

const courseSlug = computed(() => String(route.params.courseSlug))
const lessonSlug = computed(() => String(route.params.lessonSlug))

function warnExternal(e: Event) {
  if (!confirm('即将离开 CodePath，打开外部链接。是否继续？')) {
    e.preventDefault()
  }
}

function copy(text: string) {
  navigator.clipboard?.writeText(text)
}

function simpleTable(md: string) {
  // 极简 markdown 表格；正式环境应使用消毒后的渲染器
  const lines = md.trim().split('\n').filter((l) => l.includes('|'))
  if (lines.length < 2) return `<p>${md}</p>`
  const rows = lines.filter((l) => !/^\|\s*-+/.test(l))
  const html = rows.map((row, idx) => {
    const cells = row.split('|').filter(Boolean).map((c) => c.trim())
    const tag = idx === 0 ? 'th' : 'td'
    return `<tr>${cells.map((c) => `<${tag}>${c}</${tag}>`).join('')}</tr>`
  }).join('')
  return `<table style="width:100%;border-collapse:collapse;margin:1rem 0">${html}</table>`
}

async function reload() {
  loading.value = true
  error.value = ''
  catalogError.value = ''
  try {
    lesson.value = await fetchLesson(courseSlug.value, lessonSlug.value)
  } catch (e: any) {
    error.value = e?.message || '正文加载失败'
    catalogError.value = '目录加载失败'
  } finally {
    loading.value = false
  }
}

async function markDone() {
  if (!auth.token) {
    error.value = '请先登录后再标记完成'
    return
  }
  if (!lesson.value) return
  completing.value = true
  try {
    await completeLesson(lesson.value.id)
    await reload()
  } catch (e: any) {
    error.value = e?.message || '进度保存失败'
  } finally {
    completing.value = false
  }
}

watch(() => [courseSlug.value, lessonSlug.value], reload, { immediate: true })
</script>
