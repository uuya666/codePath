<template>
  <div>
    <h2 style="font-family:var(--serif);margin-top:0">题目审核</h2>
    <p class="muted">工作流：草稿 → 提交审核 → 发布 / 驳回；缺来源/授权/版本不可提交或发布</p>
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
          <tr><th>ID</th><th>题目</th><th>难度</th><th>状态</th><th>来源元数据</th><th>操作</th></tr>
        </thead>
        <tbody>
          <tr v-for="p in problems" :key="p.id">
            <td>{{ p.id }}</td>
            <td>{{ p.title }}<div class="muted">{{ p.slug }}</div></td>
            <td>{{ p.difficulty }}</td>
            <td><span class="tag" :class="statusClass(p.status)">{{ p.status }}</span></td>
            <td>
              <div class="muted">版本 {{ p.contentVersion || p.content_version || '-' }}</div>
              <div class="muted">来源 {{ p.sourceUrl || p.source_url || '缺失' }}</div>
              <div class="muted">授权 {{ p.licenseInfo || p.license_info || '缺失' }}</div>
              <div class="muted">审核 {{ p.reviewer || '-' }} {{ p.reviewedAt || p.reviewed_at || '' }}</div>
            </td>
            <td>
              <button class="btn ghost" @click="edit(p)">编辑用例</button>
              <button
                v-if="p.status === 'DRAFT' || p.status === 'REJECTED'"
                class="btn ghost"
                :disabled="!p.publishable || busyId === p.id"
                @click="submitReview(p.id)"
              >提交审核</button>
              <button
                v-if="p.status === 'PENDING_REVIEW' || p.status === 'DRAFT'"
                class="btn"
                :disabled="!p.publishable || busyId === p.id"
                @click="publish(p.id)"
              >发布</button>
              <button
                v-if="p.status === 'PENDING_REVIEW'"
                class="btn warn"
                :disabled="busyId === p.id"
                @click="reject(p.id)"
              >驳回</button>
              <div v-if="!p.publishable && p.status !== 'PUBLISHED'" class="err" style="font-size:0.8rem;margin-top:0.3rem">元数据不完整</div>
            </td>
          </tr>
          <tr v-if="!problems.length">
            <td colspan="6" class="muted">暂无题目</td>
          </tr>
        </tbody>
      </table>
    </div>

    <div class="panel">
      <h3 style="margin-top:0">批量导入（JSON）</h3>
      <p class="muted">须含 sourceUrl / licenseInfo / contentVersion；导入为草稿，不自动发布。mode: create_only | upsert</p>
      <textarea class="textarea" v-model="importJson" rows="10" spellcheck="false" />
      <div class="toolbar" style="margin-top:0.5rem">
        <select class="select" style="max-width:160px" v-model="importMode">
          <option value="create_only">仅新建</option>
          <option value="upsert">新建或更新</option>
        </select>
        <button class="btn" :disabled="importing" @click="runImport">
          {{ importing ? '导入中…' : '导入' }}
        </button>
        <button class="btn ghost" type="button" @click="fillImportSample">填入示例</button>
      </div>
      <pre v-if="importResult" class="muted" style="white-space:pre-wrap;margin-top:0.75rem">{{ importResult }}</pre>
    </div>

    <div class="panel">
      <h3 style="margin-top:0">新建草稿题目</h3>
      <div class="toolbar" style="flex-direction:column;align-items:stretch;max-width:640px">
        <input class="input" v-model="form.slug" placeholder="slug" />
        <input class="input" v-model="form.title" placeholder="标题" />
        <select class="select" v-model="form.difficulty">
          <option>EASY</option>
          <option>MEDIUM</option>
          <option>HARD</option>
        </select>
        <textarea class="textarea" v-model="form.descriptionMd" rows="4" placeholder="题面 Markdown" />
        <textarea class="textarea" v-model="form.hintMd" rows="2" placeholder="提示（仅思路，可选）" />
        <textarea class="textarea" v-model="form.solutionMd" rows="2" placeholder="参考答案说明（可选）" />
        <input class="input" v-model="form.sourceUrl" placeholder="来源 URL" />
        <input class="input" v-model="form.licenseInfo" placeholder="授权信息" />
        <input class="input" v-model="form.contentVersion" placeholder="内容版本" />
        <textarea class="textarea" v-model="form.sampleIn" rows="2" placeholder="样例输入" />
        <textarea class="textarea" v-model="form.sampleOut" rows="2" placeholder="样例输出" />
        <button class="btn" :disabled="creating" @click="create">创建草稿</button>
      </div>
    </div>

    <div v-if="editingId" class="panel">
      <h3 style="margin-top:0">用例 · 题目 #{{ editingId }}</h3>
      <pre class="muted" style="white-space:pre-wrap">{{ JSON.stringify(cases, null, 2) }}</pre>
      <textarea class="textarea" v-model="caseJson" rows="8" placeholder='[{"inputData":"1 2\\n","expectedOutput":"3\\n","sample":true}]' />
      <button class="btn" @click="saveCases">保存用例</button>
      <button class="btn ghost" @click="editingId = null">关闭</button>
    </div>
  </div>
</template>

<script setup lang="ts">
import { onMounted, reactive, ref } from 'vue'
import { http } from '../api'

const problems = ref<any[]>([])
const status = ref('DRAFT')
const error = ref('')
const loading = ref(false)
const busyId = ref<number | null>(null)
const creating = ref(false)
const editingId = ref<number | null>(null)
const cases = ref<any[]>([])
const caseJson = ref('[]')
const form = reactive({
  slug: '',
  title: '',
  difficulty: 'EASY',
  descriptionMd: '',
  hintMd: '',
  solutionMd: '',
  sourceUrl: '',
  licenseInfo: '演示题目·原创',
  contentVersion: '0.1.0',
  sampleIn: '',
  sampleOut: '',
})
const importMode = ref('create_only')
const importJson = ref('')
const importing = ref(false)
const importResult = ref('')

function fillImportSample() {
  importJson.value = JSON.stringify(
    {
      mode: 'create_only',
      problems: [
        {
          slug: 'sum-two-numbers-demo',
          title: '两数之和（导入示例）',
          difficulty: 'EASY',
          descriptionMd: '输入两个整数 a b，输出 a+b。',
          hintMd: '一次读入两个整数后相加。',
          solutionMd: '输出 a+b；注意负数。',
          sourceUrl: 'https://example.com/problems/sum-two',
          licenseInfo: '演示·可再分发',
          contentVersion: '0.1.0',
          timeLimitMs: 2000,
          memoryLimitMb: 256,
          testCases: [
            { inputData: '1 2\n', expectedOutput: '3\n', sample: true },
            { inputData: '10 -3\n', expectedOutput: '7\n', sample: false },
          ],
        },
      ],
    },
    null,
    2,
  )
}

async function runImport() {
  importing.value = true
  error.value = ''
  importResult.value = ''
  try {
    const body = JSON.parse(importJson.value || '{}')
    if (!body.mode) body.mode = importMode.value
    else importMode.value = body.mode
    const { data } = await http.post('/admin/problems/import', body)
    importResult.value = JSON.stringify(data, null, 2)
    status.value = 'DRAFT'
    await load()
  } catch (e: any) {
    error.value = e?.message || '导入失败（请检查 JSON）'
  } finally {
    importing.value = false
  }
}

function statusClass(s: string) {
  if (s === 'PUBLISHED') return 'pub'
  return 'draft'
}

async function load() {
  error.value = ''
  loading.value = true
  try {
    const { data } = await http.get('/admin/problems', { params: { status: status.value || undefined } })
    problems.value = data || []
  } catch (e: any) {
    error.value = e?.message || '加载失败'
  } finally {
    loading.value = false
  }
}

async function submitReview(id: number) {
  busyId.value = id
  error.value = ''
  try {
    await http.post(`/admin/problems/${id}/submit-review`)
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
    await http.post(`/admin/problems/${id}/reject`, { reason: '需补充题面或用例' })
    await load()
  } catch (e: any) {
    error.value = e?.message || '驳回失败'
  } finally {
    busyId.value = null
  }
}

async function publish(id: number) {
  busyId.value = id
  error.value = ''
  try {
    await http.post(`/admin/problems/${id}/publish`, { reviewer: 'admin' })
    await load()
  } catch (e: any) {
    error.value = e?.message || '发布失败'
  } finally {
    busyId.value = null
  }
}

async function create() {
  creating.value = true
  error.value = ''
  try {
    const testCases = form.sampleIn
      ? [{ inputData: form.sampleIn, expectedOutput: form.sampleOut, sample: true }]
      : []
    await http.post('/admin/problems', { ...form, testCases })
    form.slug = ''
    form.title = ''
    form.descriptionMd = ''
    form.hintMd = ''
    form.solutionMd = ''
    form.sampleIn = ''
    form.sampleOut = ''
    status.value = 'DRAFT'
    await load()
  } catch (e: any) {
    error.value = e?.message || '创建失败'
  } finally {
    creating.value = false
  }
}

async function edit(p: any) {
  editingId.value = p.id
  const { data } = await http.get(`/admin/problems/${p.id}/test-cases`)
  cases.value = data || []
  caseJson.value = JSON.stringify(
    (data || []).map((c: any) => ({
      inputData: c.input_data ?? c.inputData,
      expectedOutput: c.expected_output ?? c.expectedOutput,
      sample: c.is_sample ?? c.sample ?? false,
    })),
    null,
    2,
  )
}

async function saveCases() {
  if (!editingId.value) return
  error.value = ''
  try {
    const testCases = JSON.parse(caseJson.value)
    await http.put(`/admin/problems/${editingId.value}`, { testCases })
    await edit({ id: editingId.value })
  } catch (e: any) {
    error.value = e?.message || '保存失败'
  }
}

onMounted(load)
</script>
