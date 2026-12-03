<template>
  <div class="page page--narrow">
    <JudgeTabs />
    <RouterLink class="crumb" to="/problems">
      <AppIcon name="arrow-left" :size="13" />
      题库
    </RouterLink>
    <p v-if="fromCamp" class="notice notice--info camp-back">
      正在完成集训营任务。
      <RouterLink :to="`/camps/${fromCamp}`">返回集训营</RouterLink>
    </p>
    <p v-if="loading" class="empty">题目加载中…</p>
    <div v-else-if="notFound" class="panel not-found">
      <h1>题目不存在</h1>
      <p class="sub">链接可能无效，或题目尚未发布。</p>
      <RouterLink class="btn ghost" to="/problems">返回题库</RouterLink>
      <RouterLink class="btn ghost" to="/practice">练习沙箱</RouterLink>
    </div>
    <div v-else-if="error && !problem" class="notice notice--err">
      <div class="row">
        <span>{{ error }}</span>
        <button class="btn ghost sm" @click="load">重试</button>
      </div>
    </div>

    <template v-else-if="problem">
      <header class="page-head">
        <div>
          <h1>{{ problem.title }}</h1>
          <p class="sub mono">
            <span class="diff-tag" :data-d="problem.difficulty">{{ diffLabel(problem.difficulty) }}</span>
            {{ problem.slug }} · 时间限制 {{ problem.timeLimitMs }}ms · 内存 {{ problem.memoryLimitMb }}MB
          </p>
        </div>
        <div class="page-actions">
          <RouterLink class="btn ghost" to="/practice">练习沙箱</RouterLink>
          <RouterLink class="btn ghost" to="/submissions">提交记录</RouterLink>
        </div>
      </header>

      <section class="panel panel--solid block">
        <h2 class="block-t">题目描述</h2>
        <div class="desc prose-md" v-html="renderProblemMd(problem.descriptionMd || '')" />
      </section>

      <section v-if="problem.hintMd || problem.solutionMd" class="block help-block">
        <details v-if="problem.hintMd" class="panel panel--solid help-panel">
          <summary>提示 · 仅思路不给代码</summary>
          <div class="desc prose-md" v-html="renderProblemMd(problem.hintMd || '')" />
        </details>
        <details v-if="problem.solutionMd" class="panel panel--solid help-panel">
          <summary>参考答案</summary>
          <div class="desc prose-md" v-html="renderProblemMd(problem.solutionMd || '')" />
        </details>
      </section>

      <section class="block">
        <div class="section-head">
          <h2>示例</h2>
          <span class="tag plain">{{ problem.samples?.length || 0 }} 组</span>
        </div>
        <div class="samples">
          <div v-for="(s, i) in problem.samples" :key="i" class="panel panel--solid sample">
            <div class="srow">
              <span class="k">输入</span>
              <pre>{{ s.input }}</pre>
            </div>
            <div class="srow">
              <span class="k">输出</span>
              <pre>{{ s.output }}</pre>
            </div>
          </div>
        </div>
      </section>

      <section class="block">
        <div class="editor-card panel panel--solid">
          <div class="runbar">
            <AppSelect
              v-model="language"
              class="lang"
              :options="languageOptions"
              aria-label="编程语言"
              @change="onLanguageChange"
            />
            <button class="btn ghost" type="button" @click="resetTemplate">重置模板</button>
            <button
              v-if="plugins.isEnabled('tool-format')"
              class="btn ghost"
              type="button"
              @click="formatCode"
            >格式化</button>
            <div v-if="plugins.isEnabled('tool-snippets') && snippets.length" class="snip">
              <AppSelect
                v-model="snippetId"
                :options="snippetOptions"
                aria-label="插入代码片段"
              />
              <button class="btn ghost" type="button" :disabled="!snippetId" @click="insertSnippet">插入片段</button>
            </div>
            <span v-if="!auth.token" class="hint">登录后可提交</span>
            <span v-else-if="dirty" class="hint draft">已存草稿</span>
            <button
              class="btn submit"
              type="button"
              :disabled="submitting || !auth.token"
              title="Ctrl/⌘ + Enter"
              @click="submit"
            >
              {{ submitting ? '提交中…' : '提交代码' }}
              <kbd v-if="!submitting && auth.token" class="run-kbd" aria-hidden="true">
                <span class="run-kbd__key">{{ modKey }}</span>
                <span class="run-kbd__key">
                  <svg viewBox="0 0 16 16" width="10" height="10" fill="none" stroke="currentColor" stroke-width="1.7" stroke-linecap="round" stroke-linejoin="round">
                    <path d="M13.2 3.1v4.3a2 2 0 0 1-2 2H3.6" />
                    <path d="M6.4 6.5 3.4 9.4l3 2.9" />
                  </svg>
                </span>
              </kbd>
            </button>
          </div>
          <div ref="editorEl" class="monaco-host" />
        </div>
        <div v-if="error" class="notice notice--err submit-err">
          <div class="row">
            <span>{{ error }}</span>
            <button class="btn ghost sm" type="button" @click="error = ''">知道了</button>
          </div>
        </div>
      </section>

      <section class="block">
        <div class="section-head">
          <h2>我的提交记录</h2>
          <button class="btn ghost sm" type="button" :disabled="!auth.token" @click="loadHistory">刷新</button>
        </div>
        <div class="panel panel--solid history">
          <p v-if="!auth.token" class="empty">
            <RouterLink :to="{ path: '/login', query: { redirect: route.fullPath } }">登录</RouterLink>
            后可查看本题历史提交
          </p>
          <ul v-else-if="history.length" class="hist">
            <li
              v-for="h in history"
              :key="h.submissionId"
              class="hist-row"
              :class="{ on: status?.submissionId === h.submissionId }"
              role="button"
              tabindex="0"
              @click="openSubmission(h.submissionId)"
              @keydown.enter.prevent="openSubmission(h.submissionId)"
            >
              <span class="mono id">#{{ h.submissionId }}</span>
              <span class="mono">{{ h.language }}</span>
              <span class="verdict" :data-v="histVerdictKey(h)">{{ histVerdictLabel(h) }}</span>
              <span class="mono time">{{ h.createdAt }}</span>
            </li>
          </ul>
          <p v-else class="empty">
            暂无提交。写好代码后点上方提交，或先去
            <RouterLink to="/practice">练习沙箱</RouterLink>
            热身。
          </p>
        </div>
      </section>

      <section v-if="status" class="block">
        <div class="section-head">
          <h2>判题结果</h2>
          <StatusTag :status="status.status" />
        </div>
        <div class="panel panel--solid result">
          <p class="result-line">
            任务 <span class="mono">#{{ status.submissionId }}</span> · 状态
            <StatusTag :status="status.status" />
          </p>

          <div v-if="status.status === 'SYSTEM_ERROR'" class="notice notice--err">
            <b>判题系统错误</b>
            <p class="sys">{{ status.systemError || '沙箱/调度异常，请稍后重试（非你的代码逻辑错误）' }}</p>
            <button class="btn ghost sm" type="button" :disabled="submitting" @click="submit">重新提交</button>
          </div>

          <template v-else>
            <p v-if="status.verdictSummary" class="result-line">
              结论 <StatusTag :status="status.verdictSummary" :text="status.verdictSummary" />
              <span class="mono sep">·</span>通过 {{ status.passedCount }}/{{ status.totalCount }}
              <span class="mono sep">·</span>耗时 {{ status.maxTimeMs }}ms
              <span class="mono sep">·</span>内存 {{ status.maxMemoryKb }}KB
            </p>
            <ul v-if="status.cases?.length" class="cases">
              <li v-for="c in status.cases" :key="c.index">
                <span class="mono">用例 {{ c.index }}</span>
                <span class="verdict">{{ c.verdict }}</span>
                <span class="mono muted">{{ c.timeMs }}ms</span>
                <span v-if="c.message" class="err msg">{{ c.message }}</span>
              </li>
            </ul>
            <div v-if="canAddMistake" class="mistake-act">
              <button class="btn ghost sm" type="button" :disabled="addingMistake" @click="() => addMistake(false)">
                {{ addingMistake ? '加入中…' : (mistakeAdded ? '已加入错题本' : '加入错题本') }}
              </button>
              <RouterLink v-if="mistakeAdded" class="btn ghost sm" to="/mistakes">查看错题本 →</RouterLink>
            </div>
            <div v-if="fromCamp && isAc" class="mistake-act camp-done">
              <span class="ok-text">本题已通过，可计入集训营进度。</span>
              <RouterLink class="btn sm" :to="`/camps/${fromCamp}`">返回集训营继续 →</RouterLink>
            </div>
          </template>
        </div>
      </section>
    </template>
  </div>
</template>

<script setup lang="ts">
import { computed, nextTick, onMounted, onUnmounted, ref, watch } from 'vue'
import { storeToRefs } from 'pinia'
import AppIcon from '../../components/AppIcon.vue'
import AppSelect from '../../components/AppSelect.vue'
import JudgeTabs from '../../components/judge/JudgeTabs.vue'
import { useRoute, useRouter } from 'vue-router'
import type * as Monaco from 'monaco-editor'
import type { LanguageMeta, ProblemDetail, SubmissionStatus, SubmissionSummary } from '@codepath/api'
import { StatusTag } from '@codepath/ui'
import { api } from '../../api/client'
import { http } from '../../api/http'
import { renderProblemMd } from '../../utils/problemMd'
import { useAuthStore } from '../../stores/auth'
import { usePluginsStore } from '../../stores/plugins'
import { useThemeStore } from '../../stores/theme'
import { GLASS_THEME, formatByLanguage, languageSnippets, registerGlassThemes } from '../../lib/editorPlugins'

const route = useRoute()
const router = useRouter()
const auth = useAuthStore()
const plugins = usePluginsStore()
const { isDark } = storeToRefs(useThemeStore())
function monacoTheme() {
  return isDark.value ? GLASS_THEME.dark : GLASS_THEME.light
}
const problem = ref<ProblemDetail | null>(null)
const loading = ref(false)
const notFound = ref(false)
const error = ref('')
const fromCamp = computed(() =>
  typeof route.query.fromCamp === 'string' && route.query.fromCamp.trim()
    ? route.query.fromCamp.trim()
    : '',
)

const isAc = computed(() => {
  if (!status.value || status.value.status !== 'COMPLETED') return false
  return String(status.value.verdictSummary || '').toUpperCase() === 'AC'
})
const LANG_KEY = 'codepath.judge.language'
const DRAFT_KEY = 'codepath.judge.problemDrafts'
/** 提交快捷键的修饰键按平台显示：mac 用 ⌘，其余用 Ctrl */
const IS_MAC = /Mac|iPhone|iPad|iPod/i.test(navigator.platform || navigator.userAgent)
const modKey = IS_MAC ? '⌘' : 'Ctrl'
type DraftBag = { code: string; dirty?: boolean }
const savedLang = (() => {
  try {
    return localStorage.getItem(LANG_KEY) || 'java'
  } catch {
    return 'java'
  }
})()
const language = ref(savedLang)
let lastLang = language.value
const linkCopied = ref(false)
const dirty = ref(false)

function draftSlug() {
  return String(route.params.slug || '')
}

function loadAllDrafts(): Record<string, Record<string, DraftBag>> {
  try {
    const raw = localStorage.getItem(DRAFT_KEY)
    if (!raw) return {}
    const parsed = JSON.parse(raw)
    return parsed && typeof parsed === 'object' ? parsed : {}
  } catch {
    return {}
  }
}

function restoreDraft(slug: string, lang: string): DraftBag | null {
  if (!slug) return null
  const d = loadAllDrafts()[slug]?.[lang]
  if (!d || typeof d.code !== 'string' || !d.code.trim()) return null
  return { code: d.code, dirty: !!d.dirty }
}

function persistDraftFor(lang: string) {
  const slug = draftSlug()
  if (!slug) return
  const src = (editor?.getValue() || code.value || '').slice(0, 120_000)
  if (!src.trim()) return
  try {
    const all = loadAllDrafts()
    const bySlug = { ...(all[slug] || {}) }
    bySlug[lang] = { code: src, dirty: dirty.value }
    all[slug] = bySlug
    /* 最多保留 40 题草稿，避免撑爆 localStorage */
    const keys = Object.keys(all)
    if (keys.length > 40) {
      for (const k of keys.slice(0, keys.length - 40)) delete all[k]
    }
    localStorage.setItem(DRAFT_KEY, JSON.stringify(all))
  } catch {
    /* ignore quota / private mode */
  }
}

function persistDraft() {
  persistDraftFor(language.value)
}

function applyDraftOrTemplate(lang: string) {
  const draft = restoreDraft(draftSlug(), lang)
  if (draft) {
    code.value = draft.code
    dirty.value = true
  } else {
    code.value = buildTemplate(lang || 'java')
    dirty.value = false
  }
  snippetId.value = ''
}

function onBeforeUnload() {
  persistDraft()
}

function onGlobalKeydown(e: KeyboardEvent) {
  if (!(e.ctrlKey || e.metaKey) || e.key !== 'Enter') return
  if (!auth.token || submitting.value || !problem.value) return
  e.preventDefault()
  void submit()
}

function isNotFoundError(e: any) {
  const status = e?.response?.status ?? e?.status
  if (status === 404) return true
  const msg = String(e?.message || '')
  return /不存在|未找到|not\s*found/i.test(msg)
}

const languages = ref<LanguageMeta[]>([
  { id: 'java', label: 'Java 17', runtime: 'OpenJDK 17' },
  { id: 'cpp', label: 'C++17', runtime: 'g++ C++17' },
  { id: 'python', label: 'Python 3.11', runtime: 'CPython 3.11' },
  { id: 'javascript', label: 'JavaScript (Node)', runtime: 'Node.js 12+' },
  { id: 'go', label: 'Go', runtime: 'Go 1.18+' },
  { id: 'rust', label: 'Rust', runtime: 'rustc' },
  { id: 'csharp', label: 'C# (Mono)', runtime: 'Mono mcs' },
  { id: 'kotlin', label: 'Kotlin', runtime: 'Kotlin 1.9 + JVM' },
])

const languageOptions = computed(() => {
  const enabled = new Set(plugins.enabledLanguages.map((p) => p.language))
  const list = languages.value.filter((l) => enabled.size === 0 || enabled.has(l.id as any))
  const src = list.length ? list : languages.value
  return src.map((l) => ({ value: l.id, label: `${l.label} · ${l.runtime}` }))
})
const snippetId = ref('')
const snippets = computed(() => languageSnippets(language.value))
const snippetOptions = computed(() => [
  { value: '', label: '选择片段…' },
  ...snippets.value.map((s) => ({ value: s.id, label: s.label })),
])

function diffLabel(d?: string) {
  return d === 'EASY' ? '简单' : d === 'MEDIUM' ? '中等' : d === 'HARD' ? '困难' : d || '—'
}

function histVerdictKey(h: SubmissionSummary) {
  return (h.verdictSummary || h.status || '').toUpperCase()
}

function histVerdictLabel(h: SubmissionSummary) {
  const v = histVerdictKey(h)
  if (v === 'AC') return '通过'
  if (v === 'WA') return '答案错误'
  if (v === 'TLE') return '超时'
  if (v === 'MLE') return '超内存'
  if (v === 'RE') return '运行错误'
  if (v === 'CE') return '编译错误'
  if (v === 'PENDING' || v === 'RUNNING' || v === 'QUEUED') return '判题中'
  if (v === 'COMPLETED') return h.verdictSummary || '已完成'
  return h.verdictSummary || h.status || '—'
}

function commentBlock(lang: string, lines: string[]): string {
  if (lang === 'python') {
    return lines.map((l) => `# ${l}`).join('\n')
  }
  return ['/*', ...lines.map((l) => ` * ${l}`), ' */'].join('\n')
}

function buildTemplate(lang: string): string {
  const sample = problem.value?.samples?.[0]
  const sampleIn = (sample?.input ?? '').trim()
  const sampleOut = (sample?.output ?? '').trim()
  const hints: string[] = ['从标准输入读取，向标准输出打印结果']
  if (sampleIn) {
    const clipped = sampleIn.length > 120 ? `${sampleIn.slice(0, 120)}…` : sampleIn
    hints.push(`样例输入：${clipped.replace(/\n/g, ' | ')}`)
  }
  if (sampleOut) {
    const clipped = sampleOut.length > 80 ? `${sampleOut.slice(0, 80)}…` : sampleOut
    hints.push(`样例输出：${clipped.replace(/\n/g, ' | ')}`)
  }
  const head = commentBlock(lang, hints)
  if (lang === 'java') {
    return `${head}
import java.util.*;
public class Main {
  public static void main(String[] args) {
    Scanner in = new Scanner(System.in);
    // TODO: 按题意处理输入
    // 参考样例输出形状，勿直接硬编码答案
${sampleOut ? `    // System.out.println(${JSON.stringify(sampleOut.split('\n')[0])});` : '    // System.out.println(...);'}
  }
}
`
  }
  if (lang === 'cpp') {
    return `${head}
#include <bits/stdc++.h>
using namespace std;
int main() {
  ios::sync_with_stdio(false);
  cin.tie(nullptr);
  // TODO: 按题意处理输入
${sampleOut ? `  // cout << ${JSON.stringify(sampleOut.split('\n')[0])} << endl;` : '  // cout << ... << endl;'}
  return 0;
}
`
  }
  if (lang === 'javascript') {
    return `${head}
const fs = require('fs');
const data = fs.readFileSync(0, 'utf8').trim().split(/\\s+/);
// TODO: 按题意处理 data
${sampleOut ? `// console.log(${JSON.stringify(sampleOut.split('\n')[0])});` : '// console.log(...);'}
`
  }
  if (lang === 'go') {
    return `${head}
package main

import (
  "bufio"
  "fmt"
  "os"
)

func main() {
  in := bufio.NewReader(os.Stdin)
  _ = in
  // TODO: 按题意处理输入
${sampleOut ? `\t// fmt.Println(${JSON.stringify(sampleOut.split('\n')[0])})` : '\t// fmt.Println(...)'}
}
`
  }
  if (lang === 'rust') {
    return `${head}
use std::io::{self, BufRead};

fn main() {
    let stdin = io::stdin();
    let mut lines = stdin.lock().lines();
    let _ = lines.next();
    // TODO: 按题意处理输入
${sampleOut ? `    // println!(\"{}\", ${JSON.stringify(sampleOut.split('\n')[0])});` : '    // println!(...);'}
}
`
  }
  if (lang === 'csharp') {
    return `${head}
using System;
using System.Linq;

class MainClass {
  static void Main() {
    var parts = (Console.ReadLine() ?? "").Split((char[])null, StringSplitOptions.RemoveEmptyEntries);
    // TODO: 按题意处理输入
${sampleOut ? `    // Console.WriteLine(${JSON.stringify(sampleOut.split('\n')[0])});` : '    // Console.WriteLine(...);'}
  }
}
`
  }
  if (lang === 'kotlin') {
    return `${head}
fun main() {
  val parts = readLine()?.trim()?.split(Regex("\\\\s+")) ?: emptyList()
  // TODO: 按题意处理输入
${sampleOut ? `  // println(${JSON.stringify(sampleOut.split('\n')[0])})` : '  // println(...)'}
}
`
  }
  return `${head}
import sys

def main():
    data = sys.stdin.read().split()
    # TODO: 按题意处理 data
${sampleOut ? `    # print(${JSON.stringify(sampleOut.split('\n')[0])})` : '    # print(...)'}

if __name__ == "__main__":
    main()
`
}

const code = ref('')
const submitting = ref(false)
const status = ref<SubmissionStatus | null>(null)
const addingMistake = ref(false)
const mistakeAdded = ref(false)

const canAddMistake = computed(() => {
  if (!auth.token || !problem.value || !status.value) return false
  if (status.value.status !== 'COMPLETED') return false
  const v = String(status.value.verdictSummary || '')
  return v !== '' && v !== 'AC'
})

async function addMistake(silent = false) {
  if (!problem.value || !status.value?.submissionId || !canAddMistake.value) return
  if (!silent) addingMistake.value = true
  if (!silent) error.value = ''
  try {
    await http.post('/mistakes', {
      problemId: problem.value.id,
      submissionId: status.value.submissionId,
      codeHash: null,
    })
    mistakeAdded.value = true
  } catch (e: any) {
    if (!silent) error.value = e?.message || '加入错题本失败'
  } finally {
    if (!silent) addingMistake.value = false
  }
}

function maybeAutoAddMistake() {
  if (!canAddMistake.value || mistakeAdded.value) return
  void addMistake(true)
}

const history = ref<SubmissionSummary[]>([])
let lastSubmitAt = 0
const editorEl = ref<HTMLElement | null>(null)
let editor: Monaco.editor.IStandaloneCodeEditor | null = null
let monacoApi: typeof Monaco | null = null
/** 玻璃主题只注册一次，与练习沙箱共用 lib/editorPlugins 里的定义 */
let themesReady = false
let timer: number | undefined

const langMap: Record<string, string> = {
  java: 'java',
  cpp: 'cpp',
  python: 'python',
  javascript: 'javascript',
  go: 'go',
  rust: 'rust',
  csharp: 'csharp',
  kotlin: 'java',
}

async function ensureEditor() {
  await nextTick()
  if (!editorEl.value) return
  if (!monacoApi) {
    monacoApi = await import('monaco-editor')
  }
  if (!themesReady) {
    registerGlassThemes(monacoApi)
    themesReady = true
  }
  if (!editor) {
    editor = monacoApi.editor.create(editorEl.value, {
      value: code.value,
      language: langMap[language.value] || 'java',
      theme: monacoTheme(),
      automaticLayout: true,
      fontSize: 14,
      // 与练习沙箱一致：行距 + 上下内边距，代码不贴边
      lineHeight: 23,
      padding: { top: 12, bottom: 12 },
      fontFamily: 'IBM Plex Mono, ui-monospace, monospace',
      ...plugins.editorOptions(),
    })
    editor.onDidChangeModelContent(() => {
      code.value = editor?.getValue() || ''
      dirty.value = true
      persistDraft()
    })
  } else {
    monacoApi.editor.setModelLanguage(editor.getModel()!, langMap[language.value] || 'java')
    editor.setValue(code.value)
    editor.updateOptions(plugins.editorOptions())
  }
}

function formatCode() {
  const src = formatByLanguage(editor?.getValue() || code.value, language.value)
  code.value = src
  dirty.value = true
  editor?.setValue(src)
  persistDraft()
}

function insertSnippet() {
  const snip = snippets.value.find((s) => s.id === snippetId.value)
  if (!snip || !editor) return
  const selection = editor.getSelection()
  if (!selection) return
  editor.executeEdits('snippet', [
    {
      range: selection,
      text: snip.body,
      forceMoveMarkers: true,
    },
  ])
  editor.focus()
  dirty.value = true
  persistDraft()
}

function onLanguageChange() {
  const next = language.value
  const prev = lastLang
  if (next === prev) return
  persistDraftFor(prev)
  snippetId.value = ''
  const hasDraft = !!restoreDraft(draftSlug(), next)?.code
  if (hasDraft || !dirty.value || confirm('切换语言将加载该语言草稿/模板，是否继续？')) {
    applyDraftOrTemplate(next)
    lastLang = next
    try {
      localStorage.setItem(LANG_KEY, next)
    } catch {
      /* ignore */
    }
    void ensureEditor()
  } else {
    language.value = prev
  }
}

function resetTemplate() {
  code.value = buildTemplate(language.value || 'java')
  dirty.value = false
  snippetId.value = ''
  persistDraft()
  void ensureEditor()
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
  notFound.value = false
  problem.value = null
  try {
    await loadMeta()
    const data = await api.getProblem(String(route.params.slug))
    if (!data) {
      notFound.value = true
      return
    }
    problem.value = data
    lastLang = language.value
    applyDraftOrTemplate(language.value)
  } catch (e: any) {
    if (isNotFoundError(e)) {
      notFound.value = true
    } else {
      error.value = e?.message || '题目加载失败'
    }
  } finally {
    loading.value = false
  }
  /* 编辑器宿主在 loading=false 之后才挂载，必须等 DOM 就位再建实例 */
  if (!problem.value) return
  await nextTick()
  await ensureEditor()
  await loadHistory()
  const sidRaw = route.query.submissionId
  const sid = sidRaw != null && String(sidRaw) !== '' ? Number(sidRaw) : NaN
  if (auth.token && Number.isFinite(sid) && sid > 0) {
    await openSubmission(sid)
  }
}

async function loadHistory() {
  if (!auth.token || !problem.value) {
    history.value = []
    return
  }
  try {
    const data = await api.listSubmissions({ problemId: problem.value.id, limit: 10 })
    history.value = Array.isArray(data) ? data : []
  } catch {
    history.value = []
  }
}

function syncSubmissionQuery(id: number | null) {
  const query = { ...route.query } as Record<string, string>
  if (id == null) delete query.submissionId
  else query.submissionId = String(id)
  if (String(route.query.submissionId || '') === String(id ?? '')) return
  void router.replace({ query })
}

async function openSubmission(id: number) {
  if (!auth.token || !id) return
  error.value = ''
  mistakeAdded.value = false
  try {
    status.value = await api.getSubmission(id)
    syncSubmissionQuery(id)
    const el = document.querySelector('.result')
    el?.scrollIntoView({ behavior: 'smooth', block: 'nearest' })
  } catch (e: any) {
    error.value = e?.message || '加载提交详情失败'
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
  let src = editor?.getValue() || code.value
  if (plugins.isEnabled('tool-format')) {
    src = formatByLanguage(src, language.value)
    editor?.setValue(src)
  }
  code.value = src
  submitting.value = true
  error.value = ''
  mistakeAdded.value = false
  try {
    const data = await api.submit({
      problemId: problem.value.id,
      language: language.value,
      code: code.value,
    })
    status.value = { submissionId: data.submissionId, status: data.status }
    syncSubmissionQuery(data.submissionId)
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
        if (status.value?.status === 'COMPLETED') maybeAutoAddMistake()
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
        if (status.value.status === 'COMPLETED') maybeAutoAddMistake()
      }
    } catch {
      // continue
    }
  }, 800)
}

watch(
  () => String(route.params.slug || ''),
  (slug, prev) => {
    if (prev) {
      const src = (editor?.getValue() || code.value || '').slice(0, 120_000)
      if (src.trim()) {
        try {
          const all = loadAllDrafts()
          const bySlug = { ...(all[prev] || {}) }
          bySlug[lastLang] = { code: src, dirty: dirty.value }
          all[prev] = bySlug
          localStorage.setItem(DRAFT_KEY, JSON.stringify(all))
        } catch {
          /* ignore */
        }
      }
    }
    if (slug && slug !== prev) void load()
  },
)
watch(
  () => problem.value?.title,
  (title) => {
    if (title) document.title = `${title} · CodePath`
  },
)
watch(
  () => route.query.submissionId,
  (raw) => {
    const sid = raw != null && String(raw) !== '' ? Number(raw) : NaN
    if (auth.token && problem.value && Number.isFinite(sid) && sid > 0) {
      void openSubmission(sid)
    }
  },
)
watch(isDark, () => {
  if (monacoApi && themesReady) monacoApi.editor.setTheme(monacoTheme())
})
watch(
  () => plugins.enabledIds.slice(),
  () => {
    const stillOk = languageOptions.value.some((o) => o.value === language.value)
    if (!stillOk && languageOptions.value[0]) {
      language.value = languageOptions.value[0].value
      resetTemplate()
    } else {
      editor?.updateOptions(plugins.editorOptions())
    }
  },
)
onMounted(() => {
  window.addEventListener('keydown', onGlobalKeydown)
  window.addEventListener('beforeunload', onBeforeUnload)
  window.addEventListener('pagehide', onBeforeUnload)
  void load()
})
onUnmounted(() => {
  persistDraft()
  window.removeEventListener('keydown', onGlobalKeydown)
  window.removeEventListener('beforeunload', onBeforeUnload)
  window.removeEventListener('pagehide', onBeforeUnload)
  stopWatch()
  editor?.dispose()
  editor = null
})
</script>

<style scoped>
.crumb {
  display: inline-flex;
  align-items: center;
  gap: 4px;
  margin-bottom: 18px;
  font-size: 12.5px;
  color: var(--muted);
}
.crumb:hover { color: var(--ink); }
.camp-back { margin: -6px 0 16px; }
.camp-done {
  margin-top: 12px;
  display: flex;
  align-items: center;
  gap: 10px;
  flex-wrap: wrap;
}
.camp-done .ok-text {
  font-size: 13px;
  color: var(--ok);
  font-weight: 550;
}

.diff-tag {
  display: inline-block;
  margin-right: 8px;
  padding: 1px 8px;
  border-radius: 999px;
  border: 1px solid var(--line);
  background: var(--surface-soft);
  font-family: var(--font-sans, inherit);
  font-size: 11.5px;
  font-weight: 650;
  color: var(--muted);
}
.diff-tag[data-d='EASY'] {
  border-color: color-mix(in srgb, #1f8a5b 30%, var(--line));
  color: #1f8a5b;
}
.diff-tag[data-d='MEDIUM'] {
  border-color: color-mix(in srgb, #c47a1a 30%, var(--line));
  color: #c47a1a;
}
.diff-tag[data-d='HARD'] {
  border-color: color-mix(in srgb, #c0392f 30%, var(--line));
  color: #c0392f;
}

.not-found {
  padding: 28px 24px;
  text-align: center;
}
.not-found h1 {
  margin: 0 0 8px;
  font-size: 22px;
  letter-spacing: -0.4px;
}
.not-found .sub {
  margin: 0 0 18px;
  font-size: 13.5px;
  color: var(--muted);
}

.block { margin-top: 34px; }
.block:first-of-type { margin-top: 0; }
.help-block { display: grid; gap: 10px; }
.help-panel { padding: 12px 14px; }
.help-panel summary {
  cursor: pointer; font-weight: 650; font-size: 0.95rem; color: var(--ink);
}
.help-panel .desc { margin-top: 10px; }
.block-t {
  margin: 0;
  padding: 16px 18px 0;
  font-size: 12px;
  font-weight: 600;
  letter-spacing: 0.03em;
  color: var(--faint);
}
.desc {
  margin: 0;
  padding: 10px 18px 18px;
  font-family: var(--font-sans);
  font-size: 14px;
  line-height: 1.85;
  color: var(--ink2);
}
.prose-md :deep(h1),
.prose-md :deep(h2),
.prose-md :deep(h3) {
  margin: 0.9em 0 0.35em;
  color: var(--ink);
  font-weight: 650;
  line-height: 1.35;
}
.prose-md :deep(h1) { font-size: 1.2em; }
.prose-md :deep(h2) { font-size: 1.08em; }
.prose-md :deep(h3) { font-size: 1em; }
.prose-md :deep(p) { margin: 0 0 0.75em; }
.prose-md :deep(ul) { margin: 0 0 0.75em; padding-left: 1.2rem; }
.prose-md :deep(li) { margin: 0.2em 0; }
.prose-md :deep(code) {
  font-family: var(--font-mono);
  font-size: 0.9em;
  padding: 0.1em 0.35em;
  border-radius: 4px;
  background: var(--surface-muted, var(--bg));
}
.prose-md :deep(pre.md-code) {
  margin: 0 0 0.85em;
  padding: 10px 12px;
  border: 1px solid var(--line);
  border-radius: 8px;
  background: var(--bg);
  overflow: auto;
}
.prose-md :deep(pre.md-code code) {
  padding: 0;
  background: transparent;
  font-size: 12.5px;
}

.samples { display: grid; grid-template-columns: repeat(2, minmax(0, 1fr)); gap: 12px; }
.sample { padding: 14px 16px; display: grid; gap: 12px; }
.srow { display: grid; gap: 5px; }
.srow .k { font-size: 11px; letter-spacing: 0.04em; color: var(--faint); }
.srow pre {
  margin: 0;
  padding: 10px 12px;
  border: 1px solid var(--line);
  border-radius: 8px;
  background: var(--bg);
  font-family: var(--font-mono);
  font-size: 12.5px;
  line-height: 1.6;
  color: var(--ink);
  overflow: auto;
}

.editor-card { overflow: hidden; }
.runbar {
  display: flex;
  align-items: center;
  gap: 10px;
  flex-wrap: wrap;
  padding: 11px 14px;
  border-bottom: 1px solid var(--line);
  background: var(--surface-muted);
}
.runbar .lang { width: auto; min-width: 200px; }
.runbar .snip {
  display: inline-flex;
  align-items: center;
  gap: 6px;
  min-width: 0;
}
.runbar .snip :deep(.app-select),
.runbar .snip > :first-child { width: min(140px, 36vw); }
.runbar .hint { margin-left: auto; font-size: 12px; color: var(--faint); }
.runbar .hint.draft { color: var(--muted); }
.runbar .submit {
  margin-left: auto;
  display: inline-flex;
  align-items: center;
  gap: 8px;
}
.runbar .hint + .submit { margin-left: 0; }
/* 快捷键徽标：拆成两个独立键帽，避免修饰键与回车挤在一起糊成一块 */
.run-kbd {
  display: inline-flex;
  align-items: center;
  gap: 3px;
}
.run-kbd__key {
  display: inline-flex;
  align-items: center;
  justify-content: center;
  min-width: 17px;
  height: 17px;
  padding: 0 4px;
  border-radius: 4.5px;
  border: 1px solid color-mix(in srgb, currentColor 32%, transparent);
  background: color-mix(in srgb, currentColor 11%, transparent);
  font: 600 10.5px/1 var(--font-sans);
  letter-spacing: 0;
}
.run-kbd__key svg { display: block; }
.monaco-host { height: 380px; background: transparent; }
/* 编辑卡片玻璃化：底色挪到 ::before，负 z-index 保证工具栏下拉不被代码区盖住
   （原理与练习沙箱 .sandbox 相同，见 README「深色主题玻璃层级规范」） */
.editor-card {
  position: relative;
  isolation: isolate;
  overflow: hidden;
  background-color: transparent;
  border-color: var(--glass-hairline);
  box-shadow: var(--glass-elev-2);
}
.editor-card::before {
  content: '';
  position: absolute;
  inset: 0;
  z-index: -1;
  pointer-events: none;
  background-color: color-mix(in srgb, var(--panel) calc(var(--glass-window-alpha, 0.88) * 100%), transparent);
  -webkit-backdrop-filter: var(--glass-blur-window);
  backdrop-filter: var(--glass-blur-window);
}
.monaco-host :deep(.monaco-editor) { border-radius: 0; }
.submit-err { margin-top: 10px; }

.history { padding: 4px 0; }
.history .empty { padding: 14px 18px; }
.hist { list-style: none; margin: 0; padding: 0; }
.hist li, .hist-row {
  display: flex;
  align-items: baseline;
  gap: 12px;
  padding: 11px 18px;
  border-bottom: 1px solid var(--line-soft);
  font-size: 12.5px;
  color: var(--ink2);
}
.hist-row {
  width: 100%;
  cursor: pointer;
  transition: background 140ms var(--ease);
}
.hist-row:hover, .hist-row:focus-visible { background: var(--surface-muted, var(--line-soft)); outline: none; }
.hist-row.on { background: var(--brand-soft, var(--line-soft)); }
.hist li:last-child, .hist-row:last-child { border-bottom: 0; }
.hist .id { color: var(--faint); }
.hist .verdict {
  font-size: 11.5px;
  font-weight: 650;
  border-radius: 999px;
  padding: 2px 8px;
  border: 1px solid var(--line);
  color: var(--ink2);
  background: var(--surface-soft, var(--panel));
}
.hist .verdict[data-v="AC"] {
  color: var(--ok);
  border-color: color-mix(in srgb, var(--ok) 30%, var(--line));
  background: color-mix(in srgb, var(--ok) 10%, transparent);
}
.hist .verdict[data-v="WA"],
.hist .verdict[data-v="RE"],
.hist .verdict[data-v="CE"],
.hist .verdict[data-v="TLE"],
.hist .verdict[data-v="MLE"] {
  color: var(--danger);
  border-color: color-mix(in srgb, var(--danger) 28%, var(--line));
  background: color-mix(in srgb, var(--danger) 8%, transparent);
}
.hist .time { margin-left: auto; color: var(--faint); }

.result { padding: 16px 18px; display: grid; gap: 12px; }
.result-line {
  margin: 0;
  display: flex;
  align-items: center;
  gap: 8px;
  flex-wrap: wrap;
  font-size: 13px;
  color: var(--ink2);
}
.result-line .sep { color: var(--faint); }
.cases { list-style: none; margin: 0; padding: 0; display: grid; gap: 2px; }
.cases li {
  display: flex;
  align-items: baseline;
  gap: 10px;
  padding: 8px 0;
  border-top: 1px solid var(--line-soft);
  font-size: 12.5px;
  color: var(--ink2);
}
.cases .verdict { font-weight: 600; color: var(--ink); }
.cases .msg { margin-left: auto; }
.mistake-act {
  margin-top: 12px;
  display: flex;
  align-items: center;
  gap: 8px;
  flex-wrap: wrap;
}

@media (max-width: 900px) {
  .samples { grid-template-columns: minmax(0, 1fr); }
  .monaco-host { height: 320px; }
}
@media (max-width: 680px) {
  .runbar { padding: 10px 12px; }
  .runbar .lang { min-width: 0; flex: 1; }
  .runbar .submit { margin-left: 0; flex: 1; }
  .runbar .hint { width: 100%; margin-left: 0; }
  .hist li { flex-wrap: wrap; gap: 6px 10px; }
  .hist .time { margin-left: 0; width: 100%; }
}
</style>
