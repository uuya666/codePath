<template>
  <div>
    <h2 style="font-family:var(--serif);margin-top:0">问题反馈</h2>
    <p class="muted">
      仅管理员与内容运营可见。用户端「问题反馈」提交的记录会汇总到这里，按状态流转：
      待处理 → 已处理 / 已忽略。
    </p>

    <p v-if="error" class="err">{{ error }}</p>

    <!-- 状态筛选做成一排计数按钮：既能当筛选用，也顺带把「还有多少待处理」摆在眼皮底下 -->
    <div class="toolbar">
      <button
        v-for="chip in chips"
        :key="chip.value"
        type="button"
        class="chip"
        :class="{ on: statusFilter === chip.value }"
        @click="pickStatus(chip.value)"
      >
        {{ chip.label }}<span class="chip__n">{{ chipCount(chip.value) }}</span>
      </button>
      <span class="grow" />
      <select v-model="category" class="select cat" aria-label="分类" @change="reload">
        <option value="">全部分类</option>
        <option v-for="c in CATEGORIES" :key="c.value" :value="c.value">{{ c.label }}</option>
      </select>
      <input
        v-model="keyword"
        class="input search"
        type="search"
        placeholder="搜索标题 / 正文 / 用户名"
        aria-label="搜索反馈"
        @keyup.enter="reload"
      />
      <button type="button" class="btn ghost" @click="reload">查询</button>
      <button v-if="dirty" type="button" class="btn ghost" @click="reset">重置</button>
    </div>

    <p v-if="loading" class="muted">加载中…</p>
    <div v-else class="panel">
      <table class="table">
        <thead>
          <tr>
            <th>ID</th>
            <th>提交人</th>
            <th>分类</th>
            <th>反馈内容</th>
            <th>状态</th>
            <th>提交时间</th>
            <th>处理</th>
          </tr>
        </thead>
        <tbody>
          <tr v-for="f in rows" :key="f.id">
            <td class="muted">#{{ f.id }}</td>
            <td>
              <b>{{ who(f) }}</b>
              <div v-if="f.userId" class="muted small">ID {{ f.userId }}</div>
            </td>
            <td>
              <span class="tag" :class="'cat-' + f.category">{{ catLabel(f.category) }}</span>
            </td>
            <td class="cell">
              <div class="title">{{ f.title }}</div>
              <div class="body" :class="{ 'is-open': isOpen(f.id) }">{{ f.bodyMd }}</div>
              <button v-if="isLong(f)" type="button" class="linkbtn" @click="toggle(f.id)">
                {{ isOpen(f.id) ? '收起' : '展开全文' }}
              </button>
              <div v-if="f.contact" class="muted small contact">
                联系：
                <a v-if="isEmail(f.contact)" :href="'mailto:' + f.contact">{{ f.contact }}</a>
                <span v-else>{{ f.contact }}</span>
              </div>
            </td>
            <td>
              <span class="tag" :class="statusClass(f.status)">{{ statusLabel(f.status) }}</span>
            </td>
            <td class="muted small nowrap">{{ fmtTime(f.createdAt) }}</td>
            <td class="acts">
              <button
                type="button"
                class="btn ghost sm"
                :disabled="busy === f.id || f.status === 'DONE'"
                @click="setStatus(f, 'DONE')"
              >
                已处理
              </button>
              <button
                type="button"
                class="btn ghost sm"
                :disabled="busy === f.id || f.status === 'IGNORED'"
                @click="setStatus(f, 'IGNORED')"
              >
                忽略
              </button>
              <button
                type="button"
                class="btn ghost sm"
                :disabled="busy === f.id || f.status === 'OPEN'"
                @click="setStatus(f, 'OPEN')"
              >
                重开
              </button>
            </td>
          </tr>
          <tr v-if="!rows.length">
            <td colspan="7" class="empty muted">{{ emptyHint }}</td>
          </tr>
        </tbody>
      </table>
    </div>
  </div>
</template>

<script setup lang="ts">
import { computed, onMounted, ref } from 'vue'
import { http } from '../api'
import { fmtTime } from '../utils/time'

type Row = {
  id: number
  userId?: number | null
  username?: string | null
  displayName?: string | null
  category: string
  title: string
  bodyMd: string
  contact?: string | null
  status: string
  createdAt: string
}

const CATEGORIES = [
  { value: 'BUG', label: '缺陷 / 报错' },
  { value: 'FEATURE', label: '功能建议' },
  { value: 'CONTENT', label: '内容问题' },
  { value: 'ACCOUNT', label: '账号相关' },
  { value: 'OTHER', label: '其它' },
]

const CAT_LABEL: Record<string, string> = Object.fromEntries(CATEGORIES.map((c) => [c.value, c.label]))
const STATUS_LABEL: Record<string, string> = { OPEN: '待处理', DONE: '已处理', IGNORED: '已忽略' }

const chips = [
  { value: '', label: '全部' },
  { value: 'OPEN', label: '待处理' },
  { value: 'DONE', label: '已处理' },
  { value: 'IGNORED', label: '已忽略' },
]

const rows = ref<Row[]>([])
const counts = ref<Record<string, number>>({ all: 0, open: 0, done: 0, ignored: 0 })
const statusFilter = ref('')
const category = ref('')
const keyword = ref('')
const loading = ref(true)
const error = ref('')
const busy = ref(0)
const expanded = ref<number[]>([])

const dirty = computed(() => !!(statusFilter.value || category.value || keyword.value.trim()))
const emptyHint = computed(() => (dirty.value ? '没有符合条件的反馈，换个筛选或关键词试试' : '还没有收到反馈'))

function chipCount(value: string) {
  if (!value) return counts.value.all ?? 0
  return counts.value[value.toLowerCase()] ?? 0
}

async function load() {
  loading.value = true
  error.value = ''
  try {
    const { data } = await http.get('/admin/feedback', {
      params: {
        limit: 200,
        status: statusFilter.value || undefined,
        category: category.value || undefined,
        q: keyword.value.trim() || undefined,
      },
    })
    // 后端返回 { items, counts }；旧版只有数组，为滚动发布留一层兼容
    if (Array.isArray(data)) {
      rows.value = data
    } else {
      rows.value = data?.items || []
      counts.value = { ...counts.value, ...(data?.counts || {}) }
    }
  } catch (e: any) {
    error.value = e?.message || '加载失败，请确认账号有管理员权限'
    rows.value = []
  } finally {
    loading.value = false
  }
}

function reload() {
  expanded.value = []
  void load()
}

function pickStatus(value: string) {
  statusFilter.value = value
  reload()
}

function reset() {
  statusFilter.value = ''
  category.value = ''
  keyword.value = ''
  reload()
}

async function setStatus(row: Row, status: string) {
  if (busy.value) return
  busy.value = row.id
  error.value = ''
  try {
    await http.post(`/admin/feedback/${row.id}/status`, { status })
    // 只改本地这一行再补一次统计，避免整表重拉导致展开态与滚动位置被重置
    const prev = row.status
    row.status = status
    adjustCounts(prev, status, row.id)
  } catch (e: any) {
    error.value = e?.message || '更新失败'
  } finally {
    busy.value = 0
  }
}

function adjustCounts(from: string, to: string, id: number) {
  const key = (s: string): string => ({ OPEN: 'open', DONE: 'done', IGNORED: 'ignored' })[s] || ''
  const a = key(from)
  const b = key(to)
  if (a && counts.value[a]) counts.value[a] = Math.max(0, counts.value[a] - 1)
  if (b) counts.value[b] = (counts.value[b] ?? 0) + 1
  // 当前正按某个状态筛选，改完就不符合筛选条件了，直接从列表里摘掉
  if (statusFilter.value && statusFilter.value !== to) {
    rows.value = rows.value.filter((r) => r.id !== id)
  }
}

function catLabel(c: string) {
  return CAT_LABEL[c] || c || '其它'
}
function statusLabel(s: string) {
  return STATUS_LABEL[s] || s
}
function statusClass(s: string) {
  return s === 'DONE' ? 'is-done' : s === 'IGNORED' ? 'is-ignored' : 'is-open'
}
function who(f: Row) {
  return f.displayName || f.username || (f.userId ? `用户 ${f.userId}` : '匿名')
}
function isEmail(s: string) {
  return /^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(s)
}
function isLong(f: Row) {
  return (f.bodyMd || '').length > 80 || (f.bodyMd || '').includes('\n')
}
function isOpen(id: number) {
  return expanded.value.includes(id)
}
function toggle(id: number) {
  expanded.value = isOpen(id) ? expanded.value.filter((x) => x !== id) : [...expanded.value, id]
}

onMounted(() => {
  void load()
})
</script>

<style scoped>
.toolbar {
  align-items: center;
}
.grow {
  flex: 1 1 auto;
}
.chip {
  display: inline-flex;
  align-items: center;
  gap: 6px;
  padding: 0.35rem 0.7rem;
  border: 1px solid var(--line);
  border-radius: 999px;
  background: var(--panel);
  color: var(--muted);
  font: inherit;
  font-size: 0.86rem;
  cursor: pointer;
  transition: border-color 160ms ease, color 160ms ease, background-color 160ms ease;
}
.chip:hover {
  border-color: var(--brand);
  color: var(--brand);
}
.chip.on {
  border-color: var(--brand);
  background: color-mix(in srgb, var(--brand) 12%, var(--panel));
  color: var(--brand);
}
.chip__n {
  font-variant-numeric: tabular-nums;
  font-weight: 600;
}
.cat {
  width: 8.5rem;
}
.search {
  width: 15rem;
}
.small {
  font-size: 0.78rem;
  line-height: 1.5;
}
.nowrap {
  white-space: nowrap;
}
.cell {
  max-width: 34rem;
}
.title {
  font-weight: 600;
  line-height: 1.5;
}
.body {
  margin-top: 2px;
  color: var(--muted);
  line-height: 1.55;
  white-space: pre-wrap;
  display: -webkit-box;
  -webkit-box-orient: vertical;
  -webkit-line-clamp: 2;
  overflow: hidden;
}
.body.is-open {
  display: block;
  -webkit-line-clamp: unset;
  overflow: visible;
}
.linkbtn {
  margin-top: 2px;
  padding: 0;
  border: 0;
  background: none;
  color: var(--brand);
  font: inherit;
  font-size: 0.78rem;
  cursor: pointer;
}
.linkbtn:hover {
  text-decoration: underline;
}
.contact {
  margin-top: 4px;
}
.acts {
  display: flex;
  flex-wrap: wrap;
  gap: 0.35rem;
}
/* 列宽按下表内容定死：状态/时间/处理三列不参与「按内容伸缩」，
   否则正文一长，状态标签就被推到列的左边缘、和表头差出半屏 */
.table th:nth-child(1), .table td:nth-child(1) { width: 3.5rem; }
.table th:nth-child(2), .table td:nth-child(2) { width: 7.5rem; }
.table th:nth-child(3), .table td:nth-child(3) { width: 6.5rem; }
.table th:nth-child(5), .table td:nth-child(5) { width: 5.5rem; }
.table th:nth-child(6), .table td:nth-child(6) { width: 8.5rem; }
.table th:nth-child(7), .table td:nth-child(7) { width: 13rem; }
.btn.sm {
  padding: 0.25rem 0.5rem;
  font-size: 0.8rem;
}
/* 标签自己带语义底色，边框统一去掉灰线；待处理跟暖色软底配套用暖调描边 */
.tag.cat-BUG {
  border-color: transparent;
  background: color-mix(in srgb, var(--danger) 14%, var(--panel));
  color: var(--danger);
}
.tag.cat-FEATURE {
  border-color: transparent;
  background: color-mix(in srgb, var(--brand) 14%, var(--panel));
  color: var(--brand);
}
.tag.cat-CONTENT {
  border-color: transparent;
  background: color-mix(in srgb, var(--warn) 16%, var(--panel));
  color: var(--warn);
}
.tag.cat-ACCOUNT {
  border-color: transparent;
  background: var(--tag-bg);
  color: var(--ink);
}
.tag.cat-OTHER {
  border-color: transparent;
  background: var(--tag-bg);
  color: var(--muted);
}
.tag.is-open {
  border-color: var(--card-warn-border);
  background: var(--tag-draft-bg);
  color: var(--warn);
}
.tag.is-done {
  border-color: transparent;
  background: var(--tag-pub-bg);
  color: var(--ok);
}
.tag.is-ignored {
  border-color: transparent;
  background: var(--tag-bg);
  color: var(--muted);
}
.empty {
  padding: 1.6rem 0;
  text-align: center;
}

@media (max-width: 860px) {
  .search {
    width: 100%;
  }
  .cat {
    width: 100%;
  }
  .cell {
    max-width: none;
  }
  /* 窄屏不让表格把每列压成「一行一个字」：面板内部横向滚动，页面本身不出现横向滚动条 */
  .panel {
    overflow-x: auto;
  }
  .table {
    min-width: 54rem;
  }
}
</style>
