<template>
  <div class="page page--narrow">
    <header class="page-head">
      <div>
        <h1>问题反馈</h1>
      </div>
      <div class="page-actions">
        <RouterLink class="btn ghost" to="/account">我的资料</RouterLink>
      </div>
    </header>

    <p v-if="!auth.token" class="notice notice--warn">
      请先
      <RouterLink :to="{ path: '/login', query: { redirect: '/feedback' } }">登录</RouterLink>
      后再提交反馈。
    </p>

    <template v-else>
      <form class="panel form" @submit.prevent="submit">
        <label class="field">
          <span>分类</span>
          <!-- 与其他页面统一用自绘下拉：原生 select 的展开列表由系统渲染，深色主题下会露出白底灰条 -->
          <AppSelect v-model="category" :options="categoryOptions" aria-label="分类" />
        </label>
        <label class="field">
          <span>标题</span>
          <input class="input" v-model="title" maxlength="120" required placeholder="一句话概括问题" />
        </label>
        <label class="field">
          <span>详细说明</span>
          <textarea class="input" v-model="body" rows="6" required placeholder="复现步骤、期望结果、实际结果…" />
        </label>
        <label class="field">
          <span>联系方式（可选）</span>
          <input class="input" v-model="contact" maxlength="120" placeholder="邮箱或其它联系方式" />
        </label>
        <p v-if="error" class="notice notice--err">{{ error }}</p>
        <p v-if="ok" class="notice notice--ok">{{ ok }}</p>
        <button class="btn" type="submit" :disabled="saving">{{ saving ? '提交中…' : '提交反馈' }}</button>
      </form>

      <section class="panel list">
        <h2 class="block-title">我的反馈</h2>
        <p v-if="loading" class="muted">加载中…</p>
        <p v-else-if="!mine.length" class="muted">还没有提交过反馈</p>
        <ul v-else class="items">
          <li v-for="f in mine" :key="f.id">
            <div class="row">
              <b>{{ f.title }}</b>
              <span class="tag">{{ statusLabel(f.status) }}</span>
            </div>
            <p class="meta">{{ catLabel(f.category) }} · {{ f.createdAt }}</p>
            <p class="body">{{ f.bodyMd }}</p>
          </li>
        </ul>
      </section>
    </template>
  </div>
</template>

<script setup lang="ts">
import { onMounted, ref } from 'vue'
import AppSelect from '../../components/AppSelect.vue'
import { http } from '../../api/http'
import { useAuthStore } from '../../stores/auth'

type FeedbackItem = {
  id: number
  category: string
  title: string
  bodyMd: string
  status: string
  createdAt: string
}

const auth = useAuthStore()
const category = ref('BUG')
const categoryOptions = [
  { value: 'BUG', label: '缺陷 / 报错' },
  { value: 'FEATURE', label: '功能建议' },
  { value: 'CONTENT', label: '内容问题' },
  { value: 'ACCOUNT', label: '账号相关' },
  { value: 'OTHER', label: '其它' },
]
const title = ref('')
const body = ref('')
const contact = ref('')
const saving = ref(false)
const loading = ref(false)
const error = ref('')
const ok = ref('')
const mine = ref<FeedbackItem[]>([])

function catLabel(c: string) {
  const map: Record<string, string> = {
    BUG: '缺陷',
    FEATURE: '建议',
    CONTENT: '内容',
    ACCOUNT: '账号',
    OTHER: '其它',
  }
  return map[c] || c
}

function statusLabel(s: string) {
  const map: Record<string, string> = { OPEN: '待处理', DONE: '已处理', IGNORED: '已忽略' }
  return map[s] || s
}

async function loadMine() {
  if (!auth.token) return
  loading.value = true
  try {
    const { data } = await http.get<FeedbackItem[]>('/feedback/mine')
    mine.value = data || []
  } catch {
    mine.value = []
  } finally {
    loading.value = false
  }
}

async function submit() {
  saving.value = true
  error.value = ''
  ok.value = ''
  try {
    await http.post('/feedback', {
      category: category.value,
      title: title.value.trim(),
      body: body.value.trim(),
      contact: contact.value.trim() || undefined,
    })
    ok.value = '已提交，感谢反馈'
    title.value = ''
    body.value = ''
    contact.value = ''
    await loadMine()
  } catch (e: any) {
    error.value = e?.message || '提交失败'
  } finally {
    saving.value = false
  }
}

onMounted(() => {
  void loadMine()
})
</script>

<style scoped>
.form { display: grid; gap: 12px; padding: 18px; }
/* 输入框/下拉统一走全局 .input / .textarea 与 AppSelect 的同一套令牌（36px 高、--surface-input、9px 圆角），
   这里不再覆写背景色，避免下拉触发器与旁边输入框深浅不一。 */
.field { display: grid; gap: 6px; }
.field > span { font-size: 12.5px; font-weight: 600; color: var(--ink2); }
.list { margin-top: 16px; padding: 18px; }
.block-title { margin: 0 0 12px; font-size: 1rem; }
.items { list-style: none; margin: 0; padding: 0; display: grid; gap: 12px; }
.items li { padding-bottom: 12px; border-bottom: 1px solid var(--line-soft); }
.items li:last-child { border-bottom: 0; padding-bottom: 0; }
.row { display: flex; align-items: center; justify-content: space-between; gap: 8px; }
.tag {
  font-size: 11.5px; padding: 2px 8px; border-radius: 999px;
  background: var(--line-soft); color: var(--muted);
}
.meta { margin: 4px 0; font-size: 12px; color: var(--faint); }
.body { margin: 0; font-size: 13.5px; color: var(--ink2); white-space: pre-wrap; }
.muted { color: var(--muted); font-size: 13px; }
</style>
