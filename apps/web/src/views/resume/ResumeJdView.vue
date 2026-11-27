<template>
  <div class="content-area" style="max-width:900px;margin:0 auto">
    <h1 style="font-family:var(--font-serif)">简历 / JD</h1>
    <p class="muted">保存文本简历与岗位描述，做关键词匹配（深度 AI 匹配后续）</p>
    <p v-if="!auth.token" class="err">请先登录</p>
    <p v-if="error" class="err">{{ error }}</p>

    <div v-if="auth.token" class="grid">
      <section class="panel">
        <h3>新建简历</h3>
        <input class="input" v-model="resumeTitle" placeholder="标题，如：Java 后端简历" />
        <textarea class="input" v-model="resumeBody" rows="8" placeholder="粘贴简历正文"></textarea>
        <button class="btn" :disabled="busy" @click="saveResume">保存简历</button>
        <div v-for="r in resumes" :key="r.id" class="item">
          <strong>{{ r.title }}</strong>
          <p class="muted">{{ r.preview }}</p>
          <p class="muted" v-if="r.objectKey">对象键：{{ r.objectKey }}</p>
          <button class="btn ghost" @click="selectedResume=r.id">选中匹配</button>
          <button class="btn ghost" :disabled="busy" @click="parseResume(r.id)">AI 解析</button>
          <button class="btn ghost" @click="removeResume(r.id)">删除</button>
        </div>
      </section>

      <section class="panel">
        <h3>新建 JD</h3>
        <input class="input" v-model="jdTitle" placeholder="标题，如：某司 Java 岗" />
        <textarea class="input" v-model="jdBody" rows="8" placeholder="粘贴 JD 正文"></textarea>
        <button class="btn" :disabled="busy" @click="saveJd">保存 JD</button>
        <div v-for="j in jds" :key="j.id" class="item">
          <strong>{{ j.title }}</strong>
          <p class="muted">{{ j.preview }}</p>
          <button class="btn ghost" @click="selectedJd=j.id">选中匹配</button>
          <button class="btn ghost" @click="removeJd(j.id)">删除</button>
        </div>
      </section>
    </div>

    <section v-if="auth.token" class="panel" style="margin-top:1rem">
      <h3>关键词匹配</h3>
      <p class="muted">简历 #{{ selectedResume || '-' }} × JD #{{ selectedJd || '-' }}</p>
      <button class="btn" :disabled="!selectedResume || !selectedJd || busy" @click="runMatch">开始匹配</button>
      <p v-if="match">得分 <strong>{{ match.score }}</strong> · {{ match.summaryJson }}</p>
    </section>

    <section v-if="parsed" class="panel" style="margin-top:1rem">
      <h3>简历解析结果</h3>
      <p class="muted">{{ parsed.templateResult ? '模板降级结果' : '模型结果' }}</p>
      <pre class="parse">{{ parsed.parsedJson }}</pre>
    </section>
  </div>
</template>

<script setup lang="ts">
import { onMounted, ref } from 'vue'
import { http } from '../../api/http'
import { useAuthStore } from '../../stores/auth'

const auth = useAuthStore()
const error = ref('')
const busy = ref(false)
const resumes = ref<any[]>([])
const jds = ref<any[]>([])
const resumeTitle = ref('')
const resumeBody = ref('')
const jdTitle = ref('')
const jdBody = ref('')
const selectedResume = ref<number | null>(null)
const selectedJd = ref<number | null>(null)
const match = ref<any>(null)
const parsed = ref<any>(null)

async function load() {
  if (!auth.token) return
  error.value = ''
  try {
    const [r, j] = await Promise.all([http.get('/resumes'), http.get('/jds')])
    resumes.value = r.data || []
    jds.value = j.data || []
  } catch (e: any) {
    error.value = e?.message || '加载失败'
  }
}

async function saveResume() {
  busy.value = true
  error.value = ''
  try {
    await http.post('/resumes', { title: resumeTitle.value, content: resumeBody.value })
    resumeTitle.value = ''
    resumeBody.value = ''
    await load()
  } catch (e: any) {
    error.value = e?.message || '保存简历失败'
  } finally {
    busy.value = false
  }
}

async function saveJd() {
  busy.value = true
  error.value = ''
  try {
    await http.post('/jds', { title: jdTitle.value, content: jdBody.value })
    jdTitle.value = ''
    jdBody.value = ''
    await load()
  } catch (e: any) {
    error.value = e?.message || '保存 JD 失败'
  } finally {
    busy.value = false
  }
}

async function removeResume(id: number) {
  await http.delete(`/resumes/${id}`)
  await load()
}

async function removeJd(id: number) {
  await http.delete(`/jds/${id}`)
  await load()
}

async function parseResume(id: number) {
  busy.value = true
  error.value = ''
  try {
    const { data } = await http.post(`/resumes/${id}/parse`)
    parsed.value = data
  } catch (e: any) {
    error.value = e?.message || '解析失败'
  } finally {
    busy.value = false
  }
}

async function runMatch() {
  busy.value = true
  error.value = ''
  try {
    const { data } = await http.post('/resume-jd-match', {
      resumeId: selectedResume.value,
      jdId: selectedJd.value,
    })
    match.value = data
  } catch (e: any) {
    error.value = e?.message || '匹配失败'
  } finally {
    busy.value = false
  }
}

onMounted(load)
</script>

<style scoped>
.grid { display: grid; grid-template-columns: 1fr 1fr; gap: 1rem; }
@media (max-width: 800px) { .grid { grid-template-columns: 1fr; } }
.input { display: block; width: 100%; margin: 0.4rem 0 0.75rem; }
.item { border-top: 1px solid #e5e7eb; margin-top: 0.75rem; padding-top: 0.75rem; }
.parse { white-space: pre-wrap; font-size: 0.85rem; background: #f6f7f9; padding: 0.75rem; border-radius: 8px; }
</style>
