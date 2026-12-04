<template>
  <div class="page">
    <header class="page-head">
      <div>
        <h1>学习路线</h1>
        <p class="sub">
          五条主线、<b>{{ TOTAL_CHAPTERS }}</b> 个章节，从 Java 全栈到 AI 智能体。先看清全局，再决定把时间投在哪条线上。
        </p>
      </div>
      <!-- 「目录」只在 <900 出现：宽屏左栏本身可见，再放一个入口是重复 -->
      <div class="page-head__acts">
        <button
          id="railToggle"
          ref="railToggleEl"
          class="btn ghost"
          type="button"
          aria-controls="rail"
          :aria-expanded="drawerOpen ? 'true' : 'false'"
          @click="toggleDrawer"
        >目录</button>
      </div>
    </header>

    <div v-if="meNotice" class="notice notice--warn rm-me-notice">
      <div class="row">
        <span>{{ meNotice }}</span>
        <button v-if="meNoticeAction === 'retry'" class="btn ghost sm" type="button" @click="loadMe()">重试</button>
        <RouterLink v-else-if="meNoticeAction === 'login'" class="btn ghost sm" :to="loginTarget">去登录</RouterLink>
      </div>
    </div>

    <p class="sr-only" aria-live="polite">{{ liveText }}</p>

    <div class="rm-layout">
      <!-- 遮罩：只为「点外部关闭」存在，触屏没有 Esc -->
      <button
        class="rm-scrim"
        :class="{ on: drawerOpen }"
        type="button"
        tabindex="-1"
        aria-hidden="true"
        aria-label="关闭目录"
        @click="closeDrawer()"
      ></button>

      <nav
        id="rail"
        ref="railEl"
        class="rm-rail"
        :class="{ open: drawerOpen }"
        aria-label="学习路线总览"
      >
        <div class="rm-rail__head"><span>学习路线总览</span></div>

        <div
          ref="railListEl"
          class="rm-rail__list"
          @wheel.passive="touchRail"
          @touchstart.passive="touchRail"
          @pointerdown="touchRail"
          @focusin="touchRail"
        >
          <div
            v-for="rm in ROADMAPS"
            :key="rm.id"
            class="rm-group"
            :class="{ 'is-active': rm.id === currentId, 'is-collapsed': expandedId !== rm.id }"
          >
            <button
              class="rm-group__head"
              type="button"
              :aria-expanded="expandedId === rm.id ? 'true' : 'false'"
              :aria-controls="`grp-${rm.slug}`"
              @click="onGroupClick(rm)"
            >
              <span class="idx">{{ rm.ordinal }}、</span>
              <span class="nm">{{ rm.name }}</span>
              <span v-if="rm.id === currentId" class="sr-only">（正在查看）</span>
              <i class="rm-chev" aria-hidden="true"></i>
            </button>
            <div :id="`grp-${rm.slug}`" class="rm-group__body">
              <!-- 折叠态必须 inert：0fr 只把高度压到 0，按钮仍在 Tab 序列里 -->
              <div class="inner" :inert="expandedId !== rm.id">
                <button
                  v-for="ch in rm.chapters"
                  :id="`nav-${rm.slug}-${chapterKey(ch.no)}`"
                  :key="ch.no"
                  type="button"
                  class="rm-item"
                  :class="{ 'is-current': rm.id === currentId && currentNo === ch.no }"
                  :aria-current="rm.id === currentId && currentNo === ch.no ? 'location' : undefined"
                  @click="onItemClick(rm, ch.no)"
                >
                  <span class="n">{{ ch.no }}</span>
                  <span class="t">{{ ch.title }}</span>
                </button>
              </div>
            </div>
          </div>
        </div>
      </nav>

      <section
        ref="detailEl"
        class="rm-detail"
        aria-labelledby="rm-title"
        tabindex="-1"
      >
        <header class="rm-hero">
          <p class="rm-kicker">
            路线 <b>{{ pad2(current.id) }}</b> / <b>{{ pad2(ROADMAPS.length) }}</b> · {{ current.direction }}
          </p>
          <h2 id="rm-title">{{ current.name }}</h2>
          <p class="rm-lede">{{ current.tagline }}</p>
        </header>

        <div class="rm-meta">
          <div>
            <span class="k">目标岗位</span>
            <span class="v" :title="current.roles">{{ current.roles }}</span>
          </div>
          <div>
            <span class="k">建议周期</span>
            <span class="v"><span class="num">{{ current.weeks }}</span> 周</span>
          </div>
          <div>
            <span class="k">章节数</span>
            <span class="v"><span class="num">{{ current.chapters.length }}</span> 个</span>
          </div>
          <div>
            <span class="k">难度</span>
            <span class="v">{{ current.level }}</span>
          </div>
        </div>

        <div class="rm-chapters">
          <template v-if="current.chapters.length">
            <article
              v-for="ch in renderedChapters"
              :id="`ch-${chapterKey(ch.no)}`"
              :key="ch.no"
              class="rm-ch"
              :class="{ 'is-current': currentNo === ch.no }"
              :data-no="ch.no"
            >
              <span class="rm-ch__n">{{ ch.no }}</span>
              <div class="rm-ch__body">
                <h3>
                  {{ ch.title }}
                  <span v-if="currentNo === ch.no" class="rm-badge">当前</span>
                </h3>
                <ul class="rm-points">
                  <li v-for="p in ch.points.slice(0, 3)" :key="p">{{ p }}</li>
                </ul>
              </div>
              <!-- 统一链 /learn：/learn/<slug> 没有对应路由，会落到 404 -->
              <RouterLink class="rm-ch__go" to="/learn" :aria-label="`去学习：${ch.title}`">
                去学习 <span aria-hidden="true">→</span>
              </RouterLink>
            </article>

            <div v-if="hiddenCount > 0" class="rm-more">
              <span>还有 {{ hiddenCount }} 个章节</span>
              <i class="bar" aria-hidden="true"></i>
              <button class="btn ghost sm" type="button" @click="expandAll">展开全部</button>
            </div>
          </template>
          <p v-else class="empty">这条路线的章节正在补充。</p>
        </div>

        <div class="rm-confirm" :aria-busy="saving ? 'true' : undefined">
          <p v-if="routeNotice" class="notice notice--warn rm-confirm__notice">{{ routeNotice }}</p>
          <p v-if="saveNotice" class="notice notice--err rm-confirm__notice">
            <span class="row">
              <span>{{ saveNotice.text }}</span>
              <button v-if="saveNotice.retry" class="btn ghost sm" type="button" @click="submit">
                重试
              </button>
              <RouterLink v-if="saveNotice.login" class="btn ghost sm" :to="loginTarget">去登录</RouterLink>
            </span>
          </p>

          <div class="field field--role">
            <label for="rm-role">目标岗位</label>
            <input
              id="rm-role"
              v-model="roleInput"
              class="input"
              type="text"
              placeholder="例如：Java 后端工程师"
              :readonly="formReadonly"
              :aria-readonly="formReadonly ? 'true' : 'false'"
              :aria-invalid="roleError ? 'true' : undefined"
              :aria-describedby="roleError ? 'rm-role-err' : undefined"
            />
            <p v-if="roleError" id="rm-role-err" class="fld-err">{{ roleError }}</p>
          </div>

          <div class="field field--weeks">
            <label for="rm-weeks">准备周期（周）</label>
            <input
              id="rm-weeks"
              v-model.number="weeksInput"
              class="input"
              type="number"
              min="1"
              max="52"
              :readonly="formReadonly"
              :aria-readonly="formReadonly ? 'true' : 'false'"
            />
          </div>

          <div class="rm-confirm__acts">
            <span class="rm-confirm__hint">{{ hintText }}</span>
            <button
              class="btn"
              :class="{ ghost: isGhost }"
              type="button"
              :disabled="!canPress"
              :aria-busy="saving ? 'true' : undefined"
              @click="submit"
            >{{ btnLabel }}</button>
          </div>
        </div>
      </section>
    </div>
  </div>
</template>

<script setup lang="ts">
/**
 * /path「学习路线总览」。
 *
 * 三条不能破的约束（详见 .workbuddy/design/roadmap-ux-spec.md）：
 * ① 页内滚动与 hash 全部绕开 router —— 全局 scrollBehavior 是 { top: 0 }，
 *    走 router 会被强行顶回页首，与「条件性归位」冲突；
 * ② 左栏 is-active 绑「正在查看的路线」（currentId），不是「已选」（me.learningPathId）；
 * ③ 章节 hash 用 replaceState（后退退出的是路线），切路线用 pushState。
 */
import { computed, nextTick, onBeforeUnmount, onMounted, ref, watch } from 'vue'
import { RouterLink, useRoute, useRouter } from 'vue-router'
import { http } from '../../api/http'
import { useAuthStore } from '../../stores/auth'
import { safeRedirect } from '../../utils/redirect'
import {
  ROADMAPS,
  TOTAL_CHAPTERS,
  chapterKey,
  roadmapById,
  roadmapBySlug,
  type Roadmap,
} from '../../data/roadmaps'

/** 吸顶偏移 = 60(topbar) + 48(subnav) + 24(呼吸)，与左栏 sticky top 同值 */
const STICKY = 132
/** 用户手动操作左栏后，800ms 内不抢左栏滚动 */
const RAIL_IDLE = 800
/** 折叠动画 160ms，留一点余量 */
const FOLD_MS = 200
/** 抽屉动画 200ms，期间忽略重复点击 */
const DRAWER_MS = 200
/** 章节数超过这个值才折叠，先渲染前 5 章（只有 Python 那条会用到） */
const FOLD_THRESHOLD = 8
const PREVIEW_COUNT = 5

type MeState = 'guest' | 'loading' | 'ready' | 'error'
type ConfirmState = 'L' | 'ML' | 'N' | 'C' | 'D' | 'A'

const auth = useAuthStore()
const route = useRoute()
const router = useRouter()

const currentId = ref<number>(1)
const expandedId = ref<number | null>(1)
/** 右栏当前章节（'3.10'），还在 hero 区时为 null —— 刻意的空态 */
const currentNo = ref<string | null>(null)
/**
 * 点击钉住的章节。点击是「我要去这一章」，不该被激活线的几何关系改写，
 * 所以程序化滚动期间由它接管 current 与 hash；用户自己滚动后交还 spy。
 */
const pinnedNo = ref<string | null>(null)
/** 是否已展开「还有 N 个章节」 */
const showAll = ref(false)
const drawerOpen = ref(false)
const isNarrow = ref(false)
const liveText = ref('')

/** 有 token 时首帧就是「读取中」，否则按钮文案会先闪一下「登录后确认」 */
const meState = ref<MeState>(auth.token ? 'loading' : 'guest')
const meNotice = ref('')
const meNoticeAction = ref<'retry' | 'login' | null>(null)
const baseline = ref({ learningPathId: 0, targetRole: '', prepareWeeks: 0 })
const routeNotice = ref('')
const saveNotice = ref<{ text: string; retry?: boolean; login?: boolean } | null>(null)
const saving = ref(false)
const roleInput = ref('')
const weeksInput = ref<number | string>(12)
const roleError = ref('')

const railEl = ref<HTMLElement | null>(null)
const railListEl = ref<HTMLElement | null>(null)
const detailEl = ref<HTMLElement | null>(null)
const railToggleEl = ref<HTMLButtonElement | null>(null)

/** 用户是否已经主动选过路线：为真时不再用 /auth/me 的结果覆盖他 */
let touched = false
/**
 * 本次进入页面时路线是地址栏 hash 指定的。
 * 此时 /auth/me 里的 learningPathId 只是历史状态，不能反过来把用户当下的 deep link 顶掉。
 */
let initialFromHash = false
let rafPending = false
let foldUntil = 0
let railIdleUntil = 0
let drawerBusyUntil = 0
let prevBodyOverflow = ''
let observer: IntersectionObserver | null = null
let mq: MediaQueryList | null = null
let hashTimer: number | undefined
let resizeTimer: number | undefined
let prevScrollRestoration: ScrollRestoration | null = null
/** popstate 刚处理过的那一格 hash：片段导航还会补一个 hashchange，用它去重 */
let popHandledHash = ''
/** 上一次已知的 history.length：用来区分「新条目」与「历史遍历」（见 onPopState） */
let histLen = 0
let stampTimer: number | undefined
/** pinned 期间：程序化滚动是否已停稳（用帧间位置是否变化判断，不用固定毫秒数） */
let pinSettled = true
/** 用户已经表达过滚动意图，等滚动停稳就把控制权交还 spy */
let pinReleased = false
let pinRaf = 0

const current = computed<Roadmap>(() => roadmapById(currentId.value) ?? ROADMAPS[0])
const renderedChapters = computed(() => {
  const list = current.value.chapters
  if (!showAll.value && list.length > FOLD_THRESHOLD) return list.slice(0, PREVIEW_COUNT)
  return list
})
const hiddenCount = computed(() => Math.max(0, current.value.chapters.length - renderedChapters.value.length))
const loginTarget = computed(() => ({ path: '/login', query: { redirect: '/path' } }))

const selectedName = computed(() => roadmapById(baseline.value.learningPathId)?.name ?? '')
const dirty = computed(() => {
  const b = baseline.value
  if (!b.learningPathId) return true
  return roleInput.value.trim() !== b.targetRole.trim()
    || clampWeeks(weeksInput.value) !== b.prepareWeeks
})

/** 不含「提交中」的七态之六，提示文案都从它派生（S 态保留前一态原文） */
const baseState = computed<ConfirmState>(() => {
  if (!auth.token) return 'L'
  if (meState.value === 'loading') return 'ML'
  // 读取失败时确认区降级为 L 态：路线内容照常可看，只是存不了
  if (meState.value !== 'ready') return 'L'
  if (!baseline.value.learningPathId) return 'N'
  if (baseline.value.learningPathId !== currentId.value) return 'C'
  return dirty.value ? 'D' : 'A'
})

const btnLabel = computed(() => {
  if (saving.value) return '保存中…'
  switch (baseState.value) {
    case 'L': return '登录后确认'
    case 'ML': return '读取中…'
    case 'N': return '确认这条路线'
    case 'C': return '确认并切换路线'
    case 'D': return '保存并更新计划'
    default: return '去看学习计划'
  }
})

const hintText = computed(() => {
  switch (baseState.value) {
    case 'L': return '登录后可以保存你的选择'
    case 'ML': return '正在读取你的学习路线'
    case 'N': return '确认后按这条路线生成学习计划'
    case 'C': return `将把当前路线从「${selectedName.value}」改为「${current.value.name}」`
    case 'D': return '岗位或周期有改动，保存后会重新生成计划'
    default: return '已确认这条路线'
  }
})

/** A 态：ghost「去看学习计划」，绝不再发一次 POST */
const isGhost = computed(() => baseState.value === 'A' && !saving.value)
const canPress = computed(() => !saving.value && baseState.value !== 'ML')
const formReadonly = computed(() => saving.value || baseState.value === 'L' || baseState.value === 'ML')

function pad2(n: number): string {
  return String(n).padStart(2, '0')
}

function clampWeeks(v: unknown): number {
  const n = Math.round(Number(v))
  if (!Number.isFinite(n) || n <= 0) return 12
  return Math.min(52, Math.max(1, n))
}

function nextFrame(): Promise<void> {
  return new Promise((resolve) => requestAnimationFrame(() => resolve()))
}

/* ============================ 路线切换 ============================ */

function syncForm(rm: Roadmap) {
  const b = baseline.value
  // 看的就是已确认的那条 → 回填用户自己的岗位/周期（此时按钮才是 A 态）
  if (b.learningPathId === rm.id) {
    roleInput.value = b.targetRole || rm.targetRole
    weeksInput.value = b.prepareWeeks || rm.weeks
  } else {
    roleInput.value = rm.targetRole
    weeksInput.value = rm.weeks
  }
  roleError.value = ''
}

type SwitchOptions = { push?: boolean; scroll?: boolean; announce?: boolean }

function switchRoadmap(id: number, opts: SwitchOptions = {}) {
  const rm = roadmapById(id)
  if (!rm || rm.id === currentId.value) return
  touched = true
  foldUntil = Date.now() + FOLD_MS
  clearPin() // 切路线时清空 pinned
  currentId.value = rm.id
  expandedId.value = rm.id // 只展开目标组，其余收起
  showAll.value = false // 折叠状态是派生状态，不记忆
  currentNo.value = null
  saveNotice.value = null
  syncForm(rm)
  // 仅在右卡顶部已滚出视口上方时归位，否则切路线会莫名上跳
  if (opts.scroll) scrollToHero()
  if (opts.push) {
    try {
      history.pushState(null, '', `#${rm.slug}`)
      // 新条目先盖一个基线位置，随后 goChapter 的滚动会把精确 y 再盖一次
      stampLocation()
      // 自己新增了条目，同步长度，避免之后的遍历被误判成新条目。
      // 注：Chrome 把 history.length 封顶在 50，本页只在切路线时 pushState，正常使用摸不到；
      // 若将来新增 pushState 场景（例如给章节点击也压栈），这个判据需要复核。
      histLen = history.length
    } catch {
      /* 极少数环境禁 pushState，路由内容仍然切了 */
    }
  }
  if (opts.announce !== false) liveText.value = `已切换到${rm.name}，${rm.chapters.length} 个章节`
  void nextTick(() => {
    observeRows()
    scheduleRecompute()
  })
}

function scrollToHero() {
  const el = detailEl.value
  if (!el) return
  const top = el.getBoundingClientRect().top
  if (top >= STICKY) return
  window.scrollTo({ top: top + window.scrollY - STICKY, behavior: 'auto' })
}

function onGroupClick(rm: Roadmap) {
  if (rm.id === currentId.value) {
    // 当前路线组：只做折叠切换（允许折到一条都不展开）
    foldUntil = Date.now() + FOLD_MS
    expandedId.value = expandedId.value === rm.id ? null : rm.id
    return
  }
  // 点别的路线 = 切路线；窄屏下先关抽屉再滚（否则遮罩还在，看不到结果）
  if (isNarrow.value) closeDrawer()
  switchRoadmap(rm.id, { push: true, scroll: true })
}

async function onItemClick(rm: Roadmap, no: string) {
  if (isNarrow.value) closeDrawer()
  await goChapter(rm.id, no)
}

async function goChapter(rmId: number, no: string, opts: { push?: boolean; hold?: boolean } = {}) {
  const push = opts.push !== false
  if (rmId !== currentId.value) {
    // 历史导航（浏览器前进/后退、手改地址栏）不写新历史，只改内容
    switchRoadmap(rmId, { push, scroll: false })
    await nextTick()
  }
  // 被「还有 N 个章节」折叠的章节：先展开，等一帧再量位置，否则拿不到节点
  if (!renderedChapters.value.some((c) => c.no === no)) {
    showAll.value = true
    await nextTick()
    await nextFrame()
  }
  const el = document.getElementById(`ch-${chapterKey(no)}`)
  if (!el) return
  const target = Math.max(0, el.getBoundingClientRect().top + window.scrollY - STICKY)
  window.scrollTo({ top: target, behavior: 'auto' })
  // popstate 会顺带触发路由的 scrollBehavior({top:0})，实测在我们之后约 6ms 把页面顶回页首，
  // 所以历史导航这条路径要把目标位置按住几帧（点击路径没有这次干扰，不必 hold）
  if (opts.hold) holdScroll(target)
  pinChapter(no)
  scheduleRecompute()
}

function expandAll() {
  showAll.value = true
}

/* ============================ 滚动联动 ============================ */

function activationY(): number {
  return STICKY + Math.max(80, 0.25 * (window.innerHeight - STICKY))
}

/**
 * 点击钉住当前章节。
 * 为什么需要它：激活线是 132 + 1/4 可用区（900 高视口 = 324），而章节行只有 110~140 高，
 * 把某章滚到锚点 132 之后，下一章的 top（约 250~290）也已经 ≤ 激活线，
 * 于是「最后一个 top ≤ 激活线」会选中下一章 —— 点击 3.10 却高亮 3.11。
 * 点击是「我要去这章」，所以由点击显式钉住，滚动停稳前不让 spy 改 current 与 hash。
 */
function pinChapter(no: string) {
  pinnedNo.value = no
  currentNo.value = no
  pinReleased = false
  pinSettled = false
  followRail(no)
  queueChapterHash(no)
  watchScrollSettle()
}

/** 用「帧间位置是否还在变」判断程序化滚动是否结束，不用固定毫秒数 */
function watchScrollSettle() {
  cancelAnimationFrame(pinRaf)
  let last = window.scrollY
  let quiet = 0
  const step = () => {
    const y = window.scrollY
    quiet = y === last ? quiet + 1 : 0
    last = y
    if (quiet >= 2) {
      pinSettled = true
      // 程序化滚动已停稳：把「点完之后的位置」盖进这一格，后退才回得来
      stampLocation()
      if (pinReleased) {
        pinnedNo.value = null
        scheduleRecompute() // 交还 spy，按当前真实位置重算
      }
      return
    }
    pinRaf = requestAnimationFrame(step)
  }
  pinRaf = requestAnimationFrame(step)
}

function releasePin() {
  if (pinnedNo.value === null) return
  pinReleased = true
  if (pinSettled) pinnedNo.value = null
}

function clearPin() {
  cancelAnimationFrame(pinRaf)
  pinnedNo.value = null
  pinSettled = true
  pinReleased = false
}

/**
 * 用户自己滚动的意图：滚轮 / 触摸 / 键盘翻页键 / 指针按下（拖滚动条、中键自动滚动都由它起手）。
 * 只有这几类事件才算「接管」，见 scheduleRecompute 的说明。
 */
const SCROLL_KEYS = ['ArrowUp', 'ArrowDown', 'PageUp', 'PageDown', 'Home', 'End', ' ', 'Spacebar']

function onUserScrollIntent(e: Event) {
  if (e instanceof KeyboardEvent && !SCROLL_KEYS.includes(e.key)) return
  releasePin()
}

function scheduleRecompute() {
  // pinned 期间不接受任何「自动信号」改写 current / hash。
  // 踩过的坑：IntersectionObserver 在重新 observe 后必定回调一次，展开折叠区时也会触发滚动；
  // 这些晚到的信号以前被当成「用户自己滚」，会把点击/深链钉住的高亮冲掉（点 3.10 变 3.11）。
  // 现在只认 onUserScrollIntent 里的显式意图，其余一律忽略。
  if (pinnedNo.value) return
  if (rafPending) return
  rafPending = true
  requestAnimationFrame(() => {
    rafPending = false
    recompute()
  })
}

function recompute() {
  const host = detailEl.value
  if (!host) return
  // pinned 期间一律不改 current / hash：点击与深链的「目标章」不能被几何位置推翻
  if (pinnedNo.value) return
  const rows = host.querySelectorAll<HTMLElement>('.rm-ch')
  if (!rows.length) {
    currentNo.value = null
    return
  }
  const act = activationY()
  let next: string | null = null
  let last: string | null = null
  // 集中读：一次循环拿完全部 top，中间不写 DOM
  for (const row of rows) {
    const no = row.dataset.no || ''
    last = no
    if (row.getBoundingClientRect().top <= act) next = no
  }
  // 滚到底兜底：否则最后一屏的高亮会停在倒数第三章
  if (window.scrollY + window.innerHeight >= document.documentElement.scrollHeight - 4) next = last
  if (next === currentNo.value) return
  currentNo.value = next
  if (!next) return
  followRail(next)
  queueChapterHash(next)
}

/**
 * 左栏跟随：只在目标行「完全」看不见时动，且用 scrollTop 算术定位。
 * 不用 scrollIntoView —— 它可能连带滚动 window，把右栏的定位一起带偏。
 */
function followRail(no: string) {
  if (drawerOpen.value) return // 抽屉有自己的滚动位置，不抢
  const now = Date.now()
  if (now < railIdleUntil || now < foldUntil) return
  const list = railListEl.value
  if (!list) return
  const row = list.querySelector<HTMLElement>(`#nav-${current.value.slug}-${chapterKey(no)}`)
  if (!row) return
  const lr = list.getBoundingClientRect()
  const rr = row.getBoundingClientRect()
  const pad = 24
  if (rr.top >= lr.top && rr.bottom <= lr.bottom) return // 已完整可见
  const above = rr.bottom <= lr.top
  const below = rr.top >= lr.bottom
  if (!above && !below) return // 部分可见：不动，避免抖动
  list.scrollTop += above ? rr.top - lr.top - pad : rr.bottom - lr.bottom + pad
}

function touchRail() {
  railIdleUntil = Date.now() + RAIL_IDLE
}

/**
 * 把当前位置盖进「当前这一格历史」的 state。
 * 后退/前进要还原的是「离开这条记录时的那一屏」，所以每个条目必须各自记 y ——
 * 只记一个全局 lastScrollY 会把 A 格的偏移带到 B 格（表现为后退落到隔壁章节）。
 * url 传了才改地址栏；position 不改 history.length。
 */
function stampLocation(url?: string) {
  try {
    history.replaceState({ ...(history.state ?? {}), cp: { y: Math.round(window.scrollY) } }, '', url ?? location.href)
  } catch {
    /* 极少数环境禁 replaceState：位置记录失败只影响还原精度，不影响页面 */
  }
}

/** 滚动停稳 200ms 后盖章；滚动过程中不写，避免每帧一次 replaceState */
function stampSoon() {
  window.clearTimeout(stampTimer)
  stampTimer = window.setTimeout(() => stampLocation(), 200)
}

function queueChapterHash(no: string) {
  window.clearTimeout(hashTimer)
  hashTimer = window.setTimeout(() => {
    const url = `#${current.value.slug}-${chapterKey(no)}`
    if (location.hash === url) return
    stampLocation(url)
  }, 150)
}

function observeRows() {
  observer?.disconnect()
  const host = detailEl.value
  if (!host || typeof IntersectionObserver === 'undefined') return
  // observer 只当「该重算了」的信号，真正的判定在 recompute 里做
  observer = new IntersectionObserver(() => scheduleRecompute(), {
    rootMargin: `-${STICKY}px 0px -50% 0px`,
    threshold: 0,
  })
  host.querySelectorAll('.rm-ch').forEach((el) => observer?.observe(el))
}

watch([currentId, showAll], () => {
  void nextTick(() => {
    observeRows()
    scheduleRecompute()
  })
})

/* ============================ hash / 历史 ============================ */

/** slug 允许带横线（python-reverse），章节号是尾部两段数字 */
const HASH_RE = /^([a-z][a-z-]*?)(?:-(\d+)-(\d+))?$/

function parseHash(): { slug: string; no?: string } | null {
  const raw = location.hash.replace(/^#/, '')
  if (!raw) return null
  const m = HASH_RE.exec(raw)
  if (!m) return null
  const rm = roadmapBySlug(m[1])
  if (!rm) return null
  const no = m[2] && m[3] ? `${m[2]}.${m[3]}` : undefined
  if (no && !rm.chapters.some((c) => c.no === no)) return { slug: rm.slug }
  return { slug: rm.slug, no }
}

/**
 * 后退/前进：回到「我当时离开这一格时的那一屏」。
 *
 * 关键事实：Chromium 对「片段导航」（地址栏回车、页内锚链、location.hash 赋值）同样会先触发
 * popstate 再触发 hashchange，事件类型本身分不开「跳锚点」和「历史遍历」。
 * 两种意图于是用两个信号判断：
 *   ① history.length 是否增长 —— 增长 = 新条目 = 用户下了「跳这里」的指令；
 *   ② 该条目 state 里的 cp.y —— 遍历时还原这一格自己的位置。
 * 不能用一个全局 lastScrollY：那会把 A 格的偏移带到 B 格，后退就落到隔壁章节。
 */
function onPopState(e: PopStateEvent) {
  // 同步段先取完所有状态：异步里再读 event/history 容易拿到被后续操作改写后的值
  const cp = (e.state as { cp?: { y?: number } } | null)?.cp
  const isNewEntry = history.length > histLen
  histLen = history.length
  popHandledHash = location.hash // 紧随其后的 hashchange 不要当第二条指令再处理一遍
  const target = parseHash()
  const rm = target ? roadmapBySlug(target.slug) : undefined
  void restoreEntry(cp, isNewEntry, target, rm)
}

type Cp = { y?: number } | undefined
type HashTarget = { slug: string; no?: string } | null

async function restoreEntry(cp: Cp, isNewEntry: boolean, target: HashTarget, rm: Roadmap | undefined) {
  if (isNewEntry) {
    // 新条目 = 指令：有章节号就定位；只有路线就只切路线。
    // 刻意不 holdScroll：指令语义是「带我去这条路线」，该路线自己的头部就是落地位置，
    // 把上一条路线的滚动偏移带过来反而是错的。
    if (target?.no && rm) {
      void goChapter(rm.id, target.no, { push: false, hold: true })
      return
    }
    if (rm && rm.id !== currentId.value) switchRoadmap(rm.id, { push: false, scroll: false })
    return
  }
  if (cp && typeof cp.y === 'number') {
    // 遍历：还原这一格记录的位置
    if (rm && rm.id !== currentId.value) switchRoadmap(rm.id, { push: false, scroll: false })
    // 目标章节在「还有 N 个章节」后面时，DOM 里没有这一行：
    // 高亮没有落点、文档也太矮（夹取基准错），要先展开并把布局等出来。
    // 只在「目标章节存在但当前没渲染」时展开，否则后退到 3.2 也会把清单撑开。
    if (target?.no && !renderedChapters.value.some((c) => c.no === target.no)) {
      showAll.value = true
      await nextTick()
    }
    holdScroll(cp.y)
    // 位置回来了，但激活线在 132 + 1/4 视口（900 高 = 324），贴 132 的那一章会被下一章顶掉。
    // 条目里的 anchor 就是「当时在看的那一章」，按它钉住，否则后退会落到隔壁章节。
    if (target?.no && rm) pinChapter(target.no)
    return
  }
  // 老条目没有 cp（升级前留下的历史）：退回「尽量保持当前屏」
  if (target?.no && rm) {
    void goChapter(rm.id, target.no, { push: false, hold: true })
    return
  }
  const y0 = window.scrollY
  if (rm && rm.id !== currentId.value) switchRoadmap(rm.id, { push: false, scroll: false })
  holdScroll(y0)
}

/**
 * 兜底：某些浏览器对 location.hash 赋值只发 hashchange。
 * 已被 onPopState 处理过的这一格不重复处理。
 */
function onHashChange() {
  if (location.hash === popHandledHash) return
  popHandledHash = ''
  const target = parseHash()
  if (!target) return
  const rm = roadmapBySlug(target.slug)
  if (!rm) return
  if (target.no) {
    void goChapter(rm.id, target.no, { push: false, hold: true })
    return
  }
  if (rm.id === currentId.value) return
  switchRoadmap(rm.id, { push: false, scroll: false })
}

/**
 * 兜住 popstate 期间的滚动。
 * 全局 scrollBehavior 是 { top: 0 }，路由处理 popstate 时会同步把页面顶回页首
 * （实测 vue-router scrollToPosition({top:0}) 在 popstate 当帧就执行了）。
 * 这里只做「补偿回原值」，不主动改位置。
 */
function holdScroll(y: number) {
  if (y <= 0) return
  let frames = 0
  const tick = () => {
    if (Math.abs(window.scrollY - y) > 2) window.scrollTo({ top: y, behavior: 'auto' })
    if (++frames < 4) requestAnimationFrame(tick)
  }
  requestAnimationFrame(tick)
}

/* ============================ 抽屉（<900） ============================ */

function toggleDrawer() {
  if (drawerOpen.value) closeDrawer()
  else openDrawer()
}

function openDrawer() {
  if (Date.now() < drawerBusyUntil) return
  drawerBusyUntil = Date.now() + DRAWER_MS
  prevBodyOverflow = document.body.style.overflow
  document.body.style.overflow = 'hidden'
  drawerOpen.value = true
  liveText.value = '目录已打开'
  document.addEventListener('keydown', onDrawerKey)
  void nextTick(() => {
    // 焦点移到第一个组头：容器本身不可聚焦，移过去等于丢焦点
    railListEl.value?.querySelector<HTMLElement>('.rm-group__head')?.focus({ preventScroll: true })
  })
}

function closeDrawer(restoreFocus = true) {
  if (!drawerOpen.value) return
  document.removeEventListener('keydown', onDrawerKey)
  drawerOpen.value = false
  document.body.style.overflow = prevBodyOverflow
  if (!restoreFocus) return
  // 关抽屉后焦点归还「目录」；跨断点后按钮已 display:none，退到详情面板，别丢到 body
  const btn = railToggleEl.value
  if (btn && btn.getClientRects().length > 0) btn.focus({ preventScroll: true })
  else detailEl.value?.focus({ preventScroll: true })
}

function drawerFocusables(): HTMLElement[] {
  const rail = railEl.value
  if (!rail) return []
  return Array.from(rail.querySelectorAll<HTMLElement>('button:not([disabled])'))
    .filter((el) => !el.closest('[inert]') && el.getClientRects().length > 0)
}

function onDrawerKey(e: KeyboardEvent) {
  if (!drawerOpen.value) return
  if (e.key === 'Escape') {
    e.preventDefault()
    closeDrawer()
    return
  }
  // 焦点陷阱只在「抽屉打开 + 窄屏」时启用；宽屏的左栏是普通区域，圈住焦点是错的
  if (e.key !== 'Tab' || !isNarrow.value) return
  const nodes = drawerFocusables()
  if (!nodes.length) return
  const first = nodes[0]
  const last = nodes[nodes.length - 1]
  const active = document.activeElement as HTMLElement | null
  if (!e.shiftKey && active === last) {
    e.preventDefault()
    first.focus({ preventScroll: true })
  } else if (e.shiftKey && active === first) {
    e.preventDefault()
    last.focus({ preventScroll: true })
  }
}

/* ============================ /auth/me 与确认区 ============================ */

async function loadMe() {
  if (!auth.token) {
    meState.value = 'guest'
    meNotice.value = ''
    meNoticeAction.value = null
    return
  }
  meState.value = 'loading'
  meNotice.value = ''
  meNoticeAction.value = null
  try {
    const { data } = await http.get('/auth/me')
    const lid = Number(data?.learningPathId)
    const valid = Number.isInteger(lid) && lid >= 1 && lid <= ROADMAPS.length
    baseline.value = {
      learningPathId: valid ? lid : 0,
      targetRole: typeof data?.targetRole === 'string' ? data.targetRole : '',
      prepareWeeks: Number(data?.prepareWeeks) || 0,
    }
    meState.value = 'ready'
    routeNotice.value = valid ? '' : '你原来选的路线不在当前五条主线内，请重新确认。'
    if (!touched && !initialFromHash) {
      const want = valid ? lid : 1
      if (want !== currentId.value) switchRoadmap(want, { push: false, scroll: false, announce: false })
    }
    syncForm(current.value)
  } catch (e: unknown) {
    const status = (e as { status?: number })?.status
    if (status === 401) {
      // 只有 401 才登出：网络抖动当登出是最常见的误伤
      auth.logout()
      meState.value = 'guest'
      meNotice.value = '登录状态已过期，重新登录后可以保存你的选择。'
      meNoticeAction.value = 'login'
      return
    }
    meState.value = 'error'
    meNotice.value = `暂时读不到你的学习路线，已默认打开「${current.value.name}」。`
    meNoticeAction.value = 'retry'
  }
}

function validate(): boolean {
  const role = roleInput.value.trim()
  if (!role) {
    roleError.value = '请填写目标岗位'
    return false
  }
  if ([...role].length > 30) {
    roleError.value = '目标岗位请控制在 30 个字以内'
    return false
  }
  roleError.value = ''
  weeksInput.value = clampWeeks(weeksInput.value)
  return true
}

async function submit() {
  if (saving.value) return // 回车提交能绕过 disabled，入口必须自己拦
  if (baseState.value === 'A') {
    await router.push('/plan') // 已确认且未改动：不重发 POST
    return
  }
  if (!auth.token || meState.value !== 'ready') {
    // 未登录 / 读取失败：先去登录，回来仍落在 /path
    await router.push(loginTarget.value)
    return
  }
  if (!validate()) return

  const role = roleInput.value.trim()
  const weeks = clampWeeks(weeksInput.value)
  saving.value = true
  saveNotice.value = null
  try {
    const { data } = await http.post('/auth/learning-path', {
      targetRole: role,
      prepareWeeks: weeks,
      learningPathId: currentId.value,
    })
    auth.applySession(data)
    baseline.value = { learningPathId: currentId.value, targetRole: role, prepareWeeks: weeks }
    meState.value = 'ready'
    routeNotice.value = ''
    liveText.value = '路线已保存，正在打开学习计划'
    try {
      await http.post('/learning-plan/refresh')
    } catch (e) {
      // 失败静默：/plan 有「重新生成」入口，这里报警只会让人以为保存也失败了
      console.warn('[roadmap] 学习计划刷新失败', e)
    }
    await router.push(safeRedirect(route.query.redirect, '/plan'))
  } catch (e: unknown) {
    const status = (e as { status?: number })?.status
    const msg = (e as Error)?.message || ''
    if (status === 401) {
      saveNotice.value = { text: '登录状态已过期，请重新登录后再确认。', login: true }
    } else if (status === 429) {
      saveNotice.value = { text: '操作有点频繁，请稍等几秒再试。', retry: true }
    } else if (status === 400) {
      roleError.value = msg || '请填写目标岗位'
    } else {
      saveNotice.value = { text: '保存失败，你填写的内容已保留。请再试一次。', retry: true }
    }
  } finally {
    saving.value = false
  }
}

/* ============================ 生命周期 ============================ */

function onResize() {
  window.clearTimeout(resizeTimer)
  resizeTimer = window.setTimeout(() => scheduleRecompute(), 200)
}

function onMqChange(e: MediaQueryListEvent) {
  isNarrow.value = e.matches
  if (!e.matches && drawerOpen.value) closeDrawer(false)
}

async function init() {
  const target = parseHash()
  const deepNo = target?.no ?? null
  // 必须在 loadMe() 之前置位：/auth/me 可能比这里的后续 await 更早回来
  initialFromHash = target !== null
  const startId = (target && roadmapBySlug(target.slug)?.id) || 1
  currentId.value = startId
  expandedId.value = startId
  showAll.value = Boolean(deepNo)
  syncForm(current.value)

  if (auth.token) void loadMe()
  else meState.value = 'guest'

  await nextTick()
  observeRows()

  if (deepNo) {
    await nextFrame()
    const el = document.getElementById(`ch-${chapterKey(deepNo)}`)
    if (el) {
      const y = Math.max(0, el.getBoundingClientRect().top + window.scrollY - STICKY)
      window.scrollTo({ top: y, behavior: 'auto' })
      // 冷启动的首屏导航同样会被路由的 scrollBehavior 顶回页首，按住几帧
      holdScroll(y)
      // 深链同样钉住：刷新后保持「3.10 是当前」而不是被激活线推到 3.11
      pinChapter(deepNo)
    }
  }
  // 落地这一格也要有基线，否则第一次后退时它还没有 cp 可用
  stampLocation()
  scheduleRecompute()
}

onMounted(() => {
  mq = window.matchMedia('(max-width: 900px)')
  isNarrow.value = mq.matches
  mq.addEventListener('change', onMqChange)
  histLen = history.length
  // 后退/前进时浏览器默认会还原上一条历史记录的滚动位置，
  // 与「后退只切路线、不滚动」冲突（会把人拽回页首）。本页自管滚动，先接管再于卸载时还回去。
  prevScrollRestoration = history.scrollRestoration
  history.scrollRestoration = 'manual'
  window.addEventListener('scroll', scheduleRecompute, { passive: true })
  window.addEventListener('scroll', stampSoon, { passive: true })
  window.addEventListener('wheel', onUserScrollIntent, { passive: true })
  window.addEventListener('touchstart', onUserScrollIntent, { passive: true })
  // 拖滚动条 / 中键自动滚动不会有 wheel 事件，用 pointerdown 兜住
  window.addEventListener('pointerdown', onUserScrollIntent, { passive: true })
  window.addEventListener('keydown', onUserScrollIntent)
  window.addEventListener('resize', onResize)
  window.addEventListener('popstate', onPopState)
  window.addEventListener('hashchange', onHashChange)
  void init()
})

onBeforeUnmount(() => {
  observer?.disconnect()
  observer = null
  mq?.removeEventListener('change', onMqChange)
  mq = null
  window.removeEventListener('scroll', scheduleRecompute)
  window.removeEventListener('scroll', stampSoon)
  window.removeEventListener('wheel', onUserScrollIntent)
  window.removeEventListener('touchstart', onUserScrollIntent)
  window.removeEventListener('pointerdown', onUserScrollIntent)
  window.removeEventListener('keydown', onUserScrollIntent)
  window.removeEventListener('resize', onResize)
  window.removeEventListener('popstate', onPopState)
  window.removeEventListener('hashchange', onHashChange)
  document.removeEventListener('keydown', onDrawerKey)
  document.body.style.overflow = prevBodyOverflow
  if (prevScrollRestoration) history.scrollRestoration = prevScrollRestoration
  window.clearTimeout(hashTimer)
  window.clearTimeout(resizeTimer)
  window.clearTimeout(stampTimer)
  cancelAnimationFrame(pinRaf)
})
</script>

<style scoped>
/* ===== 页面头：本页 h1 覆盖成 28px，同屏还有 22px 的路线标题 ===== */
.page-head h1 {
  font-size: 28px;
  line-height: 1.18;
  letter-spacing: -0.9px;
}
.page-head__acts { display: none; }
.rm-me-notice { margin-bottom: 16px; }

/* ===== 两栏栅格：260 + 28 + 剩余 ===== */
.rm-layout {
  display: grid;
  grid-template-columns: 260px minmax(0, 1fr);
  column-gap: 28px;
  align-items: start;
  position: relative;
}
/* 栏间细线挂在容器上而不是 sticky 的左栏上，否则会停在目录最后一行下方悬空 */
.rm-layout::before {
  content: "";
  position: absolute;
  top: 0;
  bottom: 0;
  left: 260px;
  width: 1px;
  background: var(--line);
  pointer-events: none;
}

/* ===== 左：路线目录 ===== */
.rm-rail {
  position: sticky;
  top: calc(var(--topbar-h) + var(--subnav-h) + 24px);
  max-height: calc(100vh - var(--topbar-h) - var(--subnav-h) - 48px);
  display: flex;
  flex-direction: column;
  min-height: 0;
  padding-right: 20px;
}
.rm-rail__head {
  flex: none;
  display: flex;
  align-items: center;
  /* 顶部 20px 让标签基线贴住右卡 kicker（hero 是 24px 顶距） */
  padding: 20px 10px 10px;
  font-size: 11px;
  font-weight: 600;
  letter-spacing: 0.06em;
  color: var(--muted);
}
.rm-rail__list {
  flex: 1 1 auto;
  min-height: 0;
  overflow-y: auto;
  overscroll-behavior: contain;
  padding-bottom: 8px;
}

.rm-group { margin-bottom: 2px; }
.rm-group + .rm-group { margin-top: 6px; }

.rm-group__head {
  position: sticky;
  top: 0;
  z-index: 1;
  width: 100%;
  display: flex;
  align-items: center;
  gap: 8px;
  height: 34px;
  padding: 0 10px;
  border: 0;
  border-radius: 8px;
  background: var(--bg);
  color: var(--ink);
  font-family: inherit;
  font-size: 13px;
  font-weight: 600;
  letter-spacing: -0.1px;
  text-align: left;
  cursor: pointer;
  transition: background-color 160ms var(--ease), color 160ms var(--ease);
}
html[data-theme="dark"] .rm-group__head {
  background: color-mix(in srgb, var(--bg) 86%, transparent);
  -webkit-backdrop-filter: blur(10px);
  backdrop-filter: blur(10px);
}
.rm-group__head:hover { background: var(--line-soft); }
/* 序数「一、」用 400：中文只有 400/600/700 三档，500 在中文里会叠出半粗的脏边 */
.rm-group__head .idx { flex: none; color: var(--muted); font-weight: 400; }
.rm-group__head .nm {
  flex: 1;
  min-width: 0;
  overflow: hidden;
  text-overflow: ellipsis;
  white-space: nowrap;
}
.rm-chev {
  flex: none;
  width: 5px;
  height: 5px;
  margin-right: 2px;
  border-right: 1.6px solid currentColor;
  border-bottom: 1.6px solid currentColor;
  transform: rotate(-45deg);
  transform-origin: 50% 50%;
  transition: transform 160ms var(--ease);
  color: var(--muted);
}
.rm-group:not(.is-collapsed) .rm-chev { transform: rotate(45deg); color: var(--ink2); }
/* 当前路线只换字色：底色这一路视觉已经留给「当前章节」，两态不叠加 */
.rm-group.is-active > .rm-group__head { color: var(--brand-ink); }

/* 折叠：0fr ↔ 1fr。内层没有 min-height:0 高度不会归零 */
.rm-group__body {
  display: grid;
  grid-template-rows: 1fr;
  transition: grid-template-rows 160ms var(--ease);
}
.rm-group__body > .inner {
  overflow: hidden;
  min-height: 0;
  padding: 2px 0 0;
}
.rm-group.is-collapsed .rm-group__body { grid-template-rows: 0fr; }
.rm-group.is-collapsed .rm-group__body > .inner { padding-top: 0; }

.rm-item {
  width: 100%;
  display: flex;
  align-items: baseline;
  gap: 9px;
  height: 30px;
  padding: 0 10px 0 22px;
  border: 0;
  border-radius: 8px;
  background: transparent;
  color: var(--ink2);
  font-family: inherit;
  font-size: 13px;
  font-weight: 400;
  letter-spacing: -0.05px;
  text-align: left;
  cursor: pointer;
  scroll-margin-top: 136px;
  transition: background-color 160ms var(--ease), color 160ms var(--ease);
}
/* 编号固定 30px：3.10 / 3.11 是四位，26px 装不下会压到标题 */
.rm-item .n {
  flex: none;
  width: 30px;
  font-family: var(--font-mono);
  font-size: 11px;
  font-weight: 500;
  font-variant-numeric: tabular-nums;
  color: var(--muted);
  transition: color 160ms var(--ease);
}
.rm-item .t { min-width: 0; overflow: hidden; text-overflow: ellipsis; white-space: nowrap; }
.rm-item:hover { background: var(--line-soft); color: var(--ink); }
.rm-item:hover .n { color: var(--ink2); }
.rm-item.is-current { background: var(--brand-soft); color: var(--brand-ink); font-weight: 600; }
/* 数字留在 500：等宽位宽不变，滚动时左栏不会因字重变化抖一下 */
.rm-item.is-current .n { color: var(--brand-ink); }
.rm-item.is-current:hover { background: color-mix(in srgb, var(--brand) 8%, var(--brand-soft)); }

/* ===== 右：路线详情（深色按卡片档玻璃卡，且必须就地改写 --muted） ===== */
.rm-detail {
  background: var(--panel);
  border: 1px solid var(--line);
  border-radius: var(--radius);
  overflow: hidden;
}
.rm-detail:focus-visible { outline: 2px solid var(--brand); outline-offset: 2px; }
html[data-theme="dark"] .rm-detail {
  background-color: var(--glass-card-bg);
  background-image: linear-gradient(180deg, rgba(255, 255, 255, 0.035), rgba(255, 255, 255, 0) 96px);
  -webkit-backdrop-filter: var(--glass-blur-card);
  backdrop-filter: var(--glass-blur-card);
  border-color: var(--glass-hairline);
  box-shadow: var(--glass-elev-1);
  /* 不写这一句，深色下要点文字会掉到 4.5:1 以下 */
  --muted: var(--glass-ink2);
}

.rm-hero { padding: 24px 20px 18px; }
.rm-kicker {
  display: flex;
  align-items: center;
  gap: 7px;
  margin: 0 0 8px;
  font-size: 11px;
  font-weight: 400;
  letter-spacing: 0.05em;
  color: var(--muted);
}
.rm-kicker b {
  font-family: var(--font-mono);
  font-weight: 600;
  letter-spacing: 0;
  font-variant-numeric: tabular-nums;
  color: var(--ink2);
}
.rm-hero h2 {
  margin: 0 0 8px;
  font-size: 22px;
  line-height: 1.3;
  letter-spacing: -0.5px;
  font-weight: 700;
  color: var(--ink);
}
.rm-lede {
  margin: 0;
  max-width: 52em;
  font-size: 13.5px;
  line-height: 1.72;
  color: var(--muted);
}

.rm-meta {
  display: grid;
  grid-template-columns: repeat(4, minmax(0, 1fr));
  border-top: 1px solid var(--line);
  border-bottom: 1px solid var(--line);
}
.rm-meta > div { position: relative; padding: 11px 0 12px 18px; min-width: 0; }
.rm-meta > div:first-child { padding-left: 20px; }
.rm-meta > div + div::before {
  content: "";
  position: absolute;
  left: 0;
  top: 12px;
  bottom: 12px;
  width: 1px;
  background: var(--line);
}
.rm-meta .k {
  display: block;
  margin-bottom: 3px;
  font-size: 11px;
  letter-spacing: 0.04em;
  color: var(--muted);
}
.rm-meta .v {
  display: block;
  font-size: 13px;
  font-weight: 600;
  line-height: 1.35;
  color: var(--ink);
  overflow: hidden;
  text-overflow: ellipsis;
  white-space: nowrap;
}
.rm-meta .num { font-family: var(--font-mono); font-variant-numeric: tabular-nums; }

.rm-chapters { padding: 4px 0 0; }
.rm-ch {
  display: grid;
  grid-template-columns: 40px minmax(0, 1fr) 64px;
  column-gap: 14px;
  padding: 14px 20px;
  border-top: 1px solid var(--line-soft);
  scroll-margin-top: 136px;
  transition: background-color 160ms var(--ease);
}
.rm-ch:first-child { border-top: 0; }
.rm-ch:hover { background: var(--surface-soft); }
.rm-ch__n {
  padding-top: 2px;
  font-family: var(--font-mono);
  font-size: 11px;
  font-weight: 500;
  font-variant-numeric: tabular-nums;
  color: var(--muted);
}
.rm-ch h3 {
  margin: 0 0 6px;
  font-size: 14px;
  line-height: 1.45;
  letter-spacing: -0.15px;
  font-weight: 600;
  color: var(--ink);
}
.rm-points { margin: 0; padding: 0; list-style: none; display: grid; gap: 3px; }
.rm-points li {
  position: relative;
  padding-left: 13px;
  font-size: 12px;
  line-height: 1.7;
  color: var(--muted);
}
.rm-points li::before {
  content: "";
  position: absolute;
  left: 2px;
  top: 8.5px;
  width: 3px;
  height: 3px;
  border-radius: 50%;
  background: var(--line);
  border: 1px solid color-mix(in srgb, var(--ink) 22%, transparent);
}
.rm-ch__go {
  align-self: start;
  justify-self: end;
  padding-top: 1px;
  font-size: 12px;
  font-weight: 400;
  color: var(--brand-ink);
  text-decoration: none;
  white-space: nowrap;
  transition: color 160ms var(--ease);
}
.rm-ch__go:hover { color: var(--brand); }
.rm-ch__go span { display: inline-block; transition: transform 160ms var(--ease); }
.rm-ch__go:hover span { transform: translateX(2px); }
/* 详情内的当前章节：只留一道左缘细条，不重复左栏的浅底 */
.rm-ch.is-current { box-shadow: inset 2px 0 0 var(--brand); }
.rm-ch.is-current .rm-ch__n { color: var(--brand-ink); }
.rm-badge {
  display: inline-block;
  margin-left: 8px;
  padding: 0 5px;
  height: 16px;
  line-height: 15px;
  vertical-align: 1px;
  border-radius: 4px;
  border: 1px solid color-mix(in srgb, var(--brand) 24%, transparent);
  background: var(--brand-soft);
  color: var(--brand-ink);
  font-size: 10.5px;
  font-weight: 400;
  letter-spacing: 0;
}

.rm-more {
  display: flex;
  align-items: center;
  gap: 10px;
  padding: 10px 20px 14px 74px;
  border-top: 1px solid var(--line-soft);
  font-size: 12px;
  color: var(--muted);
}
.rm-more .bar { flex: 1; height: 1px; background: var(--line-soft); }

/* ===== 确认区：面板内的实底，不嵌套玻璃 ===== */
.rm-confirm {
  display: flex;
  align-items: flex-end;
  gap: 14px;
  flex-wrap: wrap;
  padding: 16px 20px 18px;
  border-top: 1px solid var(--line);
  background: var(--surface-soft);
}
.rm-confirm__notice { flex: 1 1 100%; margin: 0 0 2px; }
.field--role { flex: 1 1 240px; }
.field--weeks { flex: 0 0 128px; }
.rm-confirm .field > label { font-size: 12px; }
.field--weeks .input { font-family: var(--font-mono); font-variant-numeric: tabular-nums; }
/* placeholder 默认走 --faint（3.0:1），这两个框是唯一的填写示例，直接给 --muted（4.9:1）。
   试过 --muted 与白底 72% 混合（#949AA4，2.9:1），比 --faint 还差，弱化不能拿可读性换。 */
.rm-confirm .input::placeholder { color: var(--muted); }
.rm-confirm .input[readonly] { background: var(--surface-muted); color: var(--muted); }
.fld-err { margin: 0; font-size: 12px; color: var(--danger); }
.rm-confirm__acts {
  margin-left: auto;
  display: flex;
  align-items: center;
  gap: 12px;
  flex-wrap: wrap;
  justify-content: flex-end;
}
.rm-confirm__hint { font-size: 12px; color: var(--muted); }
/* 「保存中…」不是不可用：保留实底高对比，只用 disabled 拦重复提交 */
.rm-confirm .btn[aria-busy="true"],
.rm-confirm .btn[aria-busy="true"]:disabled {
  background: var(--solid-bg);
  border-color: var(--solid-border);
  color: var(--solid-ink);
  cursor: progress;
}

/* 遮罩用 --ink 而不是 --bg：浅色下 --bg 与页面同色，62% 等于没遮 */
.rm-scrim { display: none; }

/* ===== 1180：目录宽度不跟着缩（260 是长标题不截断的下限），让位靠 gutter ===== */
@media (max-width: 1180px) {
  .page-head h1 { font-size: 26px; letter-spacing: -0.8px; }
  .rm-layout { column-gap: 24px; }
  .rm-meta > div { padding-left: 14px; }
  .rm-meta > div:first-child { padding-left: 20px; }
}

/* ===== 1080：元信息 4 列会把「Java 后端 / 全栈工程师」挤成省略号，退成 2×2 ===== */
@media (max-width: 1080px) {
  .rm-meta { grid-template-columns: repeat(2, minmax(0, 1fr)); }
  .rm-meta > div:nth-child(3),
  .rm-meta > div:nth-child(4) { border-top: 1px solid var(--line); }
  .rm-meta > div:nth-child(3) { padding-left: 20px; }
  .rm-meta > div:nth-child(3)::before { display: none; }
}

/* ===== <900：单列 + 抽屉 ===== */
@media (max-width: 900px) {
  .page-head h1 { font-size: 23px; letter-spacing: -0.7px; }
  .page-head__acts { display: block; }

  .rm-scrim {
    display: block;
    position: fixed;
    inset: calc(var(--topbar-h) + var(--subnav-h)) 0 0 0;
    z-index: 34;
    background: color-mix(in srgb, var(--ink) 62%, transparent);
    border: 0;
    padding: 0;
    cursor: pointer;
    opacity: 0;
    pointer-events: none;
    transition: opacity 200ms var(--ease);
  }
  .rm-scrim.on { opacity: 1; pointer-events: auto; }
  /* 深色下 --ink 接近 #fff，必须显式给黑，否则遮罩会变成白雾 */
  html[data-theme="dark"] .rm-scrim { background: rgba(0, 0, 0, 0.62); }

  .rm-layout { grid-template-columns: minmax(0, 1fr); }
  .rm-layout::before { display: none; }

  /* 目录退回抽屉，复用 .sidebar 的同一条规则（不是新造一套浮层） */
  .rm-rail {
    position: fixed;
    inset: calc(var(--topbar-h) + var(--subnav-h)) auto 0 0;
    width: min(86vw, 320px);
    max-height: none;
    z-index: 35;
    padding: 18px 14px;
    border-right: 1px solid var(--line);
    background: var(--bg-elevated);
    box-shadow: var(--shadow-lg);
    transform: translateX(-105%);
    transition: transform 200ms var(--ease);
  }
  .rm-rail.open { transform: translateX(0); }
  .rm-rail__head { padding: 0 10px 10px; }
  /* 抽屉底是 --bg-elevated(#fff)，粘性组头不跟着换就会露出五条 --bg 灰带 */
  .rm-rail .rm-group__head { background: var(--bg-elevated); backdrop-filter: none; -webkit-backdrop-filter: none; }
  html[data-theme="dark"] .rm-rail .rm-group__head { background: var(--bg-elevated); }
  /* 触屏目标：组头 40 / 章节 38 */
  .rm-rail .rm-group__head { height: 40px; }
  .rm-rail .rm-item { height: 38px; }

  .rm-hero { padding: 20px 16px 16px; }
  .rm-ch { grid-template-columns: 34px minmax(0, 1fr); padding: 13px 16px; }
  .rm-ch__go { grid-column: 2; justify-self: start; margin-top: 8px; }
  .rm-more { padding-left: 64px; }
  .rm-confirm { padding: 14px 16px 16px; }
  .rm-confirm__acts { margin-left: 0; width: 100%; justify-content: space-between; }
  .field--weeks { flex: 0 0 112px; }
}

@media (max-width: 680px) {
  .rm-meta { grid-template-columns: minmax(0, 1fr); }
  .rm-meta > div { padding-left: 16px; }
  .rm-meta > div:first-child { padding-left: 16px; }
  .rm-meta > div:nth-child(3) { padding-left: 16px; }
  .rm-meta > div:nth-child(4) { padding-left: 16px; }
  .rm-meta > div + div::before { display: none; }
  .rm-meta > div + div { border-top: 1px solid var(--line); }
  .field--role,
  .field--weeks { flex: 1 1 100%; }
  .rm-confirm__acts { justify-content: space-between; }
  .rm-more { padding-left: 16px; }
}

@media (prefers-reduced-motion: reduce) {
  .rm-group__body,
  .rm-chev,
  .rm-item,
  .rm-group__head,
  .rm-ch,
  .rm-ch__go,
  .rm-ch__go span,
  .rm-rail,
  .rm-scrim { transition: none; }
}
</style>
