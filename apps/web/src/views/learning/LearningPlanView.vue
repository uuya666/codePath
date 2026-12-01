<template>
  <div class="page page--narrow">
    <header class="page-head">
      <div>
        <h1>我的学习计划</h1>
        <p class="sub">按选定路线、进度、错题与薄弱点动态生成下一步</p>
      </div>
      <div class="page-actions">
        <button class="btn ghost" type="button" :disabled="busy || !auth.token" @click="refresh">重新生成</button>
        <RouterLink class="btn ghost" to="/path">调整路线</RouterLink>
      </div>
    </header>

    <p v-if="!auth.token" class="notice notice--warn">
      请先
      <RouterLink :to="{ path: '/login', query: { redirect: '/plan' } }">登录</RouterLink>
      后查看个性化计划
    </p>
    <div v-if="error" class="notice notice--err">
      <div class="row">
        <span>{{ error }}</span>
        <button class="btn ghost sm" type="button" @click="load">重试</button>
      </div>
    </div>
    <p v-else-if="loading" class="empty">计划生成中…</p>
    <p v-else-if="auth.token && !plan" class="empty">
      还没有学习计划。
      <button class="btn ghost sm" type="button" :disabled="busy" @click="refresh">立即生成</button>
      或先
      <RouterLink to="/path">选路线</RouterLink>
      /
      <RouterLink to="/practice">练习沙箱</RouterLink>
      。
    </p>

    <template v-else-if="plan">
      <section class="panel summary">
        <div class="sum-top">
          <div>
            <h2>{{ plan.pathName }}</h2>
            <p class="muted">目标 {{ plan.targetRole || '—' }} · 约 {{ plan.prepareWeeks }} 周</p>
          </div>
          <div class="pct">
            <strong>{{ plan.progressPercent }}%</strong>
            <span>路线进度</span>
          </div>
        </div>
        <p class="desc">{{ plan.summary }}</p>
        <p class="meta muted">
          已完成章节 {{ plan.completedLessons }} / 偏好域 {{ plan.preferredLessonTotal }}
          · 生成于 {{ plan.generatedAt }}
        </p>
      </section>

      <ol v-if="plan.steps?.length" class="steps">
        <li v-for="s in plan.steps" :key="s.order + s.href" class="panel step">
          <div class="ord">{{ s.order }}</div>
          <div class="body">
            <div class="row">
              <span class="tag">{{ typeLabel(s.type) }}</span>
              <h3>{{ s.title }}</h3>
            </div>
            <p class="reason">{{ s.reason }}</p>
            <RouterLink v-if="s.href" class="btn ghost sm" :to="s.href">去完成</RouterLink>
          </div>
        </li>
      </ol>
      <p v-else class="empty">
        计划里还没有下一步。先去
        <RouterLink to="/path">选路线</RouterLink>
        、
        <RouterLink to="/learn">学一节</RouterLink>
        或
        <RouterLink to="/practice">练一段</RouterLink>
        。
      </p>
    </template>
  </div>
</template>

<script setup lang="ts">
import { onMounted, ref } from 'vue'
import { http } from '../../api/http'
import { useAuthStore } from '../../stores/auth'

const auth = useAuthStore()
const plan = ref<any>(null)
const loading = ref(false)
const busy = ref(false)
const error = ref('')

function typeLabel(t: string) {
  return ({
    LESSON: '学章节',
    PROBLEM: '刷题',
    REVIEW: '复习',
    INTERVIEW: '面试',
  } as Record<string, string>)[t] || t
}

async function load() {
  if (!auth.token) return
  loading.value = true
  error.value = ''
  try {
    const { data } = await http.get('/learning-plan/me')
    plan.value = data
  } catch (e: any) {
    error.value = e?.message || '加载失败'
  } finally {
    loading.value = false
  }
}

async function refresh() {
  if (!auth.token) return
  busy.value = true
  error.value = ''
  try {
    const { data } = await http.post('/learning-plan/refresh')
    plan.value = data
  } catch (e: any) {
    error.value = e?.message || '重新生成失败'
  } finally {
    busy.value = false
  }
}

onMounted(load)
</script>

<style scoped>
.summary { padding: 1.1rem 1.2rem; margin-bottom: 1rem; }
.sum-top {
  display: flex;
  justify-content: space-between;
  gap: 1rem;
  align-items: flex-start;
}
.sum-top h2 { margin: 0 0 0.25rem; font-size: 1.2rem; font-family: var(--font-serif, Georgia, serif); }
.pct { text-align: right; }
.pct strong { display: block; font-size: 1.6rem; line-height: 1; color: var(--brand-ink, #0f6a6a); }
.pct span { font-size: 12px; color: var(--muted); }
.desc { margin: 0.85rem 0 0.4rem; line-height: 1.65; }
.meta { margin: 0; font-size: 12.5px; }
.steps {
  list-style: none;
  margin: 0;
  padding: 0;
  display: grid;
  gap: 10px;
}
.step {
  display: grid;
  grid-template-columns: 36px 1fr;
  gap: 12px;
  padding: 0.95rem 1rem;
  align-items: start;
}
.ord {
  width: 36px;
  height: 36px;
  border-radius: 10px;
  display: grid;
  place-items: center;
  background: rgba(15, 106, 106, 0.08);
  color: var(--brand-ink, #0f6a6a);
  font-weight: 700;
}
.body .row {
  display: flex;
  align-items: center;
  gap: 8px;
  flex-wrap: wrap;
}
.body h3 {
  margin: 0;
  font-size: 15px;
  font-weight: 650;
}
.reason {
  margin: 0.45rem 0 0.7rem;
  color: var(--muted);
  font-size: 13.5px;
  line-height: 1.55;
}
.sm { padding: 0.35rem 0.7rem; font-size: 12.5px; }
</style>
