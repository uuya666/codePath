<template>
  <div>
    <h2 style="font-family:var(--serif);margin-top:0">运营看板</h2>
    <p class="muted">内容审核积压、近 7 日趋势与 AI 质量信号</p>
    <div class="toolbar">
      <button class="btn ghost" :disabled="loading" @click="load">刷新</button>
      <RouterLink class="btn ghost" to="/lessons">去章节审核</RouterLink>
      <RouterLink class="btn ghost" to="/problems">去题目审核</RouterLink>
      <RouterLink class="btn ghost" to="/growth">成长值配置</RouterLink>
      <RouterLink class="btn ghost" to="/ai-logs">AI 调用</RouterLink>
      <RouterLink class="btn ghost" to="/system">系统状态</RouterLink>
    </div>
    <p v-if="error" class="err">{{ error }}</p>
    <p v-if="loading" class="muted">看板加载中…</p>

    <div v-else-if="d" class="cards">
      <div class="card"><div class="n">{{ d.userCount }}</div><div class="l">用户</div></div>
      <div class="card warn"><div class="n">{{ d.pendingLessons }}</div><div class="l">待审章节</div></div>
      <div class="card"><div class="n">{{ d.draftLessons }}</div><div class="l">草稿章节</div></div>
      <div class="card"><div class="n">{{ d.publishedLessons }}</div><div class="l">已发布章节</div></div>
      <div class="card warn"><div class="n">{{ d.pendingProblems }}</div><div class="l">待审题目</div></div>
      <div class="card"><div class="n">{{ d.publishedProblems }}</div><div class="l">已发布题目</div></div>
      <div class="card"><div class="n">{{ d.submissionCount }}</div><div class="l">判题提交</div></div>
      <div class="card"><div class="n">{{ d.interviewSessions }}</div><div class="l">面试会话</div></div>
      <div class="card"><div class="n">{{ d.aiCallLogs }}</div><div class="l">AI 调用</div></div>
      <div class="card"><div class="n">{{ d.mistakes }}</div><div class="l">错题</div></div>
      <div class="card"><div class="n">{{ d.communityPosts ?? 0 }}</div><div class="l">社区帖</div></div>
      <div class="card"><div class="n">{{ d.weaknesses ?? 0 }}</div><div class="l">薄弱点</div></div>
    </div>

    <section v-if="!loading && d?.quality" class="panel">
      <h3>质量信号（近 7 日）</h3>
      <div class="q-row">
        <div>
          <div class="qn">{{ d.quality.pendingReviewTotal }}</div>
          <div class="ql">待审合计</div>
        </div>
        <div>
          <div class="qn">{{ d.quality.aiCalls7d }}</div>
          <div class="ql">AI 调用</div>
        </div>
        <div :class="{ hot: (d.quality.aiDegradedRate7d || 0) >= 30 }">
          <div class="qn">{{ d.quality.aiDegradedRate7d }}%</div>
          <div class="ql">降级率 · {{ d.quality.aiDegraded7d }} 次</div>
        </div>
        <div>
          <div class="qn">{{ d.quality.aiFailed7d }}</div>
          <div class="ql">失败调用</div>
        </div>
        <div>
          <div class="qn">{{ d.quality.openWeaknesses }}</div>
          <div class="ql">薄弱点存量</div>
        </div>
      </div>
      <p class="muted">{{ d.quality.hint }}</p>
    </section>

    <section v-if="!loading && d?.trend7d?.length" class="panel">
      <h3>近 7 日趋势</h3>
      <div class="trend">
        <div v-for="p in d.trend7d" :key="p.day" class="day">
          <div class="bars">
            <i class="b sub" :style="{ height: barH(p.submissions) }" :title="'判题 ' + p.submissions" />
            <i class="b iv" :style="{ height: barH(p.interviews) }" :title="'面试 ' + p.interviews" />
            <i class="b ai" :style="{ height: barH(p.aiCalls) }" :title="'AI ' + p.aiCalls" />
            <i class="b nu" :style="{ height: barH(p.newUsers) }" :title="'新用户 ' + p.newUsers" />
          </div>
          <div class="dd">{{ shortDay(p.day) }}</div>
        </div>
      </div>
      <div class="legend">
        <span><i class="dot sub" />判题</span>
        <span><i class="dot iv" />面试</span>
        <span><i class="dot ai" />AI</span>
        <span><i class="dot nu" />新用户</span>
      </div>
    </section>
  </div>
</template>

<script setup lang="ts">
import { computed, onMounted, ref } from 'vue'
import { http } from '../api'

const d = ref<any>(null)
const error = ref('')
const loading = ref(false)

const maxTrend = computed(() => {
  const rows = d.value?.trend7d || []
  let m = 1
  for (const p of rows) {
    m = Math.max(m, p.submissions || 0, p.interviews || 0, p.aiCalls || 0, p.newUsers || 0)
  }
  return m
})

function barH(n: number) {
  const h = Math.round(((n || 0) / maxTrend.value) * 72)
  return Math.max(n > 0 ? 4 : 2, h) + 'px'
}

function shortDay(day: string) {
  if (!day || day.length < 10) return day
  return day.slice(5)
}

async function load() {
  error.value = ''
  loading.value = true
  try {
    const { data } = await http.get('/admin/dashboard')
    d.value = data
  } catch (e: any) {
    error.value = e?.message || '加载失败'
  } finally {
    loading.value = false
  }
}

onMounted(load)
</script>

<style scoped>
.cards {
  display: grid;
  grid-template-columns: repeat(auto-fill, minmax(140px, 1fr));
  gap: 0.75rem;
  margin-top: 0.5rem;
}
.card {
  background: var(--panel);
  border: 1px solid var(--line);
  border-radius: 10px;
  padding: 1rem 0.85rem;
}
.card.warn { border-color: var(--card-warn-border); background: var(--card-warn-bg); }
.n { font-size: 1.6rem; font-weight: 700; font-family: var(--serif); }
.l { color: var(--muted); font-size: 0.85rem; margin-top: 0.25rem; }

.panel {
  margin-top: 1.25rem;
  padding: 1rem 1.1rem 1.15rem;
  border: 1px solid var(--line);
  border-radius: 10px;
  background: var(--panel);
}
.panel h3 { margin: 0 0 0.75rem; font-size: 0.95rem; }
.q-row {
  display: grid;
  grid-template-columns: repeat(auto-fill, minmax(110px, 1fr));
  gap: 0.75rem;
}
.qn { font-size: 1.35rem; font-weight: 700; font-family: var(--serif); }
.ql { color: var(--muted); font-size: 0.8rem; margin-top: 0.15rem; }
.hot .qn { color: #b42318; }

.trend {
  display: flex;
  align-items: flex-end;
  gap: 10px;
  min-height: 100px;
  padding: 0.25rem 0 0.5rem;
}
.day { flex: 1; text-align: center; }
.bars {
  display: flex;
  align-items: flex-end;
  justify-content: center;
  gap: 3px;
  height: 80px;
}
.b {
  display: block;
  width: 7px;
  border-radius: 3px 3px 0 0;
  background: #c5d0cc;
}
.b.sub { background: #2f6f5e; }
.b.iv { background: #3d7ea6; }
.b.ai { background: #8b6bb5; }
.b.nu { background: #c4a35a; }
.dd { font-size: 11px; color: var(--muted); margin-top: 6px; font-family: ui-monospace, monospace; }
.legend {
  display: flex;
  flex-wrap: wrap;
  gap: 12px;
  font-size: 12px;
  color: var(--muted);
  margin-top: 4px;
}
.dot {
  display: inline-block;
  width: 8px;
  height: 8px;
  border-radius: 2px;
  margin-right: 4px;
  vertical-align: middle;
}
.dot.sub { background: #2f6f5e; }
.dot.iv { background: #3d7ea6; }
.dot.ai { background: #8b6bb5; }
.dot.nu { background: #c4a35a; }
</style>
