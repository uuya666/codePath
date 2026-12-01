<template>
  <div class="page page--narrow">
    <JudgeTabs />

    <header class="page-head">
      <div>
        <h1>训练反馈</h1>
        <p class="sub">汇总判题错题与面试薄弱点，给出下一轮训练入口</p>
      </div>
      <div class="page-actions">
        <RouterLink class="btn ghost" to="/camps">项目集训营</RouterLink>
        <RouterLink class="btn ghost" to="/plan">学习计划</RouterLink>
        <RouterLink class="btn ghost" to="/growth">打卡日历</RouterLink>
        <button class="btn ghost" type="button" :disabled="loading || !auth.token" @click="load">
          {{ loading ? '刷新中…' : '刷新' }}
        </button>
      </div>
    </header>

    <div v-if="!auth.token" class="notice notice--warn">
      请先
      <RouterLink :to="{ path: '/login', query: { redirect: '/training' } }">登录</RouterLink>
      后查看个人训练数据
    </div>
    <div v-if="error" class="notice notice--err">
      <div class="row">
        <span>{{ error }}</span>
        <button class="btn ghost sm" @click="load">重试</button>
      </div>
    </div>
    <p v-if="loading && auth.token" class="empty">训练数据加载中…</p>

    <template v-else-if="dash">
      <div class="kpis">
        <div class="kpi"><b>{{ dash.completedLessons }}</b><span>已完成章节</span></div>
        <div class="kpi"><b>{{ dash.submissionCount }}</b><span>提交次数</span></div>
        <div class="kpi"><b>{{ dash.mistakeCount }}</b><span>错题</span></div>
        <div class="kpi"><b>{{ dash.completedInterviews }}</b><span>已完成面试</span></div>
      </div>

      <section class="block">
        <div class="section-head">
          <h2>薄弱点</h2>
          <span class="tag plain">{{ dash.weaknesses?.length || 0 }} 项</span>
        </div>
        <p v-if="!dash.weaknesses?.length" class="empty">
          暂无薄弱点。可先
          <RouterLink to="/interview">AI 面试</RouterLink>
          、
          <RouterLink to="/mistakes">错题本</RouterLink>
          或
          <RouterLink to="/practice">练习沙箱</RouterLink>
          沉淀。
        </p>
        <div v-else class="weak-list">
          <article v-for="w in dash.weaknesses || []" :key="w.id" class="panel weak">
            <div class="w-head">
              <RouterLink :to="`/knowledge/${encodeURIComponent(w.knowledgeCode)}`">
                <b>{{ w.knowledgeName }}</b>
              </RouterLink>
              <span class="mono">{{ w.knowledgeCode }}</span>
              <span class="tag">{{ sourceLabel(w.sourceType) }}</span>
            </div>
            <p class="w-tip">{{ w.suggestion }}</p>
            <div class="w-links">
              <RouterLink
                v-for="l in w.relatedLessons || []"
                :key="`${l.courseSlug}/${l.lessonSlug}`"
                class="tag link"
                :to="`/learn/${l.courseSlug}/${l.lessonSlug}`"
              >{{ l.lessonTitle }}</RouterLink>
              <RouterLink
                v-for="p in w.relatedProblems || []"
                :key="p.id"
                class="tag link"
                :to="`/problems/${p.slug}`"
              >题：{{ p.title }}</RouterLink>
              <RouterLink v-if="!(w.relatedLessons?.length || w.relatedProblems?.length)" class="tag link" to="/learn">
                去学习站
              </RouterLink>
              <RouterLink class="tag link" to="/mistakes">错题本</RouterLink>
              <RouterLink class="tag link" to="/interview">再练面试</RouterLink>
            </div>
          </article>
        </div>
      </section>

      <section class="block">
        <div class="section-head">
          <h2>推荐练习</h2>
          <span class="tag plain">{{ dash.recommendedProblems?.length || 0 }} 题</span>
        </div>
        <div v-if="dash.recommendedProblems?.length" class="rec-grid">
          <RouterLink
            v-for="p in dash.recommendedProblems || []"
            :key="p.id"
            class="panel is-link rec"
            :to="`/problems/${p.slug}`"
          >
            <span class="tag">{{ reasonLabel(p.reason) }}</span>
            <h3>{{ p.title }}</h3>
            <span class="go">开始作答 <AppIcon name="arrow-right" :size="13" /></span>
          </RouterLink>
        </div>
        <p v-else class="empty">
          暂无推荐。
          <RouterLink to="/problems">去题库</RouterLink>
          或
          <RouterLink to="/practice">练习沙箱</RouterLink>
          热身。
        </p>
      </section>
    </template>
  </div>
</template>

<script setup lang="ts">
import { onMounted, ref } from 'vue'
import AppIcon from '../../components/AppIcon.vue'
import JudgeTabs from '../../components/judge/JudgeTabs.vue'
import { http } from '../../api/http'
import { useAuthStore } from '../../stores/auth'

const auth = useAuthStore()
const dash = ref<any>(null)
const error = ref('')
const loading = ref(false)

function reasonLabel(r: string) {
  if (r === 'MISTAKE') return '来自错题'
  if (r === 'WEAKNESS') return '来自薄弱点'
  return '推荐入门'
}

function sourceLabel(s: string) {
  if (s === 'INTERVIEW') return '来自面试'
  if (s === 'MISTAKE') return '来自错题'
  if (s === 'PROBLEM') return '来自判题'
  return s || '来源未标注'
}

async function load() {
  if (!auth.token) return
  error.value = ''
  loading.value = true
  try {
    const { data } = await http.get('/training/dashboard')
    dash.value = data
  } catch (e: any) {
    error.value = e?.message || '训练数据加载失败'
  } finally {
    loading.value = false
  }
}

onMounted(load)
</script>

<style scoped>
.block { margin-top: 34px; }
.weak-list { display: grid; gap: 10px; }
.weak { padding: 14px 16px; }
.w-head { display: flex; align-items: center; gap: 9px; flex-wrap: wrap; }
.w-head b { font-size: 14px; font-weight: 600; letter-spacing: -0.2px; color: var(--ink); }
.w-head b:hover { color: var(--brand-ink); }
.w-head .mono { font-size: 11px; color: var(--faint); }
.w-tip { margin: 6px 0 10px; font-size: 12.8px; line-height: 1.72; color: var(--muted); }
.w-links { display: flex; flex-wrap: wrap; gap: 6px; }
.w-links .link { transition: border-color 160ms var(--ease), background 160ms var(--ease), color 160ms var(--ease); }
.w-links .link:hover { border-color: var(--link-hover-border); background: var(--ghost-hover); color: var(--ink); }

.rec-grid {
  display: grid;
  grid-template-columns: repeat(auto-fill, minmax(230px, 1fr));
  gap: 12px;
}
.rec { padding: 14px 16px; display: flex; flex-direction: column; gap: 8px; }
.rec h3 {
  margin: 0;
  font-size: 14px;
  font-weight: 600;
  letter-spacing: -0.2px;
  color: var(--ink);
  line-height: 1.5;
}
.rec .tag { align-self: flex-start; }
.go {
  display: inline-flex;
  align-items: center;
  gap: 4px;
  margin-top: auto;
  font-size: 12.5px;
  color: var(--muted);
  transition: color 180ms var(--ease), transform 180ms var(--ease);
}
.rec:hover .go { color: var(--ink); transform: translateX(2px); }

@media (max-width: 680px) {
  .rec-grid { grid-template-columns: minmax(0, 1fr); }
}
</style>
