<template>
  <div>
    <h2 style="font-family:var(--serif);margin-top:0">章节审核</h2>
    <p class="muted">工作流：草稿 → 提交审核 → 发布 / 驳回；MVP-12 缺来源/授权/版本不可提交或发布</p>
    <div class="toolbar">
      <select class="select" style="max-width:180px" v-model="status" @change="load">
        <option value="">全部</option>
        <option value="DRAFT">草稿</option>
        <option value="PENDING_REVIEW">待审核</option>
        <option value="REJECTED">已驳回</option>
        <option value="PUBLISHED">已发布</option>
      </select>
      <button class="btn ghost" :disabled="loading" @click="load">刷新</button>
    </div>
    <p v-if="error" class="err">{{ error }}</p>
    <p v-if="loading" class="muted">加载中…</p>
    <div v-else class="panel">
      <table class="table">
        <thead>
          <tr>
            <th>ID</th><th>课程</th><th>标题</th><th>状态</th><th>来源元数据</th><th>操作</th>
          </tr>
        </thead>
        <tbody>
          <tr v-for="l in lessons" :key="l.id">
            <td>{{ l.id }}</td>
            <td>{{ l.courseTitle }}</td>
            <td>{{ l.title }}<div class="muted">{{ l.slug }}</div></td>
            <td><span class="tag" :class="statusClass(l.status)">{{ l.status }}</span></td>
            <td>
              <div class="muted">版本 {{ l.contentVersion || '-' }}</div>
              <div class="muted">来源 {{ l.sourceUrl || '缺失' }}</div>
              <div class="muted">授权 {{ l.licenseInfo || '缺失' }}</div>
              <div class="muted">审核 {{ l.reviewer || '-' }} {{ l.reviewedAt || '' }}</div>
            </td>
            <td>
              <button class="btn ghost" @click="openEdit(l.id)">编辑</button>
              <button
                v-if="l.status === 'DRAFT' || l.status === 'REJECTED'"
                class="btn ghost"
                :disabled="!l.publishable || busyId === l.id"
                @click="submitReview(l.id)"
              >提交审核</button>
              <button
                v-if="l.status === 'PENDING_REVIEW' || l.status === 'DRAFT'"
                class="btn"
                :disabled="!l.publishable || busyId === l.id"
                @click="publish(l.id)"
              >发布</button>
              <button
                v-if="l.status === 'PENDING_REVIEW'"
                class="btn warn"
                :disabled="busyId === l.id"
                @click="reject(l.id)"
              >驳回</button>
              <button
                v-if="l.status === 'PUBLISHED'"
                class="btn ghost"
                :disabled="busyId === l.id"
                @click="unpublish(l.id)"
              >下架</button>
              <div v-if="!l.publishable && l.status !== 'PUBLISHED'" class="err" style="font-size:0.8rem;margin-top:0.3rem">元数据不完整</div>
            </td>
          </tr>
          <tr v-if="!lessons.length">
            <td colspan="6" class="muted">暂无章节</td>
          </tr>
        </tbody>
      </table>
    </div>

    <div v-if="editId" class="panel">
      <h3 style="margin-top:0">编辑章节 #{{ editId }}</h3>
      <div class="form-col wide">
        <label class="field"><span>标题</span><input class="input" v-model="editForm.title" placeholder="章节标题" /></label>
        <label class="field"><span>来源 URL</span><input class="input" v-model="editForm.sourceUrl" placeholder="https://…" /></label>
        <label class="field"><span>授权信息</span><input class="input" v-model="editForm.licenseInfo" placeholder="如 CC BY-NC 4.0 / 自撰" /></label>
        <label class="field"><span>内容版本</span><input class="input" v-model="editForm.contentVersion" placeholder="如 0.1.0" /></label>

        <div class="toolbar" style="justify-content:space-between;margin-top:0.5rem">
          <strong>内容块</strong>
          <div class="toolbar" style="margin:0">
            <select class="select" style="max-width:140px" v-model="addType">
              <option value="PARAGRAPH">段落</option>
              <option value="CODE">代码</option>
              <option value="TIP">提示</option>
              <option value="TABLE">表格</option>
              <option value="LINK">外链</option>
            </select>
            <button class="btn ghost" type="button" @click="addBlock">添加块</button>
          </div>
        </div>

        <div v-for="(b, idx) in editBlocks" :key="idx" class="block-editor">
          <div class="toolbar" style="margin-bottom:0.4rem">
            <span class="tag">{{ idx + 1 }}. {{ b.blockType }}</span>
            <button class="btn ghost" type="button" :disabled="idx === 0" @click="moveBlock(idx, -1)">上移</button>
            <button class="btn ghost" type="button" :disabled="idx === editBlocks.length - 1" @click="moveBlock(idx, 1)">下移</button>
            <button class="btn warn" type="button" @click="editBlocks.splice(idx, 1)">删除</button>
          </div>
          <input v-if="b.blockType !== 'PARAGRAPH'" class="input" v-model="b.title" placeholder="标题（可选）" />
          <input v-if="b.blockType === 'CODE'" class="input" v-model="b.language" placeholder="语言，如 java" />
          <input v-if="b.blockType === 'LINK'" class="input" v-model="b.externalUrl" placeholder="外链 URL（必填）" />
          <textarea
            class="textarea"
            v-model="b.bodyMd"
            :rows="b.blockType === 'CODE' || b.blockType === 'TABLE' ? 6 : 3"
            :placeholder="bodyPlaceholder(b.blockType)"
          />
        </div>
        <p v-if="!editBlocks.length" class="muted">暂无内容块，可添加段落 / 代码 / 提示 / 表格 / 外链</p>

        <div class="toolbar">
          <button class="btn" :disabled="saving" @click="saveEdit">保存元数据与内容块</button>
          <button class="btn ghost" @click="editId = null">关闭</button>
        </div>
      </div>
    </div>

    <div class="panel">
      <h3 style="margin-top:0">新建草稿章节</h3>
      <div class="form-col">
        <label class="field"><span>课程 ID</span><input class="input" v-model.number="draft.courseId" type="number" placeholder="如 1" /></label>
        <label class="field"><span>slug</span><input class="input" v-model="draft.slug" placeholder="英文短横线，如 maven-basics" /></label>
        <label class="field"><span>标题</span><input class="input" v-model="draft.title" placeholder="章节标题" /></label>
        <label class="field"><span>来源 URL</span><input class="input" v-model="draft.sourceUrl" placeholder="https://…" /></label>
        <label class="field"><span>授权信息</span><input class="input" v-model="draft.licenseInfo" placeholder="如 CC BY-NC 4.0 / 自撰" /></label>
        <label class="field"><span>正文段落</span><textarea class="textarea" v-model="draft.bodyMd" placeholder="首段正文（Markdown）" rows="4" /></label>
        <button class="btn" :disabled="creating" @click="create">创建草稿</button>
      </div>
    </div>
  </div>
</template>

<script setup lang="ts">
import { onMounted, reactive, ref } from 'vue'
import { http } from '../api'

type BlockDraft = {
  blockType: string
  language?: string
  title?: string
  bodyMd?: string
  externalUrl?: string
}

const lessons = ref<any[]>([])
const status = ref('DRAFT')
const error = ref('')
const loading = ref(false)
const busyId = ref<number | null>(null)
const creating = ref(false)
const saving = ref(false)
const editId = ref<number | null>(null)
const addType = ref('PARAGRAPH')
const editBlocks = ref<BlockDraft[]>([])
const editForm = reactive({
  title: '',
  sourceUrl: '',
  licenseInfo: '',
  contentVersion: '0.1.0',
})
const draft = reactive({
  courseId: 1,
  slug: '',
  title: '',
  sourceUrl: '',
  licenseInfo: '演示内容·待审核',
  contentVersion: '0.1.0',
  bodyMd: '',
})

function bodyPlaceholder(type: string) {
  if (type === 'TABLE') return '| 列1 | 列2 |\n| --- | --- |\n| a | b |'
  if (type === 'CODE') return '代码正文'
  if (type === 'LINK') return '链接说明文字'
  if (type === 'TIP') return '提示内容'
  return '段落 Markdown / 纯文本'
}

function addBlock() {
  editBlocks.value.push({
    blockType: addType.value,
    language: addType.value === 'CODE' ? 'java' : '',
    title: '',
    bodyMd: '',
    externalUrl: '',
  })
}

function moveBlock(idx: number, delta: number) {
  const to = idx + delta
  if (to < 0 || to >= editBlocks.value.length) return
  const arr = editBlocks.value.slice()
  const tmp = arr[idx]
  arr[idx] = arr[to]
  arr[to] = tmp
  editBlocks.value = arr
}

async function openEdit(id: number) {
  error.value = ''
  try {
    const { data } = await http.get(`/admin/lessons/${id}`)
    const lesson = data.lesson || {}
    const blocks = data.blocks || []
    editId.value = id
    editForm.title = lesson.title || ''
    editForm.sourceUrl = lesson.source_url || lesson.sourceUrl || ''
    editForm.licenseInfo = lesson.license_info || lesson.licenseInfo || ''
    editForm.contentVersion = lesson.content_version || lesson.contentVersion || '0.1.0'
    editBlocks.value = blocks.map((b: any) => ({
      blockType: b.block_type || b.blockType || 'PARAGRAPH',
      language: b.language || '',
      title: b.title || '',
      bodyMd: b.body_md || b.bodyMd || '',
      externalUrl: b.external_url || b.externalUrl || '',
    }))
  } catch (e: any) {
    error.value = e?.message || '加载章节失败'
  }
}

async function saveEdit() {
  if (!editId.value) return
  saving.value = true
  error.value = ''
  try {
    await http.put(`/admin/lessons/${editId.value}`, {
      ...editForm,
      blocks: editBlocks.value,
    })
    await load()
  } catch (e: any) {
    error.value = e?.message || '保存失败'
  } finally {
    saving.value = false
  }
}

async function load() {
  error.value = ''
  loading.value = true
  try {
    const { data } = await http.get('/admin/lessons', { params: { status: status.value || undefined } })
    lessons.value = data || []
  } catch (e: any) {
    error.value = e?.message || '加载失败'
  } finally {
    loading.value = false
  }
}

function statusClass(s: string) {
  if (s === 'PUBLISHED') return 'pub'
  if (s === 'PENDING_REVIEW') return 'draft'
  if (s === 'REJECTED') return 'draft'
  return 'draft'
}

async function submitReview(id: number) {
  busyId.value = id
  error.value = ''
  try {
    await http.post(`/admin/lessons/${id}/submit-review`)
    await load()
  } catch (e: any) {
    error.value = e?.message || '提交审核失败'
  } finally {
    busyId.value = null
  }
}

async function reject(id: number) {
  busyId.value = id
  error.value = ''
  try {
    await http.post(`/admin/lessons/${id}/reject`, { reason: '需补充内容或来源' })
    await load()
  } catch (e: any) {
    error.value = e?.message || '驳回失败'
  } finally {
    busyId.value = null
  }
}

async function publish(id: number) {
  busyId.value = id
  try {
    await http.post(`/admin/lessons/${id}/publish`, { reviewer: 'admin' })
    await load()
  } catch (e: any) {
    error.value = e?.message || '发布失败'
  } finally {
    busyId.value = null
  }
}

async function unpublish(id: number) {
  busyId.value = id
  try {
    await http.post(`/admin/lessons/${id}/unpublish`)
    await load()
  } catch (e: any) {
    error.value = e?.message || '下架失败'
  } finally {
    busyId.value = null
  }
}

async function create() {
  creating.value = true
  error.value = ''
  try {
    await http.post('/admin/lessons', draft)
    draft.slug = ''
    draft.title = ''
    draft.bodyMd = ''
    status.value = 'DRAFT'
    await load()
  } catch (e: any) {
    error.value = e?.message || '创建失败'
  } finally {
    creating.value = false
  }
}

onMounted(load)
</script>

<style scoped>
.block-editor {
  border: 1px solid var(--line);
  border-radius: 8px;
  padding: 0.75rem;
  margin-bottom: 0.65rem;
  background: var(--surface-input);
  display: grid;
  gap: 0.45rem;
}
</style>
