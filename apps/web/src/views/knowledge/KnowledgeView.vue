<template>
  <div class="content-area" style="max-width:860px;margin:0 auto">
    <h1 style="font-family:var(--font-serif)">知识点 · {{ code }}</h1>
    <p v-if="loading" class="muted">加载中…</p>
    <p v-else-if="error" class="err">{{ error }} <button class="btn ghost" @click="load">重试</button></p>
    <template v-else-if="data">
      <p class="muted">{{ data.knowledgeName }}（{{ data.knowledgeCode }}）</p>
      <h2>关联章节</h2>
      <div v-if="!data.lessons?.length" class="muted">暂无已发布章节</div>
      <RouterLink
        v-for="l in data.lessons || []"
        :key="`${l.courseSlug}/${l.lessonSlug}`"
        class="btn ghost"
        style="margin:0.25rem 0.35rem 0.25rem 0"
        :to="`/learn/${l.courseSlug}/${l.lessonSlug}`"
      >{{ l.lessonTitle }}</RouterLink>
      <h2>关联题目</h2>
      <div v-if="!data.problems?.length" class="muted">暂无已发布题目</div>
      <RouterLink
        v-for="p in data.problems || []"
        :key="p.id"
        class="btn ghost"
        style="margin:0.25rem 0.35rem 0.25rem 0"
        :to="`/problems/${p.slug}`"
      >{{ p.title }} · {{ p.difficulty }}</RouterLink>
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

async function load() {
  if (!code.value) return
  loading.value = true
  error.value = ''
  try {
    const { data: d } = await http.get(`/knowledge-points/${encodeURIComponent(code.value)}/related`)
    data.value = d
  } catch (e: any) {
    error.value = e?.message || '加载失败'
  } finally {
    loading.value = false
  }
}

watch(code, load, { immediate: true })
</script>

<style scoped>
h2 { font-family: var(--font-serif); font-size: 1.15rem; margin: 1.25rem 0 0.5rem; }
</style>
