<template>
  <div class="content-area" style="max-width:900px;margin:0 auto">
    <h1 style="font-family:var(--font-serif)">训练反馈</h1>
    <p class="muted">汇总判题错题与面试薄弱点，给出下一轮训练入口</p>
    <p v-if="!auth.token" class="err">请先登录后查看个人训练数据</p>
    <p v-if="error" class="err">{{ error }} <button class="btn ghost" @click="load">重试</button></p>

    <template v-if="dash">
      <div class="stats">
        <div class="panel stat"><strong>{{ dash.completedLessons }}</strong><span>已完成章节</span></div>
        <div class="panel stat"><strong>{{ dash.submissionCount }}</strong><span>提交次数</span></div>
        <div class="panel stat"><strong>{{ dash.mistakeCount }}</strong><span>错题</span></div>
        <div class="panel stat"><strong>{{ dash.completedInterviews }}</strong><span>已完成面试</span></div>
      </div>
      <p><RouterLink class="btn ghost" to="/growth">去打卡 / 看排行榜</RouterLink></p>

      <h2 style="font-family:var(--font-serif);font-size:1.2rem">薄弱点</h2>
      <div v-if="!dash.weaknesses?.length" class="muted">暂无薄弱点记录，可先完成一次 AI 面试或错题沉淀。</div>
      <div v-for="w in dash.weaknesses || []" :key="w.id" class="panel" style="padding:0.9rem;margin:0.6rem 0">
        <RouterLink :to="`/knowledge/${encodeURIComponent(w.knowledgeCode)}`"><strong>{{ w.knowledgeName }}</strong></RouterLink>
        <span class="muted">（{{ w.knowledgeCode }} · {{ w.sourceType }}）</span>
        <p style="margin:0.35rem 0">{{ w.suggestion }}</p>
        <div class="toolbar" style="flex-wrap:wrap">
          <RouterLink
            v-for="l in w.relatedLessons || []"
            :key="`${l.courseSlug}/${l.lessonSlug}`"
            class="btn ghost"
            :to="`/learn/${l.courseSlug}/${l.lessonSlug}`"
          >{{ l.lessonTitle }}</RouterLink>
          <RouterLink
            v-for="p in w.relatedProblems || []"
            :key="p.id"
            class="btn ghost"
            :to="`/problems/${p.slug}`"
          >题：{{ p.title }}</RouterLink>
          <RouterLink v-if="!(w.relatedLessons?.length || w.relatedProblems?.length)" class="btn ghost" to="/learn">去学习站</RouterLink>
          <RouterLink class="btn ghost" to="/mistakes">错题本</RouterLink>
          <RouterLink class="btn ghost" to="/interview">再练面试</RouterLink>
        </div>
      </div>

      <h2 style="font-family:var(--font-serif);font-size:1.2rem">推荐练习</h2>
      <div class="rec-grid">
        <RouterLink
          v-for="p in dash.recommendedProblems || []"
          :key="p.id"
          class="panel rec"
          :to="`/problems/${p.slug}`"
        >
          <span class="tag">{{ p.difficulty }} · {{ reasonLabel(p.reason) }}</span>
          <h3>{{ p.title }}</h3>
        </RouterLink>
      </div>
    </template>
  </div>
</template>

<script setup lang="ts">
import { onMounted, ref } from 'vue'
import { http } from '../../api/http'
import { useAuthStore } from '../../stores/auth'

const auth = useAuthStore()
const dash = ref<any>(null)
const error = ref('')

function reasonLabel(r: string) {
  if (r === 'MISTAKE') return '来自错题'
  if (r === 'WEAKNESS') return '来自薄弱点'
  return '推荐入门'
}

async function load() {
  if (!auth.token) return
  error.value = ''
  try {
    const { data } = await http.get('/training/dashboard')
    dash.value = data
  } catch (e: any) {
    error.value = e?.message || '训练数据加载失败'
  }
}

onMounted(load)
</script>

<style scoped>
.stats {
  display: grid;
  grid-template-columns: repeat(4, 1fr);
  gap: 0.75rem;
  margin: 1rem 0 1.5rem;
}
.stat {
  padding: 0.9rem 1rem;
  display: grid;
  gap: 0.25rem;
}
.stat strong { font-size: 1.4rem; font-family: var(--font-serif); }
.stat span { color: var(--muted); font-size: 0.85rem; }
.rec-grid {
  display: grid;
  grid-template-columns: repeat(auto-fill, minmax(200px, 1fr));
  gap: 0.75rem;
}
.rec {
  padding: 0.9rem 1rem;
  text-decoration: none;
  color: inherit;
}
.rec h3 { margin: 0.45rem 0 0; font-size: 1rem; font-family: var(--font-serif); }
@media (max-width: 800px) {
  .stats { grid-template-columns: repeat(2, 1fr); }
}
</style>
