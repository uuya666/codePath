<template>
  <div class="page page--narrow">
    <header class="page-head">
      <div>
        <span class="eyebrow"><i class="pip" aria-hidden="true" />求职 · 简历与 JD</span>
        <h1>简历 / JD</h1>
        <p class="sub">保存文本简历与岗位描述；支持关键词匹配与深度 AI 缺口分析</p>
      </div>
    </header>

    <div v-if="!auth.token" class="notice notice--warn">
      请先
      <RouterLink :to="{ path: '/login', query: { redirect: '/resume' } }">登录</RouterLink>
      后管理简历与 JD
    </div>
    <div v-if="error" class="notice notice--err">{{ error }}</div>
    <p v-if="loading && auth.token" class="empty">简历与 JD 加载中…</p>

    <div v-else-if="auth.token" class="grid">
      <section class="panel panel--solid col">
        <div class="section-head">
          <h2>简历</h2>
          <span class="tag plain">{{ resumes.length }} 份</span>
        </div>
        <div class="fields">
          <label class="field">
            <span>标题</span>
            <input class="input" v-model="resumeTitle" placeholder="如：Java 后端简历" />
          </label>
          <label class="field">
            <span>正文</span>
            <textarea class="textarea" v-model="resumeBody" rows="8" placeholder="粘贴简历正文" />
          </label>
        </div>
        <button class="btn" :disabled="busy" @click="saveResume">保存简历</button>

        <div class="items">
          <div v-for="r in resumes" :key="r.id" class="item" :class="{ on: selectedResume === r.id }">
            <div class="item-top">
              <b>{{ r.title }}</b>
              <span v-if="selectedResume === r.id" class="tag">已选</span>
            </div>
            <p class="preview">{{ r.preview }}</p>
            <p v-if="r.objectKey" class="mono key">对象键：{{ r.objectKey }}</p>
            <div class="acts">
              <button class="btn ghost sm" @click="selectedResume = r.id">
                {{ selectedResume === r.id ? '已选中' : '选中匹配' }}
              </button>
              <button class="btn ghost sm" :disabled="busy" @click="parseResume(r.id)">AI 解析</button>
              <button class="btn ghost sm" @click="removeResume(r.id)">删除</button>
            </div>
          </div>
          <p v-if="!resumes.length" class="empty">还没有简历</p>
        </div>
      </section>

      <section class="panel panel--solid col">
        <div class="section-head">
          <h2>JD</h2>
          <span class="tag plain">{{ jds.length }} 条</span>
        </div>
        <div class="fields">
          <label class="field">
            <span>标题</span>
            <input class="input" v-model="jdTitle" placeholder="如：某司 Java 岗" />
          </label>
          <label class="field">
            <span>正文</span>
            <textarea class="textarea" v-model="jdBody" rows="8" placeholder="粘贴 JD 正文" />
          </label>
        </div>
        <button class="btn" :disabled="busy" @click="saveJd">保存 JD</button>

        <div class="items">
          <div v-for="j in jds" :key="j.id" class="item" :class="{ on: selectedJd === j.id }">
            <div class="item-top">
              <b>{{ j.title }}</b>
              <span v-if="selectedJd === j.id" class="tag">已选</span>
            </div>
            <p class="preview">{{ j.preview }}</p>
            <div class="acts">
              <button class="btn ghost sm" @click="selectedJd = j.id">
                {{ selectedJd === j.id ? '已选中' : '选中匹配' }}
              </button>
              <button class="btn ghost sm" @click="removeJd(j.id)">删除</button>
            </div>
          </div>
          <p v-if="!jds.length" class="empty">还没有 JD</p>
        </div>
      </section>
    </div>

    <section v-if="auth.token && !loading" class="block panel match">
      <div class="section-head">
        <h2>匹配分析</h2>
        <span class="tag plain mono">简历 #{{ selectedResume || '-' }} × JD #{{ selectedJd || '-' }}</span>
      </div>
      <div class="match-foot">
        <button class="btn ghost" :disabled="!selectedResume || !selectedJd || busy" @click="runMatch(false)">关键词匹配</button>
        <button class="btn" :disabled="!selectedResume || !selectedJd || busy" @click="runMatch(true)">深度 AI 匹配</button>
        <p v-if="match" class="score">
          得分 <b class="mono">{{ match.score }}</b>
          <span v-if="match.keywordScore != null" class="mono muted">关键词基线 {{ match.keywordScore }}</span>
          <span v-if="match.templateResult" class="tag">模板降级</span>
        </p>
      </div>
      <div v-if="deepAnalysis" class="deep">
        <p v-if="deepAnalysis.summary"><b>摘要</b> {{ deepAnalysis.summary }}</p>
        <div class="deep-grid">
          <div>
            <h3>匹配点</h3>
            <ul>
              <li v-for="(s, i) in deepAnalysis.strengths || []" :key="'s'+i">{{ s }}</li>
            </ul>
          </div>
          <div>
            <h3>缺口</h3>
            <ul>
              <li v-for="(g, i) in deepAnalysis.gaps || []" :key="'g'+i">{{ g }}</li>
            </ul>
          </div>
        </div>
        <div v-if="(match.trainingLinks || []).length" class="train">
          <h3>训练回链</h3>
          <div v-for="(t, i) in match.trainingLinks" :key="'t'+i" class="train-item">
            <b>{{ t.knowledgeName || t.skill }}</b>
            <span class="mono muted">{{ t.knowledgeCode }}</span>
            <div class="acts">
              <RouterLink
                v-for="l in t.lessons || []"
                :key="`${l.courseSlug}/${l.lessonSlug}`"
                class="tag link"
                :to="`/learn/${l.courseSlug}/${l.lessonSlug}`"
              >{{ l.title }}</RouterLink>
              <RouterLink
                v-for="p in t.problems || []"
                :key="p.slug"
                class="tag link"
                :to="`/problems/${p.slug}`"
              >题：{{ p.title }}</RouterLink>
            </div>
          </div>
        </div>
        <details v-if="match.summaryJson" class="disclosure">
          <summary class="muted">原始 JSON</summary>
          <pre class="parse mono">{{ match.summaryJson }}</pre>
        </details>
      </div>
      <p v-else-if="match?.summaryJson" class="mono muted" style="margin-top:12px;font-size:12px">{{ match.summaryJson }}</p>
    </section>

    <section v-if="parsed" class="block panel parsed">
      <div class="section-head">
        <h2>简历解析结果</h2>
        <span class="tag">{{ parsed.templateResult ? '模板降级' : '模型结果' }}</span>
      </div>
      <pre class="parse mono">{{ parsed.parsedJson }}</pre>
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
const loading = ref(false)
const resumes = ref<any[]>([])
const jds = ref<any[]>([])
const resumeTitle = ref('')
const resumeBody = ref('')
const jdTitle = ref('')
const jdBody = ref('')
const selectedResume = ref<number | null>(null)
const selectedJd = ref<number | null>(null)
const match = ref<any>(null)
const deepAnalysis = ref<any>(null)
const parsed = ref<any>(null)

async function load() {
  if (!auth.token) return
  error.value = ''
  loading.value = true
  try {
    const [r, j] = await Promise.all([http.get('/resumes'), http.get('/jds')])
    resumes.value = r.data || []
    jds.value = j.data || []
  } catch (e: any) {
    error.value = e?.message || '加载失败'
  } finally {
    loading.value = false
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
  if (!window.confirm('确定删除这份简历？')) return
  try {
    await http.delete(`/resumes/${id}`)
    if (selectedResume.value === id) selectedResume.value = null
    await load()
  } catch (e: any) {
    error.value = e?.message || '删除简历失败'
  }
}

async function removeJd(id: number) {
  if (!window.confirm('确定删除这条 JD？')) return
  try {
    await http.delete(`/jds/${id}`)
    if (selectedJd.value === id) selectedJd.value = null
    await load()
  } catch (e: any) {
    error.value = e?.message || '删除 JD 失败'
  }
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

async function runMatch(deep: boolean) {
  busy.value = true
  error.value = ''
  deepAnalysis.value = null
  try {
    const { data } = await http.post('/resume-jd-match', {
      resumeId: selectedResume.value,
      jdId: selectedJd.value,
    }, { params: { deep: deep ? 'true' : 'false' } })
    match.value = data
    if (deep) {
      deepAnalysis.value = data?.analysis || null
      if (!deepAnalysis.value && data?.summaryJson) {
        try {
          const parsedSummary = JSON.parse(data.summaryJson)
          deepAnalysis.value = parsedSummary.analysis || parsedSummary
        } catch { /* ignore */ }
      }
    }
  } catch (e: any) {
    error.value = e?.message || '匹配失败'
  } finally {
    busy.value = false
  }
}

onMounted(load)
</script>

<style scoped>
.grid { display: grid; grid-template-columns: repeat(2, minmax(0, 1fr)); gap: 14px; }
.col { padding: 18px 20px 20px; }
.fields { display: grid; gap: 12px; margin-bottom: 14px; }
.field > span { font-size: 12.5px; font-weight: 600; color: var(--ink2); }

.items { margin-top: 18px; display: grid; gap: 0; }
.item {
  padding: 12px 10px;
  margin: 0 -10px;
  border-top: 1px solid var(--line-soft);
  border-radius: var(--radius-sm);
  transition: background 160ms var(--ease), box-shadow 160ms var(--ease);
}
.items .item:first-child { border-top: 0; }
.item.on {
  background: color-mix(in srgb, var(--brand, #1677ff) 8%, transparent);
  box-shadow: inset 0 0 0 1px color-mix(in srgb, var(--brand, #1677ff) 28%, var(--line));
}
.item-top {
  display: flex;
  align-items: center;
  justify-content: space-between;
  gap: 8px;
  flex-wrap: wrap;
}
.item b { font-size: 13.5px; font-weight: 600; color: var(--ink); }
.item .preview {
  margin: 3px 0 0;
  font-size: 12.5px;
  line-height: 1.65;
  color: var(--muted);
  display: -webkit-box;
  -webkit-line-clamp: 2;
  -webkit-box-orient: vertical;
  overflow: hidden;
}
.item .key { margin: 4px 0 0; font-size: 11px; color: var(--faint); }
.acts { display: flex; flex-wrap: wrap; gap: 6px; margin-top: 9px; }

.block { margin-top: 14px; }
.match { padding: 18px 20px 20px; }
.match-foot { display: flex; align-items: center; gap: 12px; flex-wrap: wrap; }
.score { margin: 0; display: flex; align-items: baseline; gap: 10px; flex-wrap: wrap; font-size: 13px; color: var(--ink2); }
.score b { font-size: 20px; letter-spacing: -0.8px; color: var(--ink); }
.score .muted { font-size: 12px; }
.deep { margin-top: 14px; font-size: 13.5px; color: var(--ink2); }
.deep-grid { display: grid; grid-template-columns: repeat(2, minmax(0, 1fr)); gap: 12px; }
.deep h3, .train h3 { margin: 10px 0 6px; font-size: 13px; }
.deep ul { margin: 0; padding-left: 1.1rem; }
.train { margin-top: 8px; }
.train-item { padding: 8px 0; border-top: 1px solid var(--line-soft); }
.train-item .acts { display: flex; flex-wrap: wrap; gap: 6px; margin-top: 6px; }
.tag.link { text-decoration: none; color: var(--brand-ink); }
@media (max-width: 900px) {
  .deep-grid { grid-template-columns: minmax(0, 1fr); }
}

.parsed { padding: 18px 20px 20px; }
.parse {
  margin: 0;
  padding: 12px 14px;
  border: 1px solid var(--line);
  border-radius: var(--radius-sm);
  background: var(--surface-muted);
  font-size: 11.5px;
  line-height: 1.7;
  color: var(--ink2);
  white-space: pre-wrap;
  word-break: break-word;
  max-height: 320px;
  overflow: auto;
}

@media (max-width: 900px) {
  .grid { grid-template-columns: minmax(0, 1fr); }
}
@media (max-width: 680px) {
  .col { padding: 16px; }
}
</style>
