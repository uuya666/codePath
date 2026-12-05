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
            <!-- 提示 / 参考答案：原来是左栏两个折叠面板，「已存草稿」那个位置换成两个入口图标 -->
            <div v-if="problem.hintMd || problem.solutionMd" class="help-btns">
              <button
                v-if="problem.hintMd"
                class="icon-btn"
                type="button"
                :aria-expanded="openHelp === 'hint'"
                aria-haspopup="dialog"
                aria-label="提示（仅思路，不给代码）"
                title="提示（仅思路，不给代码）"
                @click="toggleHelp('hint', $event)"
              >
                <svg viewBox="0 0 24 24" width="17" height="17" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">
                  <path d="M9 18h6" /><path d="M10 22h4" />
                  <path d="M12 2a7 7 0 0 0-4 12.7c.6.5 1 1.2 1 2V17h6v-.3c0-.8.4-1.5 1-2A7 7 0 0 0 12 2Z" />
                </svg>
              </button>
              <button
                v-if="problem.solutionMd"
                class="icon-btn"
                type="button"
                :aria-expanded="openHelp === 'solution'"
                aria-haspopup="dialog"
                aria-label="参考答案（完整代码）"
                title="参考答案（完整代码）"
                @click="toggleHelp('solution', $event)"
              >
                <svg viewBox="0 0 24 24" width="17" height="17" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">
                  <path d="m7 8-4 4 4 4" /><path d="m17 8 4 4-4 4" /><path d="M14 5l-4 14" />
                </svg>
              </button>
            </div>
            <button
              class="btn submit"
              type="button"
              :disabled="submitting || !auth.token"
              :title="auth.token ? 'Ctrl/⌘ + Enter' : '登录后才能提交代码'"
              @click="submit"
            >
              {{ auth.token ? (submitting ? '提交中…' : '提交代码') : '登录后提交' }}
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

      <Teleport to="body">
        <Transition name="hp">
          <div
            v-if="openHelp"
            ref="helpPopEl"
            class="hp-pop"
            :class="{ 'is-dragging': helpDragging }"
            role="dialog"
            aria-modal="false"
            tabindex="-1"
            :aria-label="openHelp === 'hint' ? '提示（仅思路，不给代码）' : '参考答案（完整代码）'"
            :style="helpPopStyle"
          >
            <header class="hp-pop__head" title="按住拖动可移动窗口" @pointerdown="onHelpDragStart">
              <span class="hp-pop__ic" :data-kind="openHelp" aria-hidden="true">
                <svg v-if="openHelp === 'hint'" viewBox="0 0 24 24" width="15" height="15" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round">
                  <path d="M9 18h6" /><path d="M10 22h4" />
                  <path d="M12 2a7 7 0 0 0-4 12.7c.6.5 1 1.2 1 2V17h6v-.3c0-.8.4-1.5 1-2A7 7 0 0 0 12 2Z" />
                </svg>
                <svg v-else viewBox="0 0 24 24" width="15" height="15" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round">
                  <path d="m7 8-4 4 4 4" /><path d="m17 8 4 4-4 4" /><path d="M14 5l-4 14" />
                </svg>
              </span>
              <span class="hp-pop__t">{{ openHelp === 'hint' ? '提示 · 仅思路不给代码' : '参考答案 · 完整代码' }}</span>
              <button class="hp-pop__x" type="button" aria-label="关闭" @click="closeHelp(true)">
                <svg viewBox="0 0 24 24" width="14" height="14" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" aria-hidden="true">
                  <path d="M6 6l12 12M18 6L6 18" />
                </svg>
              </button>
            </header>
            <div class="hp-pop__body prose-md">
              <div v-if="openHelp === 'hint'" v-html="helpHtml" />
              <template v-else>
                <p v-if="!solutionHasLang" class="hp-note">
                  参考答案暂未提供 {{ langLabel }} 版本，下面是已提供的语言。
                </p>
                <div v-if="solutionIntroHtml" v-html="solutionIntroHtml" />
                <span v-if="solutionCur" class="cp-cur-lang">当前语言 · {{ langLabel }}</span>
                <div v-html="solutionHtml" />
              </template>
            </div>
          </div>
        </Transition>
      </Teleport>

      <section class="block">
        <div class="section-head">
          <h2>我的提交记录</h2>
          <div class="head-actions">
            <button
              v-if="history.length && !batchMode"
              class="btn ghost sm"
              type="button"
              :disabled="batchDeleting"
              @click="toggleBatch"
            >
              批量删除
            </button>
            <button class="btn ghost sm" type="button" :disabled="!auth.token" @click="loadHistory">刷新</button>
          </div>
        </div>
        <BatchBar
          v-if="batchMode && history.length"
          :total="history.length"
          :selectable="selectableHistory.length"
          :selected="checkedIds.length"
          :busy="batchDeleting"
          @select-all="selectAllHistory"
          @delete="removeChecked"
          @exit="toggleBatch"
        />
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
            >
              <label v-if="batchMode" class="hist-pick" :title="histPending(h) ? '判题进行中，暂不可删' : ''">
                <input
                  v-model="checkedIds"
                  type="checkbox"
                  :value="h.submissionId"
                  :disabled="histPending(h) || batchDeleting"
                  :aria-label="`选择提交 #${h.submissionId}`"
                  @click.stop
                />
              </label>
              <button class="hist-main" type="button" @click="openSubmission(h.submissionId)">
                <span class="mono id">#{{ h.submissionId }}</span>
                <span class="mono">{{ h.language }}</span>
                <span class="verdict" :data-v="histVerdictKey(h)">{{ histVerdictLabel(h) }}</span>
                <span class="mono time">{{ h.createdAt }}</span>
              </button>
              <button
                class="hist-del"
                type="button"
                :disabled="deletingId === h.submissionId"
                :aria-label="`删除提交 #${h.submissionId}`"
                :title="histPending(h) ? '判题进行中，稍后可删' : `删除提交 #${h.submissionId}`"
                @click="removeSubmission(h)"
              >
                <AppIcon name="trash" :size="14" />
              </button>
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
              <li v-for="c in status.cases" :key="c.index" :class="{ 'msg-block': c.message?.includes('\n') }">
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
import BatchBar from '../../components/judge/BatchBar.vue'
import { useRoute, useRouter } from 'vue-router'
import type * as Monaco from 'monaco-editor'
import type { LanguageMeta, ProblemDetail, SubmissionStatus, SubmissionSummary } from '@codepath/api'
import { StatusTag } from '@codepath/ui'
import { api } from '../../api/client'
import { http } from '../../api/http'
import { renderProblemMd } from '../../utils/problemMd'
import { splitSolution } from '../../utils/solution'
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

/* ============ 提示 / 参考答案浮层（工具栏图标触发） ============ */
type HelpKind = 'hint' | 'solution'
const openHelp = ref<'' | HelpKind>('')
const helpPopEl = ref<HTMLElement | null>(null)
let helpTriggerEl: HTMLElement | null = null
let helpAnchor = { top: 0, right: 0, bottom: 0, left: 0 }

/* 正文存在 ref 里而不是 computed：关窗时 openHelp 立刻置空，但离场过渡还有 140ms，
   computed 会在这 140ms 里把内容清掉，看到「窗口先变空再淡出」。
   参考答案不走这里——它要按当前语言切分，见下面的 solution 系列 computed */
const helpHtml = ref('')
watch(
  [openHelp, () => problem.value?.hintMd],
  () => {
    if (openHelp.value !== 'hint') return
    helpHtml.value = renderProblemMd(problem.value?.hintMd || '')
  },
)

/**
 * 贴按钮右边缘展开、再夹进视口。
 * 用 fixed + Teleport 到 body：编辑器卡片有自己的层叠上下文，浮层留在里面会被 Monaco 盖住。
 */
const helpPos = ref({ top: 0, left: 0, width: 560 })
/* 按「按钮下方可用空间」收高，0 = 还没量过，交给 CSS 的 min(62vh, 620px) */
const helpMaxH = ref(0)
/* 拖动后的自由位置；null = 还锚在按钮上。关窗即清空，下次打开重新贴按钮 */
const dragPos = ref<{ x: number; y: number } | null>(null)
const helpDragging = ref(false)
const helpPopStyle = computed(() => {
  const top = dragPos.value ? dragPos.value.y : helpPos.value.top
  const left = dragPos.value ? dragPos.value.x : helpPos.value.left
  const style: Record<string, string> = { top: `${top}px`, left: `${left}px`, width: `${helpPos.value.width}px` }
  if (helpMaxH.value) style.maxHeight = `${helpMaxH.value}px`
  return style
})

/**
 * 摆位：优先贴在按钮下方，高度按「下方还能用多少」收；下方连最小高度都挤不出来才翻到上方。
 * 不这么收高的话，参考答案有 500px 高、工具栏又在首屏偏下，窗口会盖住触发按钮本身。
 */
function measureHelp() {
  const vw = window.innerWidth
  const vh = window.innerHeight
  const width = Math.min(560, vw - 24)
  const left = Math.max(12, Math.min(helpAnchor.right - width, vw - width - 12))
  const below = helpAnchor.bottom + 8
  const spaceBelow = vh - 12 - below
  const spaceAbove = helpAnchor.top - 20
  const MIN = 220
  const flip = spaceBelow < MIN && spaceAbove > spaceBelow
  const avail = Math.max(MIN, Math.min(620, flip ? spaceAbove : spaceBelow))
  helpMaxH.value = avail
  /* 高度此刻可能还没按新的 max-height 重排（首帧），先夹一次，下一帧再量真值 */
  const h = Math.min(helpPopEl.value?.offsetHeight ?? 0, avail)
  const top = flip ? Math.max(12, helpAnchor.top - 8 - h) : below
  helpPos.value = { top, left, width }
}

async function placeHelp() {
  await nextTick()
  measureHelp()
  /* 代码块（`pre.md-code`）与字体可能晚一帧才定高，首帧量到的 h 偏小会让窗口往下压住工具栏，
     隔一帧再量一次；这一帧内用户已经抓住窗口在拖就别改了 */
  await new Promise<void>((r) => requestAnimationFrame(() => r()))
  if (!openHelp.value || dragPos.value || helpDragging.value) return
  measureHelp()
}

/* ---- 参考答案：只渲染当前沙箱语言那一份 ---- */
const langLabel = computed(
  () => languages.value.find((l) => l.id === language.value)?.label || language.value,
)
const solution = computed(() => splitSolution(problem.value?.solutionMd || ''))
/* 命中当前语言就只留它；没命中（题库只提供 python/java/javascript）就把已提供的都列出来，配一行说明 */
const solutionCur = computed(() => solution.value.parts.find((p) => p.lang === language.value) || null)
const solutionParts = computed(() => (solutionCur.value ? [solutionCur.value] : solution.value.parts))
const solutionHasLang = computed(() => !!solutionCur.value)
const solutionIntroHtml = computed(() => renderProblemMd(solution.value.intro))
const solutionHtml = computed(() => solutionParts.value.map((p) => renderProblemMd(p.md)).join(''))

/**
 * 拖头栏移动窗口。位置记在 dragPos 里（fixed 坐标），拖动时把窗口夹在视口内。
 * 拖动用的是 window 上的 pointermove/pointerup：指针滑出窗口也要跟手，指针捕获反而会和关闭按钮抢。
 */
function onHelpDragStart(e: PointerEvent) {
  if (e.button !== 0) return
  const el = helpPopEl.value
  if (!el) return
  const t = e.target as HTMLElement | null
  if (t?.closest('button, a, input')) return
  e.preventDefault()
  const rect = el.getBoundingClientRect()
  const startX = e.clientX
  const startY = e.clientY
  const originX = rect.left
  const originY = rect.top
  let moved = false
  const clampTo = (nx: number, ny: number) => ({
    x: Math.min(Math.max(8, nx), Math.max(8, window.innerWidth - rect.width - 8)),
    y: Math.min(Math.max(8, ny), Math.max(8, window.innerHeight - rect.height - 8)),
  })
  const onMove = (ev: PointerEvent) => {
    const dx = ev.clientX - startX
    const dy = ev.clientY - startY
    /* 抖动阈值：手一抖就 passthrough 会让「点头栏」变成「移了 1px」，也挡掉尾随的 click */
    if (!moved && Math.abs(dx) + Math.abs(dy) < 3) return
    if (!moved) {
      moved = true
      helpDragging.value = true
    }
    dragPos.value = clampTo(originX + dx, originY + dy)
  }
  const onUp = () => {
    helpDragging.value = false
    window.removeEventListener('pointermove', onMove)
    window.removeEventListener('pointerup', onUp)
    window.removeEventListener('pointercancel', onUp)
  }
  window.addEventListener('pointermove', onMove)
  window.addEventListener('pointerup', onUp)
  window.addEventListener('pointercancel', onUp)
}

function toggleHelp(kind: HelpKind, e: MouseEvent) {
  if (openHelp.value === kind) {
    closeHelp(true)
    return
  }
  const el = e.currentTarget as HTMLElement
  const r = el.getBoundingClientRect()
  helpTriggerEl = el
  helpAnchor = { top: r.top, right: r.right, bottom: r.bottom, left: r.left }
  dragPos.value = null
  helpDragging.value = false
  helpMaxH.value = 0
  openHelp.value = kind
  bindHelpDismiss(true)
  void placeHelp().then(() => helpPopEl.value?.focus({ preventScroll: true }))
}

function closeHelp(restoreFocus = false) {
  if (!openHelp.value) return
  openHelp.value = ''
  dragPos.value = null
  helpDragging.value = false
  bindHelpDismiss(false)
  if (restoreFocus) helpTriggerEl?.focus({ preventScroll: true })
}

function onHelpKeydown(e: KeyboardEvent) {
  if (e.key !== 'Escape') return
  e.preventDefault()
  closeHelp(true)
}

function onHelpPointerDown(e: Event) {
  const t = e.target as Node | null
  if (t && (helpPopEl.value?.contains(t) || helpTriggerEl?.contains(t))) return
  closeHelp()
}

/**
 * 窗口是「浮动窗」而不是「贴按钮的气泡」：页面滚动时留在原地，不跟着按钮跑，也不收起。
 * 早期版本一滚就关，是为了省掉锚点失效的重算；现在窗口能被拖到别处，跟着锚点走反而更怪。
 * 只处理视口尺寸变化——窗口可能被拖到右边缘外，得夹回来。
 */
function onHelpResize() {
  if (!openHelp.value) return
  if (!dragPos.value) {
    /* 没拖过：视口一变可用空间就变了，重量一遍锚点再摆（按钮还在，量得到真值） */
    if (helpTriggerEl) {
      const r = helpTriggerEl.getBoundingClientRect()
      helpAnchor = { top: r.top, right: r.right, bottom: r.bottom, left: r.left }
    }
    helpMaxH.value = 0
    void placeHelp()
    return
  }
  const el = helpPopEl.value
  if (!el) return
  const w = el.offsetWidth
  const h = el.offsetHeight
  dragPos.value = {
    x: Math.min(Math.max(8, dragPos.value.x), Math.max(8, window.innerWidth - w - 8)),
    y: Math.min(Math.max(8, dragPos.value.y), Math.max(8, window.innerHeight - h - 8)),
  }
}

function bindHelpDismiss(on: boolean) {
  if (on) {
    document.addEventListener('keydown', onHelpKeydown, true)
    document.addEventListener('pointerdown', onHelpPointerDown, true)
    window.addEventListener('resize', onHelpResize)
  } else {
    document.removeEventListener('keydown', onHelpKeydown, true)
    document.removeEventListener('pointerdown', onHelpPointerDown, true)
    window.removeEventListener('resize', onHelpResize)
  }
}

onUnmounted(() => bindHelpDismiss(false))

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

/** 判题中/排队中的记录不让删：判题线程回写明细时会把已删的行再写回来 */
function histPending(h: SubmissionSummary) {
  const v = histVerdictKey(h)
  return v === 'PENDING' || v === 'RUNNING' || v === 'QUEUED'
}

async function removeSubmission(h: SubmissionSummary) {
  if (!auth.token || deletingId.value != null) return
  if (histPending(h)) {
    error.value = '这条提交还在判题，稍后再删'
    return
  }
  if (!window.confirm(`确定删除提交 #${h.submissionId}？删除后不可恢复。`)) return
  deletingId.value = h.submissionId
  error.value = ''
  try {
    await api.deleteSubmission(h.submissionId)
    history.value = history.value.filter((x) => x.submissionId !== h.submissionId)
    /* 删的正是当前展开的那条：结果面板与 ?submissionId 一起收掉，否则会停在已删除的详情上 */
    if (status.value?.submissionId === h.submissionId) {
      stopWatch()
      status.value = null
      syncSubmissionQuery(null)
    }
  } catch (e: any) {
    error.value = e?.message || '删除失败'
  } finally {
    deletingId.value = null
  }
}

/** 批量态下真正能勾的：判题中的行复选框是禁用的 */
const selectableHistory = computed(() => history.value.filter((h) => !histPending(h)))

function toggleBatch() {
  batchMode.value = !batchMode.value
  if (!batchMode.value) checkedIds.value = []
}

function selectAllHistory(next: boolean) {
  checkedIds.value = next ? selectableHistory.value.map((h) => h.submissionId) : []
}

async function removeChecked() {
  if (!auth.token || batchDeleting.value) return
  const ids = [...checkedIds.value]
  if (!ids.length) return
  if (!window.confirm(`确定删除选中的 ${ids.length} 条提交记录？删除后不可恢复。`)) return
  batchDeleting.value = true
  error.value = ''
  try {
    const res = await api.deleteSubmissions(ids)
    const skipped = new Set(res.skipped || [])
    const gone = new Set(ids.filter((id) => !skipped.has(id)))
    history.value = history.value.filter((x) => !gone.has(x.submissionId))
    checkedIds.value = []
    /* 当前展开的那条被删掉了，结果面板与 URL 一起收掉 */
    if (status.value?.submissionId != null && gone.has(status.value.submissionId)) {
      stopWatch()
      status.value = null
      syncSubmissionQuery(null)
    }
    if (skipped.size) {
      error.value = `${gone.size} 条已删除，${skipped.size} 条判题中的记录被跳过`
    }
    if (!history.value.length) batchMode.value = false
  } catch (e: any) {
    error.value = e?.message || '批量删除失败'
  } finally {
    batchDeleting.value = false
  }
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
/** 正在删除的提交 id，避免连点重复请求 */
const deletingId = ref<number | null>(null)
/** 批量删除：进入批量态后才显示勾选框，平时列表保持轻量 */
const batchMode = ref(false)
const batchDeleting = ref(false)
const checkedIds = ref<number[]>([])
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
/* 提示 / 参考答案入口：图标按钮贴着「提交代码」左侧，占掉原来「已存草稿」的位置 */
.help-btns { display: inline-flex; align-items: center; gap: 4px; margin-left: auto; }
/* 覆盖 .runbar .submit 的 auto 外边距，否则自由空间会在图标和按钮之间再分一次 */
.help-btns + .submit { margin-left: 0; }
.icon-btn {
  display: inline-flex; align-items: center; justify-content: center;
  width: 32px; height: 32px; padding: 0;
  border: 1px solid transparent; border-radius: 8px;
  background: transparent; color: var(--muted);
  cursor: pointer;
  transition: color 0.15s ease, background 0.15s ease, border-color 0.15s ease;
}
.icon-btn:hover { color: var(--ink); background: var(--surface-soft, var(--surface-muted)); border-color: var(--line); }
.icon-btn[aria-expanded="true"] { color: var(--brand-ink); background: var(--surface-soft, var(--surface-muted)); border-color: var(--line); }
.icon-btn:focus-visible { outline: 2px solid var(--focus-border, var(--brand)); outline-offset: 2px; }
@media (prefers-reduced-motion: reduce) { .icon-btn { transition: none; } }

/* 浮层本体：可拖动的玻璃浮窗（Teleport 到 body，详见 helpPopStyle 的注释）。
   玻璃走「窗口档」令牌——浅色下 --glass-window-bg 就是 --panel、--glass-blur-window 是 none，
   所以可以无条件写，深色才真的磨砂；不要在这里铺实底，实底会把玻璃整块挡回去。 */
.hp-pop {
  position: fixed; z-index: 1200;
  display: flex; flex-direction: column;
  max-height: min(62vh, 620px);
  border: 1px solid var(--glass-hairline);
  border-radius: 14px;
  background: var(--glass-window-bg);
  -webkit-backdrop-filter: var(--glass-blur-window);
  backdrop-filter: var(--glass-blur-window);
  box-shadow: var(--glass-elev-3);
  outline: none;
  overflow: hidden;
}
html[data-theme="dark"] .hp-pop {
  /* 与 .fw / .out-win 同一档：掺 5% 白把底色抬半档，α 再乘 0.74（叠乘而非写死，
     设置里的「窗口」透明度滑块继续线性生效） */
  background-color: color-mix(in srgb, #fff 5%, color-mix(in srgb, var(--glass-window-bg) 74%, transparent));
  background-image: linear-gradient(180deg, rgba(255, 255, 255, 0.05), rgba(255, 255, 255, 0) 42%);
  border-color: rgba(255, 255, 255, 0.14);
}
.hp-pop.is-dragging { user-select: none; }
.hp-pop.is-dragging {
  box-shadow: var(--shadow-lg), 0 36px 80px -36px rgba(10, 12, 20, 0.55);
}
.hp-pop__head {
  flex: none;
  display: flex; align-items: center; gap: 8px;
  padding: 9px 12px;
  border-bottom: 1px solid var(--glass-hairline);
  cursor: grab;
  user-select: none;
  /* 头栏专用：触屏上按住就拖，不要触发页面滚动 */
  touch-action: none;
}
.hp-pop.is-dragging .hp-pop__head { cursor: grabbing; }
.hp-pop__ic { display: inline-flex; flex: none; color: var(--brand-ink); }
.hp-pop__t { font-size: 12.5px; font-weight: 600; color: var(--ink); }
.hp-pop__x {
  margin-left: auto; display: inline-flex; align-items: center; justify-content: center;
  width: 24px; height: 24px; padding: 0;
  border: 0; border-radius: 6px; background: transparent;
  color: var(--faint); cursor: pointer;
}
.hp-pop__x:hover { color: var(--ink); background: var(--surface-soft, var(--surface-muted)); }
.hp-pop__body { overflow: auto; padding: 12px 14px; font-size: 13px; color: var(--ink2); }
/* 「当前语言」标记：面板只保留当前沙箱语言那一份答案，胶囊标签说明「为什么只有这一种」 */
.hp-pop__body :deep(.cp-cur-lang) {
  display: inline-block;
  margin: 0 0 7px;
  padding: 2px 8px;
  border-radius: 999px;
  background: var(--brand-soft);
  font-size: 11px;
  font-weight: 600;
  letter-spacing: 0.04em;
  color: var(--brand-ink);
}
.hp-note {
  margin: 0 0 10px;
  padding: 6px 9px;
  border-radius: 8px;
  background: var(--surface-soft, var(--surface-muted));
  font-size: 12px;
  line-height: 1.6;
  color: var(--muted);
}

/* 玻璃在「降低透明度」下必须回落实底，别被上面那条 color-mix 又稀释一遍 */
@media (prefers-reduced-transparency: reduce) {
  html[data-theme="dark"] .hp-pop {
    background-color: var(--surface-muted);
    background-image: none;
    border-color: var(--line);
  }
}
.hp-enter-active, .hp-leave-active { transition: opacity 140ms ease, transform 160ms ease; }
.hp-enter-from, .hp-leave-to { opacity: 0; transform: translateY(-4px) scale(0.99); }
@media (prefers-reduced-motion: reduce) {
  .hp-enter-active, .hp-leave-active { transition: none; }
}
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
.runbar .submit {
  margin-left: auto;
  display: inline-flex;
  align-items: center;
  gap: 8px;
}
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
.head-actions { display: inline-flex; align-items: center; gap: 8px; flex: none; }
/* 批量态才出现的勾选框：占位窄一点，行内容不跟着抖 */
.hist-pick {
  flex: none;
  display: flex;
  align-items: center;
  padding-left: 14px;
}
.hist-pick input {
  accent-color: var(--brand);
  width: 14px;
  height: 14px;
  margin: 0;
  cursor: pointer;
}
.hist-pick input:disabled { cursor: not-allowed; opacity: 0.45; }
.hist-row:has(.hist-pick) .hist-main { padding-left: 10px; }
.history .empty { padding: 14px 18px; }
.hist { list-style: none; margin: 0; padding: 0; }
.hist li, .hist-row {
  display: flex;
  align-items: stretch;
  border-bottom: 1px solid var(--line-soft);
  font-size: 12.5px;
  color: var(--ink2);
}
.hist-row {
  width: 100%;
  transition: background 140ms var(--ease);
}
/* 整行可点开详情，尾部单独一个删除按钮：两个都做成 button，避免按钮嵌套进 role=button */
.hist-main {
  flex: 1 1 auto;
  min-width: 0;
  display: flex;
  align-items: baseline;
  gap: 12px;
  padding: 11px 10px 11px 18px;
  border: 0;
  background: transparent;
  color: inherit;
  font: inherit;
  text-align: left;
  cursor: pointer;
}
.hist-main:focus-visible { outline: none; }
.hist-row:hover, .hist-row:focus-within { background: var(--surface-muted, var(--line-soft)); }
.hist-del {
  flex: none;
  display: inline-flex;
  align-items: center;
  justify-content: center;
  width: 40px;
  border: 0;
  background: transparent;
  color: var(--muted);
  opacity: 0.8;
  cursor: pointer;
  transition: color 140ms var(--ease), opacity 140ms var(--ease), background 140ms var(--ease);
}
.hist-row:hover .hist-del, .hist-del:focus-visible { opacity: 1; }
.hist-del:hover { color: var(--danger); background: color-mix(in srgb, var(--danger) 8%, transparent); }
.hist-del:disabled { opacity: 0.28; cursor: progress; }
.hist-del:disabled:hover { color: var(--muted); background: transparent; }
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
/* 编译错误是多行的：挤在行尾会连成一条读不出结构，改为整段落到行下方并保留换行 */
.cases li.msg-block { flex-wrap: wrap; align-items: flex-start; }
.cases li.msg-block .msg {
  flex: 1 1 100%;
  margin: 6px 0 0;
  white-space: pre-wrap;
  overflow-wrap: anywhere;
  font-size: 12px;
  line-height: 1.65;
}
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
  .runbar .help-btns { margin-left: 0; }
  /* 换行发生在行内容里，删除按钮仍留在行尾；写成 .hist li 会把删除按钮挤到下一行 */
  .hist-main { flex-wrap: wrap; gap: 6px 10px; padding-right: 4px; }
  .hist .time { margin-left: 0; width: 100%; }
  .hist-del { align-self: center; }
}
</style>
