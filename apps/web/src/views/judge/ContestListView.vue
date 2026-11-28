<template>
  <div class="page page--narrow">
    <header class="page-head">
      <div>
        <span class="eyebrow"><i class="pip" aria-hidden="true" />判题 · 比赛</span>
        <h1>比赛</h1>
        <p class="sub">报名后在赛时内提交挂载题目，榜单按得分与罚时排序</p>
      </div>
    </header>
    <p v-if="error" class="notice notice--err">{{ error }}</p>
    <p v-if="loading" class="muted">比赛加载中…</p>
    <p v-else-if="!list.length" class="muted">暂无公开比赛</p>
    <div class="stack">
      <article v-for="c in list" :key="c.id" class="panel">
        <div class="row">
          <div>
            <h2 style="margin:0 0 6px;font-size:1.1rem">
              <RouterLink :to="`/contests/${c.slug}`">{{ c.title }}</RouterLink>
            </h2>
            <p class="muted mono" style="margin:0">{{ c.slug }} · {{ c.status }} · {{ c.problemCount }} 题 · {{ c.registrationCount }} 人报名</p>
          </div>
          <RouterLink class="btn ghost" :to="`/contests/${c.slug}`">进入</RouterLink>
        </div>
        <p class="muted" style="margin:10px 0 0;font-size:12.5px">
          {{ fmt(c.startAt) }} → {{ fmt(c.endAt) }}
        </p>
      </article>
    </div>
  </div>
</template>

<script setup lang="ts">
import { onMounted, ref } from 'vue'
import { http } from '../../api/http'

const list = ref<any[]>([])
const loading = ref(true)
const error = ref('')

function fmt(v: string) {
  if (!v) return '-'
  return String(v).replace('T', ' ').slice(0, 16)
}

onMounted(async () => {
  try {
    const { data } = await http.get('/contests')
    list.value = data || []
  } catch (e: any) {
    error.value = e?.message || '加载失败'
  } finally {
    loading.value = false
  }
})
</script>

<style scoped>
.stack { display: grid; gap: 12px; }
.row { display: flex; align-items: center; justify-content: space-between; gap: 12px; flex-wrap: wrap; }
</style>
