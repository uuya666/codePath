<template>
  <div class="page page--narrow">
    <header class="page-head">
      <div>
        <span class="eyebrow"><i class="pip" aria-hidden="true" />判题 · 错题回流</span>
        <h1>错题本</h1>
        <p class="sub">关联知识点、最近提交代码与重练入口</p>
      </div>
      <div class="page-actions">
        <RouterLink class="btn ghost" to="/problems">去题库</RouterLink>
      </div>
    </header>

    <div v-if="!auth.token" class="notice notice--warn">请先登录后查看你的错题</div>
    <div v-if="error" class="notice notice--err">
      <div class="row">
        <span>{{ error }}</span>
        <button class="btn ghost sm" @click="load">重试</button>
      </div>
    </div>

    <p v-if="loading" class="empty">错题加载中…</p>
    <div v-else class="rows mlist">
      <article v-for="m in items" :key="m.id" class="panel mcard">
        <div class="mtop">
          <h3>{{ m.problemTitle }}</h3>
          <RouterLink class="btn ghost sm" :to="`/problems/${m.problemSlug}`">重练 →</RouterLink>
        </div>
        <p class="meta">
          <span>知识点</span>{{ m.knowledgeNames || '未关联' }}
          <template v-if="m.lastLanguage">
            <i class="dot" aria-hidden="true">·</i>
            <span>语言</span>{{ m.lastLanguage }}
            <i class="dot" aria-hidden="true">·</i>
            <span class="mono">#{{ m.lastSubmissionId }}</span>
          </template>
        </p>

        <details v-if="m.lastCode" class="code-wrap">
          <summary>最近一次代码</summary>
          <div class="code-block">
            <header><span>源码</span></header>
            <pre><code>{{ m.lastCode }}</code></pre>
          </div>
        </details>
        <p v-else class="empty">
          暂无保存的源码（旧提交可能仅有哈希 {{ m.lastCodeHash?.slice(0, 12) }}…）
        </p>
      </article>
      <p v-if="auth.token && !items.length && !error" class="empty">暂无错题，去题库练两道。</p>
    </div>
  </div>
</template>

<script setup lang="ts">
import { onMounted, ref } from 'vue'
import { http } from '../../api/http'
import { useAuthStore } from '../../stores/auth'

const auth = useAuthStore()
const items = ref<any[]>([])
const error = ref('')
const loading = ref(false)

async function load() {
  if (!auth.token) return
  error.value = ''
  loading.value = true
  try {
    const { data } = await http.get('/mistakes')
    items.value = data || []
  } catch (e: any) {
    error.value = e?.message || '错题本加载失败'
  } finally {
    loading.value = false
  }
}

onMounted(load)
</script>

<style scoped>
.mlist { gap: 10px; }
.mcard { padding: 16px 18px; }
.mtop {
  display: flex;
  align-items: center;
  justify-content: space-between;
  gap: 14px;
  flex-wrap: wrap;
}
.mtop h3 { margin: 0; font-size: 15px; font-weight: 600; letter-spacing: -0.2px; color: var(--ink); }
.meta {
  margin: 6px 0 0;
  display: flex;
  align-items: baseline;
  gap: 6px;
  flex-wrap: wrap;
  font-size: 12.5px;
  color: var(--ink2);
}
.meta span:not(.mono) { color: var(--faint); }
.meta .dot { margin: 0 4px; color: var(--line); font-style: normal; }
.code-wrap { margin-top: 10px; }
.code-wrap summary {
  cursor: pointer;
  width: fit-content;
  font-size: 12.5px;
  color: var(--muted);
  list-style: none;
}
.code-wrap summary::-webkit-details-marker { display: none; }
.code-wrap summary::before { content: "▸ "; color: var(--faint); }
.code-wrap[open] summary::before { content: "▾ "; }
.code-wrap summary:hover { color: var(--ink); }
.code-wrap .code-block { margin: 8px 0 0; }
.code-wrap .code-block pre { max-height: 240px; }
</style>
