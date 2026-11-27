<template>
  <div class="content-area" style="max-width:960px;margin:0 auto">
    <p style="margin:0 0 0.75rem">
      <RouterLink class="linkish" to="/problems">← 返回题库</RouterLink>
    </p>
    <div v-if="loading" class="muted">题目加载中…</div>
    <div v-else-if="error" class="err">{{ error }} <button class="btn ghost" @click="load">重试</button></div>
    <template v-else-if="problem">
      <p class="tag">{{ problem.difficulty }} · {{ problem.timeLimitMs }}ms / {{ problem.memoryLimitMb }}MB</p>
      <h1 style="font-family:var(--font-serif)">{{ problem.title }}</h1>
      <pre class="panel" style="padding:1rem;white-space:pre-wrap;font-family:var(--font-sans)">{{ problem.descriptionMd }}</pre>

      <h3>示例</h3>
      <div v-for="(s, i) in problem.samples" :key="i" class="panel" style="padding:0.85rem;margin-bottom:0.75rem">
        <div><strong>输入</strong><pre>{{ s.input }}</pre></div>
        <div><strong>输出</strong><pre>{{ s.output }}</pre></div>
      </div>

      <div class="toolbar">
        <select class="select" style="max-width:200px" v-model="language" @change="onLanguageChange">
          <option v-for="l in languages" :key="l.id" :value="l.id">{{ l.label }} · {{ l.runtime }}</option>
        </select>
        <button class="btn ghost" type="button" @click="resetTemplate">重置模板</button>
        <button class="btn" :disabled="submitting || !auth.token" @click="submit">
          {{ submitting ? '提交中…' : '提交代码' }}
        </button>
        <span v-if="!auth.token" class="muted">登录后可提交</span>
      </div>
      <div ref="editorEl" class="monaco-host panel" />

      <div class="panel" style="padding:1rem;margin-top:1rem">
        <div class="toolbar" style="margin:0 0 0.5rem;justify-content:space-between">
          <strong>我的提交记录</strong>
          <button class="btn ghost" type="button" :disabled="!auth.token" @click="loadHistory">刷新</button>
        </div>
        <p v-if="!auth.token" class="muted">登录后可查看本题历史提交</p>
        <ul v-else-if="history.length" class="hist">
          <li v-for="h in history" :key="h.submissionId">
            #{{ h.submissionId }} · {{ h.language }} · {{ h.status }}
            <span v-if="h.verdictSummary"> · {{ h.verdictSummary }}</span>
            <span class="muted"> · {{ h.createdAt }}</span>
          </li>
        </ul>
        <p v-else class="muted">暂无提交</p>
      </div>

      <div v-if="status" class="panel" style="padding:1rem;margin-top:1rem">
        <p>
          任务编号：{{ status.submissionId }} · 状态：
          <StatusTag :status="status.status" />
        </p>
        <div v-if="status.status === 'SYSTEM_ERROR'" class="sys-err">
          <strong>判题系统错误</strong>
          <p class="err" style="margin:0.35rem 0 0">{{ status.systemError || '沙箱/调度异常，请稍后重试（非你的代码逻辑错误）' }}</p>
          <button class="btn ghost" style="margin-top:0.5rem" type="button" :disabled="submitting" @click="submit">重新提交</button>
        </div>
        <template v-else>
          <p v-if="status.verdictSummary">
            结论：<StatusTag :status="status.verdictSummary" :text="status.verdictSummary" />
            · 通过 {{ status.passedCount }}/{{ status.totalCount }}
            · 耗时 {{ status.maxTimeMs }}ms · 内存 {{ status.maxMemoryKb }}KB
          </p>
          <ul>
            <li v-for="c in status.cases || []" :key="c.index">
              用例 {{ c.index }}：{{ c.verdict }} · {{ c.timeMs }}ms
              <span v-if="c.message" class="err"> — {{ c.message }}</span>
            </li>
          </ul>
        </template>
      </div>
    </template>
  </div>
</template>

<script setup lang="ts">
import { nextTick, onMounted, onUnmounted, ref, watch } from 'vue'
import { useRoute } from 'vue-router'
import type * as Monaco from 'monaco-editor'
import type { LanguageMeta, ProblemDetail, SubmissionStatus, SubmissionSummary } from '@codepath/api'
import { StatusTag } from '@codepath/ui'
import { api } from '../../api/client'
import { useAuthStore } from '../../stores/auth'

const route = useRoute()
const auth = useAuthStore()
const problem = ref<ProblemDetail | null>(null)
const loading = ref(false)
const error = ref('')
const language = ref('java')
const languages = ref<LanguageMeta[]>([
  { id: 'java', label: 'Java 17', runtime: 'OpenJDK 17' },
  { id: 'cpp', label: 'C++17', runtime: 'g++ C++17' },
  { id: 'python', label: 'Python 3.11', runtime: 'CPython 3.11' },
])

const templates: Record<string, string> = {
  java: `public class Main {
  public static void main(String[] args) {
    // TODO: 读取输入并输出结果
    System.out.println(3);
  }
}`,
  cpp: `#include <bits/stdc++.h>
using namespace std;
int main() {
  // TODO: 读取输入并输出结果
  cout << 3 << endl;
  return 0;
}`,
  python: `# TODO: 读取输入并输出结果
print(3)
`,
}

const code = ref(templates.java)
const submitting = ref(false)
const status = ref<SubmissionStatus | null>(null)
const history = ref<SubmissionSummary[]>([])
let lastSubmitAt = 0
const editorEl = ref<HTMLElement | null>(null)
let editor: Monaco.editor.IStandaloneCodeEditor | null = null
let monacoApi: typeof Monaco | null = null
let timer: number | undefined
let dirty = false

const langMap: Record<string, string> = {
  java: 'java',
  cpp: 'cpp',
  python: 'python',
}

async function ensureEditor() {
  await nextTick()
  if (!editorEl.value) return
  if (!monacoApi) {
    monacoApi = await import('monaco-editor')
  }
  if (!editor) {
    editor = monacoApi.editor.create(editorEl.value, {
      value: code.value,
      language: langMap[language.value] || 'java',
      theme: 'vs-dark',
      automaticLayout: true,
      minimap: { enabled: false },
      fontSize: 14,
      fontFamily: 'IBM Plex Mono, ui-monospace, monospace',
    })
    editor.onDidChangeModelContent(() => {
      code.value = editor?.getValue() || ''
      dirty = true
    })
  } else {
    monacoApi.editor.setModelLanguage(editor.getModel()!, langMap[language.value] || 'java')
    editor.setValue(code.value)
  }
}

function onLanguageChange() {
  if (!dirty || confirm('切换语言将加载该语言模板，是否继续？')) {
    resetTemplate()
  }
}

function resetTemplate() {
  code.value = templates[language.value] || templates.java
  dirty = false
  ensureEditor()
}

async function loadMeta() {
  try {
    const data = await api.listLanguages()
    if (Array.isArray(data) && data.length) {
      languages.value = data
    }
  } catch {
    // 使用内置默认
  }
}

async function load() {
  loading.value = true
  error.value = ''
  try {
    await loadMeta()
    problem.value = await api.getProblem(String(route.params.slug))
    dirty = false
    code.value = templates[language.value] || templates.java
    await ensureEditor()
    await loadHistory()
  } catch (e: any) {
    error.value = e?.message || '题目加载失败'
  } finally {
    loading.value = false
  }
}

async function loadHistory() {
  if (!auth.token || !problem.value) {
    history.value = []
    return
  }
  try {
    history.value = await api.listSubmissions({ problemId: problem.value.id, limit: 10 })
  } catch {
    history.value = []
  }
}

async function submit() {
  if (!problem.value) return
  const now = Date.now()
  if (submitting.value || now - lastSubmitAt < 800) {
    error.value = '请勿重复提交，稍候再试'
    return
  }
  lastSubmitAt = now
  code.value = editor?.getValue() || code.value
  submitting.value = true
  error.value = ''
  try {
    const data = await api.submit({
      problemId: problem.value.id,
      language: language.value,
      code: code.value,
    })
    status.value = { submissionId: data.submissionId, status: data.status }
    watchStatus(data.submissionId)
    await loadHistory()
  } catch (e: any) {
    error.value = e?.message || '提交失败'
  } finally {
    submitting.value = false
  }
}

let es: EventSource | null = null

function stopWatch() {
  if (timer) {
    window.clearInterval(timer)
    timer = undefined
  }
  if (es) {
    es.close()
    es = null
  }
}

function watchStatus(id: number) {
  stopWatch()
  const token = auth.token
  if (!token || typeof EventSource === 'undefined') {
    poll(id)
    return
  }
  es = new EventSource(`/api/v1/submissions/${id}/events?access_token=${encodeURIComponent(token)}`)
  es.addEventListener('status', (ev) => {
    try {
      const raw = (ev as MessageEvent).data
      status.value = typeof raw === 'string' ? JSON.parse(raw) : raw
      if (status.value?.status === 'COMPLETED' || status.value?.status === 'SYSTEM_ERROR') {
        stopWatch()
      }
    } catch {
      // ignore
    }
  })
  es.onerror = () => {
    stopWatch()
    poll(id)
  }
}

function poll(id: number) {
  if (timer) window.clearInterval(timer)
  timer = window.setInterval(async () => {
    try {
      status.value = await api.getSubmission(id)
      if (status.value.status === 'COMPLETED' || status.value.status === 'SYSTEM_ERROR') {
        stopWatch()
      }
    } catch {
      // continue
    }
  }, 800)
}

watch(() => route.params.slug, load)
onMounted(load)
onUnmounted(() => {
  stopWatch()
  editor?.dispose()
  editor = null
})
</script>

<style scoped>
.monaco-host {
  height: 360px;
  margin-top: 0.5rem;
  overflow: hidden;
}
.toolbar {
  display: flex;
  flex-wrap: wrap;
  gap: 0.6rem;
  align-items: center;
  margin: 0.75rem 0 0.35rem;
}
.sys-err {
  margin-top: 0.5rem;
  padding: 0.75rem;
  border-radius: 8px;
  border: 1px solid #e2b4b4;
  background: #fff5f5;
}
.hist { margin: 0; padding-left: 1.1rem; }
.hist li { margin: 0.25rem 0; font-size: 0.9rem; }
</style>
