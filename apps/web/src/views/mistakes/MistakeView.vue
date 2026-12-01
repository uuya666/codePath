<template>
  <div class="page page--narrow">
    <JudgeTabs />

    <header class="page-head">
      <div>
        <h1>错题本</h1>
        <p class="sub">关联知识点、最近提交代码与重练入口</p>
      </div>
    </header>

    <div v-if="!auth.token" class="notice notice--warn">
      请先
      <RouterLink :to="{ path: '/login', query: { redirect: '/mistakes' } }">登录</RouterLink>
      后查看你的错题
    </div>
    <div v-if="error" class="notice notice--err">
      <div class="row">
        <span>{{ error }}</span>
        <button class="btn ghost sm" @click="load">重试</button>
      </div>
    </div>

    <p v-if="loading" class="empty">错题加载中…</p>
    <template v-else>
      <div v-if="auth.token && items.length && kpOptions.length" class="filters">
        <button type="button" class="chip" :class="{ on: kpFilter === '' }" @click="setKp('')">全部</button>
        <button
          v-for="k in kpOptions"
          :key="k.code"
          type="button"
          class="chip"
          :class="{ on: kpFilter === k.code }"
          @click="setKp(k.code)"
        >{{ k.name }}</button>
        <button
          v-if="hasUnlinked"
          type="button"
          class="chip"
          :class="{ on: kpFilter === '__none__' }"
          @click="setKp('__none__')"
        >未关联</button>
      </div>
      <div class="rows mlist">
        <article v-for="m in filtered" :key="m.id" class="panel mcard">
          <div class="mtop">
            <h3>{{ m.problemTitle }}</h3>
            <div class="actions">
              <RouterLink class="btn ghost sm" :to="`/problems/${m.problemSlug}`">
                重练
                <AppIcon name="arrow-right" :size="14" />
              </RouterLink>
              <button class="btn ghost sm" type="button" :disabled="removing === m.id" @click="remove(m)">
                {{ removing === m.id ? '移除中…' : '移除' }}
              </button>
            </div>
          </div>

          <div class="meta">
            <span class="label">知识点</span>
            <template v-if="m.knowledgePoints?.length">
              <RouterLink
                v-for="k in m.knowledgePoints"
                :key="k.code"
                class="tag link"
                :to="`/knowledge/${encodeURIComponent(k.code)}`"
              >{{ k.name || k.code }}</RouterLink>
            </template>
            <span v-else class="faint">未关联</span>
            <template v-if="m.lastLanguage">
              <i class="dot" aria-hidden="true">·</i>
              <span class="label">语言</span>{{ m.lastLanguage }}
              <i class="dot" aria-hidden="true">·</i>
              <span class="mono">#{{ m.lastSubmissionId }}</span>
            </template>
          </div>

          <details v-if="m.lastCode" class="code-wrap disclosure">
            <summary>最近一次代码</summary>
            <div class="code-block">
              <header>
                <span>源码</span>
                <button class="linkish" type="button" @click="copyCode(m)">
                  {{ copiedId === m.id ? '已复制' : '复制' }}
                </button>
              </header>
              <pre><code>{{ m.lastCode }}</code></pre>
            </div>
          </details>
          <p v-else class="empty">
            暂无保存的源码（旧提交可能仅有哈希 {{ m.lastCodeHash?.slice(0, 12) }}…）
          </p>
        </article>
        <p v-if="auth.token && items.length && !filtered.length && !error" class="empty">
          没有匹配的错题。
          <button class="linkish" type="button" @click="clearFilters">清除筛选</button>
          或去
          <RouterLink to="/problems">题库</RouterLink>
          。
        </p>
        <p v-if="auth.token && !items.length && !error" class="empty">
          暂无错题。
          <RouterLink to="/problems">去题库</RouterLink>
          或先在
          <RouterLink to="/practice">练习沙箱</RouterLink>
          热身。
        </p>
      </div>
    </template>
  </div>
</template>

<script setup lang="ts">
import { computed, onMounted, ref, watch } from 'vue'
import { useRoute, useRouter } from 'vue-router'
import AppIcon from '../../components/AppIcon.vue'
import JudgeTabs from '../../components/judge/JudgeTabs.vue'
import { http } from '../../api/http'
import { useAuthStore } from '../../stores/auth'

const auth = useAuthStore()
const route = useRoute()
const router = useRouter()
const items = ref<any[]>([])
const error = ref('')
const loading = ref(false)
const removing = ref<number | null>(null)
const copiedId = ref<number | null>(null)
const kpFilter = ref(typeof route.query.kp === 'string' ? route.query.kp : '')

function setKp(code: string) {
  kpFilter.value = code
  void router.replace({ query: code ? { kp: code } : {} })
}

function clearFilters() {
  setKp('')
}

const kpOptions = computed(() => {
  const map = new Map<string, string>()
  for (const m of items.value) {
    for (const k of m.knowledgePoints || []) {
      if (k?.code && !map.has(k.code)) map.set(k.code, k.name || k.code)
    }
  }
  return [...map.entries()].map(([code, name]) => ({ code, name }))
})

const hasUnlinked = computed(() => items.value.some((m) => !m.knowledgePoints?.length))

const filtered = computed(() => {
  if (!kpFilter.value) return items.value
  if (kpFilter.value === '__none__') {
    return items.value.filter((m) => !m.knowledgePoints?.length)
  }
  return items.value.filter((m) =>
    (m.knowledgePoints || []).some((k: any) => k?.code === kpFilter.value),
  )
})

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

async function remove(m: any) {
  removing.value = m.id
  error.value = ''
  try {
    await http.delete(`/mistakes/${m.id}`)
    items.value = items.value.filter((x) => x.id !== m.id)
  } catch (e: any) {
    error.value = e?.message || '移除失败'
  } finally {
    removing.value = null
  }
}

async function copyCode(m: any) {
  try {
    await navigator.clipboard.writeText(m.lastCode || '')
    copiedId.value = m.id
    window.setTimeout(() => {
      if (copiedId.value === m.id) copiedId.value = null
    }, 1600)
  } catch {
    error.value = '复制失败，请手动选择代码'
  }
}

watch(
  () => route.query.kp,
  (v) => {
    kpFilter.value = typeof v === 'string' ? v : ''
  },
)

onMounted(load)
</script>

<style scoped>
.filters {
  display: flex;
  flex-wrap: wrap;
  gap: 8px;
  margin: 0 0 16px;
}
.chip {
  border: 1px solid var(--line);
  background: var(--panel);
  color: var(--ink2);
  border-radius: 999px;
  padding: 5px 12px;
  font-size: 12.5px;
  font-weight: 550;
  cursor: pointer;
  transition: border-color 160ms var(--ease), background 160ms var(--ease), color 160ms var(--ease);
}
.chip:hover { border-color: var(--link-hover-border, var(--line)); }
.chip.on {
  color: var(--brand-ink, var(--ink));
  border-color: color-mix(in srgb, var(--brand, #1677ff) 35%, var(--line));
  background: color-mix(in srgb, var(--brand, #1677ff) 10%, transparent);
}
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
.actions { display: flex; gap: 8px; flex-wrap: wrap; }
.meta {
  margin: 8px 0 0;
  display: flex;
  align-items: center;
  gap: 6px;
  flex-wrap: wrap;
  font-size: 12.5px;
  color: var(--ink2);
}
.meta .label { color: var(--faint); }
.meta .faint { color: var(--faint); }
.meta .dot { margin: 0 2px; color: var(--line); font-style: normal; }
.meta .link {
  text-decoration: none;
  transition: border-color 160ms var(--ease), background 160ms var(--ease), color 160ms var(--ease);
}
.meta .link:hover {
  border-color: var(--link-hover-border);
  background: var(--ghost-hover);
  color: var(--ink);
}
.code-wrap { margin-top: 10px; }
.code-wrap summary {
  cursor: pointer;
  width: fit-content;
  font-size: 12.5px;
  color: var(--muted);
  list-style: none;
}
.code-wrap summary::-webkit-details-marker { display: none; }
.code-wrap .code-block { margin: 8px 0 0; }
.code-wrap .code-block header {
  display: flex;
  align-items: center;
  justify-content: space-between;
  gap: 8px;
}
.code-wrap .code-block pre { max-height: 240px; }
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
.row { display: flex; align-items: center; justify-content: space-between; gap: 12px; }
</style>
