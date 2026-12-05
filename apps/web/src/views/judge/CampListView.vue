<template>
  <div class="page">
    <JudgeTabs />

    <header class="page-head">
      <div>
        <h1>项目集训营</h1>
      </div>
      <div class="page-actions">
        <button class="btn" type="button" @click="openAiCampPanel">AI 生成项目</button>
        <RouterLink class="btn ghost" to="/problems">题目列表</RouterLink>
        <RouterLink class="btn ghost" to="/practice">练习沙箱</RouterLink>
        <button class="btn ghost" type="button" :disabled="loading" @click="load">刷新</button>
      </div>
    </header>

    <div v-if="error && !craftOpen" class="notice notice--err">
      <div class="row">
        <span>{{ error }}</span>
        <button class="btn ghost sm" type="button" @click="error = ''">知道了</button>
      </div>
    </div>
    <p v-if="ok && !craftOpen" class="notice notice--ok">{{ ok }}</p>

    <Teleport to="body">
      <Transition name="craft-modal">
        <div
          v-if="craftOpen"
          class="craft-modal-root"
          role="presentation"
          @keydown.esc.stop.prevent="closeAiCampPanel"
        >
          <div class="craft-modal-backdrop" aria-hidden="true" @click="closeAiCampPanel" />
          <section
            class="craft-modal-panel panel"
            role="dialog"
            aria-modal="true"
            aria-labelledby="craft-modal-title"
            tabindex="-1"
            ref="craftPanelEl"
          >
            <header class="craft-modal-head">
              <div>
                <h2 id="craft-modal-title">AI 生成项目</h2>
                <p class="muted sm">澄清 → 预览方案 → 确认创建。模型不可用时模板降级。</p>
              </div>
              <div class="craft-modal-head-acts">
                <span class="tag plain">{{ genBusy ? '生成中…' : `个人营 ${mineCount}/20` }}</span>
                <button
                  class="btn ghost sm craft-close"
                  type="button"
                  aria-label="关闭"
                  :disabled="genBusy"
                  @click="closeAiCampPanel"
                >
                  <AppIcon name="close" :size="15" />
                </button>
              </div>
            </header>

            <div class="craft-modal-body">
              <p v-if="!auth.token" class="notice notice--warn">
                请先
                <RouterLink :to="{ path: '/login', query: { redirect: '/camps#ai-camp' } }">登录</RouterLink>
                后生成专属集训营（仅自己可见）。
              </p>
              <div v-else class="fields craft-fields">
                <label class="field wide">
                  <span>项目目标 <em class="req">必填</em></span>
                  <input
                    ref="goalInput"
                    class="input"
                    v-model="gen.goal"
                    placeholder="如：8 周内做出可上线的门店报损登记 MVP"
                    @change="persistGen"
                  />
                </label>
                <label class="field">
                  <span>行业/业务 <em class="req">建议</em></span>
                  <input
                    class="input"
                    v-model="gen.industry"
                    placeholder="如：连锁烘焙门店报损"
                    @change="persistGen"
                  />
                </label>
                <label class="field">
                  <span>目标用户/岗位 <em class="req">建议</em></span>
                  <input
                    class="input"
                    v-model="gen.targetRole"
                    placeholder="如：店长（每日闭店）/ Java 后端"
                    @change="persistGen"
                  />
                </label>
                <label class="field wide">
                  <span>可观察痛点 <em class="req">建议</em></span>
                  <textarea
                    class="textarea"
                    rows="2"
                    v-model="gen.painPoints"
                    placeholder="如：微信群照片+手写单，月底约 30% 对不上；单店月均报损约 8000 元但定位不到品类（无数据写需实测）"
                    @change="persistGen"
                  />
                </label>
                <label class="field wide">
                  <span>核心功能</span>
                  <textarea
                    class="textarea"
                    rows="2"
                    v-model="gen.coreFeatures"
                    placeholder="2–5 条，如：报损登记；品类/时段统计；闭店核对"
                    @change="persistGen"
                  />
                </label>
                <label class="field wide">
                  <span>技术偏好与约束</span>
                  <textarea
                    class="textarea"
                    rows="2"
                    v-model="gen.constraints"
                    placeholder="可写「无偏好」；如：小程序+Web；已有 MySQL；支付/短信 Mock；单机可跑"
                    @change="persistGen"
                  />
                </label>
                <label class="field wide">
                  <span>交付范围</span>
                  <input
                    class="input"
                    v-model="gen.deliveryScope"
                    placeholder="如：可上线 MVP；3 人 × 8 周（个人营会按预估小时切片）"
                    @change="persistGen"
                  />
                </label>
                <label class="field wide">
                  <span>其他偏好</span>
                  <input
                    class="input"
                    v-model="gen.preferences"
                    placeholder="如：偏后端模块划分；目录贴近现有仓库"
                    @change="persistGen"
                  />
                </label>
                <label class="field">
                  <span>难度</span>
                  <AppSelect v-model="gen.difficulty" :options="diffOptions" aria-label="难度" @change="persistGen" />
                </label>
                <label class="field">
                  <span>侧重点</span>
                  <AppSelect v-model="gen.focus" :options="focusOptions" aria-label="侧重点" @change="persistGen" />
                </label>
                <label class="field">
                  <span>预估时长（小时）</span>
                  <input
                    class="input"
                    type="number"
                    min="2"
                    max="40"
                    v-model.number="gen.estimatedHours"
                    @change="persistGen"
                  />
                </label>
                <div class="craft-foot">
                  <button
                    class="btn"
                    type="button"
                    :disabled="genBusy || !gen.goal.trim() || mineCount >= 20"
                    @click="runPreview"
                  >{{ genBusy ? '处理中…' : '校验并预览方案' }}</button>
                  <button class="btn ghost" type="button" :disabled="genBusy" @click="fillAskTemplate">填入提问模板</button>
                  <span class="muted tip-inline">先澄清缺失项 → 预览目录/模块 → 确认创建。</span>
                </div>
              </div>

              <div v-if="error" class="notice notice--err craft-block">
                <div class="row">
                  <span>{{ error }}</span>
                  <button class="btn ghost sm" type="button" @click="error = ''">知道了</button>
                </div>
              </div>
              <p v-if="ok" class="notice notice--ok craft-block">{{ ok }}</p>

              <div v-if="conflicts.length" class="notice notice--err craft-block">
                <strong>需求冲突</strong>
                <ul>
                  <li v-for="(c, i) in conflicts" :key="'cf'+i">{{ c }}</li>
                </ul>
                <p class="muted sm conflict-hint">须二选一后再生成：压缩范围（砍 P0 / 改 Demo），或延长工期 / 增加人力。</p>
                <ul v-if="genTips.length" class="tips-under">
                  <li v-for="(t, i) in genTips" :key="'ct'+i">{{ t }}</li>
                </ul>
              </div>

              <div v-if="clarifyQuestions.length" class="panel soft craft-block clarify">
                <h3>需要补充的信息</h3>
                <p class="muted sm">Agent 识别到缺口；答完再预览，或按默认假设继续。</p>
                <label v-for="q in clarifyQuestions" :key="q.id" class="field wide">
                  <span>{{ q.question }}</span>
                  <input
                    class="input"
                    v-model="clarifyAnswers[q.id]"
                    :placeholder="q.defaultValue || ''"
                  />
                  <span class="hint">{{ q.why }}</span>
                </label>
                <div class="craft-foot">
                  <button class="btn" type="button" :disabled="genBusy" @click="runPreview">用答复继续预览</button>
                  <button class="btn ghost" type="button" :disabled="genBusy" @click="runPreviewSkip">按默认假设继续</button>
                </div>
              </div>

              <div v-if="preview" class="panel soft craft-block preview">
                <div class="preview-head">
                  <div>
                    <h3>{{ preview.title }}</h3>
                    <p v-if="preview.planSummary" class="plan-sum">{{ preview.planSummary }}</p>
                    <p class="muted sm">{{ preview.summary }}</p>
                  </div>
                  <div class="tags">
                    <span class="diff" :data-d="preview.difficulty">{{ diffLabel(preview.difficulty) }}</span>
                    <span class="tag">{{ categoryLabel(preview.category) }}</span>
                    <span v-if="preview.scaleLevel" class="tag">定级 {{ preview.scaleLevel }}</span>
                    <span class="tag">约 {{ preview.estimatedHours || '—' }}h</span>
                    <span v-if="genTemplate" class="tag">模板降级</span>
                  </div>
                </div>

                <div class="preview-grid">
                  <section v-if="(preview.painPoints || []).length" class="wide">
                    <h4>痛点（T）</h4>
                    <ul>
                      <li v-for="(p, i) in preview.painPoints" :key="'pp'+i">{{ p }}</li>
                    </ul>
                  </section>
                  <section v-if="(preview.assumptions || []).length" class="wide">
                    <h4>假设与待确认</h4>
                    <ul>
                      <li v-for="(a, i) in preview.assumptions" :key="'as'+i">{{ a }}</li>
                    </ul>
                  </section>
                  <section v-if="(preview.outOfScope || []).length" class="wide">
                    <h4>范围外</h4>
                    <ul>
                      <li v-for="(o, i) in preview.outOfScope" :key="'os'+i">{{ o }}</li>
                    </ul>
                  </section>
                  <section>
                    <h4>目录结构</h4>
                    <ul class="mono-list">
                      <li v-for="(p, i) in preview.directoryTree || []" :key="'d'+i"><code>{{ p }}</code></li>
                    </ul>
                    <p v-if="!(preview.directoryTree || []).length" class="muted sm">（无）</p>
                  </section>
                  <section>
                    <h4>主要模块</h4>
                    <ul>
                      <li v-for="(m, i) in preview.modules || []" :key="'m'+i">
                        <b>{{ m.name }}</b> — {{ m.responsibility }}
                        <span v-if="m.dependsOn?.length" class="muted sm"> · 依赖 {{ m.dependsOn.join(', ') }}</span>
                      </li>
                    </ul>
                  </section>
                  <section>
                    <h4>关键配置</h4>
                    <ul>
                      <li v-for="(c, i) in preview.keyConfigs || []" :key="'k'+i">
                        <code>{{ c.path }}</code> — {{ c.purpose }}
                      </li>
                    </ul>
                  </section>
                  <section>
                    <h4>初始文件</h4>
                    <ul>
                      <li v-for="(f, i) in preview.initialFiles || []" :key="'f'+i">
                        <code>{{ f.path }}</code> — {{ f.purpose }}
                      </li>
                    </ul>
                  </section>
                  <section class="wide">
                    <h4>可扩展点</h4>
                    <ul>
                      <li v-for="(e, i) in preview.extensionPoints || []" :key="'e'+i">
                        <b>{{ e.name }}</b>：触发「{{ e.trigger }}」；预留 {{ e.designReserve }}
                      </li>
                    </ul>
                  </section>
                  <section class="wide">
                    <h4>训练阶段</h4>
                    <ol class="stages">
                      <li v-for="(s, i) in preview.stages || []" :key="'s'+i">
                        <b>{{ s.title }}</b>
                        <span class="muted"> — {{ s.summary }}</span>
                        <div class="muted sm">{{ (s.taskTitles || []).join(' · ') }}</div>
                      </li>
                    </ol>
                  </section>
                  <section v-if="preview.scaffold" class="wide">
                    <h4>实战物料（建营后自动落营）</h4>
                    <p class="muted sm">
                      {{ preview.scaffold.custom ? '按方案定制' : '注册领域' }}：
                      <b>{{ preview.scaffold.label }}</b>（<code>{{ preview.scaffold.entity }}</code>）·
                      {{ (preview.scaffold.fields || []).length }} 个字段 ·
                      业务动作：{{ preview.scaffold.action || '无' }}
                    </p>
                    <div class="scaffold-fields">
                      <span v-for="f in preview.scaffold.fields || []" :key="'sf'+f.name" class="tag plain">{{ f.label }}</span>
                    </div>
                    <p class="muted sm">含接口文档 / 基础框架 / 前端 / 后端 / 数据库五类物料，可在线预览、勾选获取或打包为可运行 ZIP。</p>
                  </section>
                </div>

                <label class="field wide">
                  <span>修改意见（迭代）</span>
                  <textarea
                    class="textarea"
                    rows="2"
                    v-model="revisionNotes"
                    placeholder="如：去掉支付模块；目录改成 monorepo；时长压到 8 小时"
                  />
                </label>
                <div class="craft-foot">
                  <button class="btn" type="button" :disabled="genBusy || mineCount >= 20" @click="runCreate">
                    {{ genBusy ? '创建中…' : '确认并创建集训营' }}
                  </button>
                  <button class="btn ghost" type="button" :disabled="genBusy || !revisionNotes.trim()" @click="runRevise">
                    按意见修订预览
                  </button>
                  <button class="btn ghost" type="button" :disabled="genBusy" @click="clearPreview">清空预览</button>
                </div>
              </div>

              <div v-if="genTips.length && !conflicts.length" class="gen-tips">
                <span v-if="genTemplate" class="tag">模板降级</span>
                <ul>
                  <li v-for="(t, i) in genTips" :key="'tip'+i">{{ t }}</li>
                </ul>
              </div>
            </div>
          </section>
        </div>
      </Transition>
    </Teleport>

    <Teleport to="body">
      <div
        v-if="genConfirmAction"
        class="gen-confirm-root"
        role="presentation"
        @keydown.esc.stop.prevent="cancelGenConfirm"
      >
        <div class="craft-modal-backdrop" aria-hidden="true" @click="cancelGenConfirm" />
        <section
          class="gen-confirm-panel panel"
          role="alertdialog"
          aria-modal="true"
          aria-labelledby="gen-confirm-title"
        >
          <div class="gen-confirm-head">
            <AppIcon name="warning" :size="19" />
            <h3 id="gen-confirm-title">AI 生成确认</h3>
          </div>
          <p class="gen-confirm-body">
            此操作将调用大模型生成 / 修订项目方案，<b>token 消耗量大</b>，耗时约 10–60 秒。确认要生成吗？
          </p>
          <p class="muted sm gen-confirm-tip">
            提示：预览确认后「确认创建」直接落库，不再调用大模型、不额外消耗 token。
          </p>
          <div class="gen-confirm-acts">
            <button class="btn ghost" type="button" @click="cancelGenConfirm">取消</button>
            <button class="btn" type="button" @click="acceptGenConfirm">确认生成</button>
          </div>
        </section>
      </div>
    </Teleport>

    <div class="filters">
      <button type="button" class="chip" :class="{ on: filter === 'all' }" @click="setFilter('all')">全部</button>
      <button type="button" class="chip" :class="{ on: filter === 'official' }" @click="setFilter('official')">官方</button>
      <button type="button" class="chip" :class="{ on: filter === 'mine' }" @click="setFilter('mine')">我的 AI</button>
      <button type="button" class="chip" :class="{ on: filter === 'active' }" @click="setFilter('active')">进行中</button>
      <button type="button" class="chip" :class="{ on: filter === 'erp' }" @click="setFilter('erp')">ERP</button>
      <button type="button" class="chip" :class="{ on: filter === 'wms' }" @click="setFilter('wms')">WMS</button>
      <button type="button" class="chip" :class="{ on: filter === 'ai-service' }" @click="setFilter('ai-service')">AI 客服</button>
      <button type="button" class="chip" :class="{ on: filter === 'o2o' }" @click="setFilter('o2o')">外卖</button>
      <button type="button" class="chip" :class="{ on: filter === 'crm' }" @click="setFilter('crm')">CRM</button>
    </div>

    <p v-if="loading" class="empty">集训营加载中…</p>

    <div v-else-if="visibleCamps.length" class="camp-grid">
      <article v-for="c in visibleCamps" :key="c.id" class="panel ccard">
        <RouterLink class="stretch" :to="`/camps/${c.slug}`" :aria-label="`打开 ${c.title}`" />
        <div class="ctop">
          <span class="diff" :data-d="c.difficulty">{{ diffLabel(c.difficulty) }}</span>
          <span class="tag">{{ categoryLabel(c.category) }}</span>
          <span v-if="c.source === 'AI'" class="badge ai">AI</span>
          <span v-if="c.mine" class="badge">我的</span>
          <span v-if="c.templateResult" class="badge">模板</span>
          <span v-if="c.started" class="badge">进行中</span>
          <span v-if="c.progressPercent >= 100" class="badge ok">已完成</span>
        </div>
        <h2>{{ c.title }}</h2>
        <p class="desc">{{ c.summary }}</p>
        <div class="bar" aria-hidden="true">
          <i :style="{ width: `${c.progressPercent || 0}%` }" />
        </div>
        <div class="cfoot">
          <span class="meta">
            {{ c.problemDone || 0 }}/{{ c.problemTotal || 0 }} 题 ·
            {{ c.taskDone || 0 }}/{{ c.taskTotal || 0 }} 任务 ·
            约 {{ c.estimatedHours || '—' }}h
          </span>
          <span class="go">进入营 <AppIcon name="arrow-right" :size="13" /></span>
        </div>
        <div v-if="c.mine" class="card-acts">
          <button class="btn ghost sm" type="button" :disabled="deleting === c.slug" @click.stop="removeCamp(c)">
            {{ deleting === c.slug ? '删除中…' : '删除' }}
          </button>
        </div>
      </article>
    </div>
    <p v-else-if="!loading" class="empty">
      <template v-if="filter !== 'all' && camps.length">
        当前筛选下没有集训营。
        <button class="linkish" type="button" @click="setFilter('all')">看全部</button>
      </template>
      <template v-else>
        暂无集训营。
        <button class="linkish" type="button" @click="openAiCampPanel">用 AI 生成一个</button>
        ，或去
        <RouterLink to="/problems">题库</RouterLink>
        。
      </template>
    </p>
  </div>
</template>

<script setup lang="ts">
import { computed, nextTick, onMounted, onUnmounted, reactive, ref, watch } from 'vue'
import { useRoute, useRouter } from 'vue-router'
import AppIcon from '../../components/AppIcon.vue'
import AppSelect from '../../components/AppSelect.vue'
import JudgeTabs from '../../components/judge/JudgeTabs.vue'
import { http } from '../../api/http'
import { useAuthStore } from '../../stores/auth'
import type { CampSummary } from '../../types/camp'

type CampFilter = 'all' | 'official' | 'mine' | 'active' | 'erp' | 'wms' | 'ai-service' | 'o2o' | 'crm'
const SCENARIO_FILTERS = new Set(['erp', 'wms', 'ai-service', 'o2o', 'crm'])
const GEN_KEY = 'codepath.camp.generateForm'
const auth = useAuthStore()
const route = useRoute()
const router = useRouter()
const camps = ref<CampSummary[]>([])
const loading = ref(false)
const error = ref('')
const ok = ref('')
const genBusy = ref(false)
const deleting = ref<string | null>(null)
const genTips = ref<string[]>([])
const genTemplate = ref(false)
const filter = ref<CampFilter>(parseFilter(route.query.filter))
const goalInput = ref<HTMLInputElement | null>(null)
const craftOpen = ref(false)
const craftPanelEl = ref<HTMLElement | null>(null)

function parseFilter(raw: unknown): CampFilter {
  const v = typeof raw === 'string' ? raw : ''
  if (v === 'official' || v === 'mine' || v === 'active') return v
  if (SCENARIO_FILTERS.has(v)) return v as CampFilter
  return 'all'
}

function setFilter(next: CampFilter) {
  filter.value = next
  void router.replace({ query: next === 'all' ? {} : { filter: next } })
}

const saved = (() => {
  try {
    const raw = localStorage.getItem(GEN_KEY)
    return raw ? JSON.parse(raw) : null
  } catch {
    return null
  }
})()

const gen = reactive({
  goal: saved?.goal || '两周内完成外卖订单履约最小闭环',
  industry: saved?.industry || '',
  targetRole: saved?.targetRole || 'Java 后端',
  painPoints: saved?.painPoints || '',
  deliveryScope: saved?.deliveryScope || '',
  difficulty: saved?.difficulty || 'MEDIUM',
  focus: saved?.focus || '外卖履约',
  estimatedHours: saved?.estimatedHours || 12,
  coreFeatures: saved?.coreFeatures || '',
  constraints: saved?.constraints || '',
  preferences: saved?.preferences || '',
})

type ClarifyQ = { id: string; question: string; why?: string; defaultValue?: string }
type PlanPreview = {
  title?: string
  planSummary?: string
  summary?: string
  difficulty?: string
  category?: string
  scaleLevel?: string
  estimatedHours?: number
  assumptions?: string[]
  painPoints?: string[]
  outOfScope?: string[]
  directoryTree?: string[]
  modules?: { name: string; responsibility: string; dependsOn?: string[] }[]
  keyConfigs?: { path: string; purpose: string; notes?: string }[]
  initialFiles?: { path: string; purpose: string }[]
  extensionPoints?: { name: string; trigger: string; designReserve: string }[]
  stages?: { title: string; summary: string; taskTitles?: string[] }[]
  scaffold?: {
    custom?: boolean
    domain?: string
    entity?: string
    label?: string
    base?: string
    action?: string
    fields?: { name: string; label: string }[]
    kinds?: string[]
  }
}

const conflicts = ref<string[]>([])
const clarifyQuestions = ref<ClarifyQ[]>([])
const clarifyAnswers = reactive<Record<string, string>>({})
const preview = ref<PlanPreview | null>(null)
const genConfirmAction = ref<(() => void) | null>(null)

function confirmGen(action: () => void) {
  genConfirmAction.value = action
}

function acceptGenConfirm() {
  const action = genConfirmAction.value
  genConfirmAction.value = null
  action?.()
}

function cancelGenConfirm() {
  genConfirmAction.value = null
}
const planJson = ref('')
const revisionNotes = ref('')

const diffOptions = [
  { value: 'EASY', label: '简单' },
  { value: 'MEDIUM', label: '中等' },
  { value: 'HARD', label: '困难' },
]

const focusOptions = [
  { value: 'ERP进销存', label: 'ERP 进销存' },
  { value: 'WMS仓储', label: 'WMS 仓储' },
  { value: 'AI智能客服', label: 'AI 智能客服' },
  { value: '外卖履约', label: '外卖履约' },
  { value: 'CRM线索', label: 'CRM 线索' },
  { value: '后端实践', label: '后端实践' },
  { value: '综合实践', label: '综合实践' },
]

const mineCount = computed(() => camps.value.filter((c) => c.mine).length)

function sortCamps(list: CampSummary[]) {
  return [...list].sort((a, b) => {
    const am = a.mine ? 1 : 0
    const bm = b.mine ? 1 : 0
    if (am !== bm) return bm - am
    const aa = a.started && (a.progressPercent || 0) < 100 ? 1 : 0
    const ba = b.started && (b.progressPercent || 0) < 100 ? 1 : 0
    if (aa !== ba) return ba - aa
    const ap = a.progressPercent || 0
    const bp = b.progressPercent || 0
    if (ap !== bp) return bp - ap
    return String(a.title || '').localeCompare(String(b.title || ''), 'zh')
  })
}

const visibleCamps = computed(() => {
  let list = camps.value
  if (filter.value === 'official') list = list.filter((c) => !c.mine && c.source !== 'AI')
  else if (filter.value === 'mine') list = list.filter((c) => c.mine)
  else if (filter.value === 'active') list = list.filter((c) => c.started && (c.progressPercent || 0) < 100)
  else if (SCENARIO_FILTERS.has(filter.value)) list = list.filter((c) => c.category === filter.value)
  return sortCamps(list)
})

function diffLabel(d?: string) {
  return d === 'EASY' ? '简单' : d === 'MEDIUM' ? '中等' : d === 'HARD' ? '困难' : d || '—'
}

function categoryLabel(c?: string) {
  const map: Record<string, string> = {
    erp: 'ERP',
    wms: 'WMS',
    'ai-service': 'AI 客服',
    o2o: '外卖',
    crm: 'CRM',
    basics: '入门',
    algorithm: '算法',
    backend: '后端',
    frontend: '前端',
    general: '综合',
  }
  return (c && map[c]) || c || '综合'
}

function persistGen() {
  try {
    localStorage.setItem(GEN_KEY, JSON.stringify({ ...gen }))
  } catch {
    /* ignore */
  }
}

function flashOk(msg: string) {
  ok.value = msg
  window.setTimeout(() => {
    if (ok.value === msg) ok.value = ''
  }, 2400)
}

async function load() {
  loading.value = true
  error.value = ''
  try {
    const { data } = await http.get('/camps')
    camps.value = Array.isArray(data) ? data : []
  } catch (e: any) {
    error.value = e?.message || '加载失败'
  } finally {
    loading.value = false
  }
}

async function prefillRole() {
  if (!auth.token || (saved?.targetRole && saved.targetRole !== 'Java 后端')) return
  try {
    const { data } = await http.get('/auth/me')
    if (data?.targetRole) gen.targetRole = data.targetRole
    persistGen()
  } catch {
    /* ignore */
  }
}

function basePayload(extra: Record<string, unknown> = {}) {
  const answers = clarifyQuestions.value
    .map((q) => ({
      id: q.id,
      answer: (clarifyAnswers[q.id] || q.defaultValue || '').trim(),
    }))
    .filter((a) => a.answer)
  return {
    goal: gen.goal.trim(),
    industry: gen.industry.trim(),
    targetRole: gen.targetRole.trim(),
    painPoints: gen.painPoints.trim(),
    deliveryScope: gen.deliveryScope.trim(),
    difficulty: gen.difficulty,
    focus: gen.focus,
    estimatedHours: gen.estimatedHours,
    coreFeatures: gen.coreFeatures.trim(),
    constraints: gen.constraints.trim(),
    preferences: gen.preferences.trim(),
    clarificationAnswers: answers,
    ...extra,
  }
}

function fillAskTemplate() {
  gen.goal = '8 周内做出可上线的门店报损登记 MVP'
  gen.industry = '连锁烘焙 · 门店报损'
  gen.targetRole = '店长（每日闭店）+ 运营督导'
  gen.painPoints =
    'T1：微信群发照片+手写单，月底约 30% 对不上（需实测）\nT2：单店月均报损约 8000 元，定位不到品类与时段（估算）'
  gen.coreFeatures = '闭店报损登记\n品类/时段统计\n督导抽查核对'
  gen.constraints = '无强偏好；小程序 + Web 后台；已有 MySQL 与 2核4G；支付/短信 Mock；不额外采购'
  gen.deliveryScope = '可上线 MVP；3 人 × 8 周（个人营按预估小时切片）'
  gen.preferences = '偏后端模块划分；目录清晰可本地跑'
  gen.focus = 'ERP进销存'
  gen.difficulty = 'MEDIUM'
  gen.estimatedHours = 16
  persistGen()
  flashOk('已填入提问模板，可按需改后再预览')
  void nextTick(() => goalInput.value?.focus())
}

function applyGenerateResult(data: any) {
  genTips.value = Array.isArray(data?.tips) ? data.tips : []
  genTemplate.value = !!data?.templateResult
  conflicts.value = Array.isArray(data?.conflicts) ? data.conflicts : []
  const status = data?.status || (data?.camp ? 'CREATED' : '')

  if (status === 'NEED_CLARIFICATION') {
    clarifyQuestions.value = Array.isArray(data?.questions) ? data.questions : []
    for (const q of clarifyQuestions.value) {
      if (q?.id && clarifyAnswers[q.id] == null) {
        clarifyAnswers[q.id] = q.defaultValue || ''
      }
    }
    preview.value = null
    planJson.value = ''
    return
  }

  if (status === 'CONFLICT') {
    clarifyQuestions.value = []
    preview.value = null
    planJson.value = ''
    return
  }

  if (status === 'PREVIEW') {
    clarifyQuestions.value = []
    conflicts.value = []
    preview.value = data?.preview || null
    planJson.value = data?.planJson || ''
    flashOk('方案已预览，确认后可创建集训营')
    return
  }

  if (status === 'CREATED' || data?.camp?.slug) {
    clarifyQuestions.value = []
    conflicts.value = []
    preview.value = data?.preview || null
    planJson.value = data?.planJson || ''
    const warns = Array.isArray(data?.camp?.warnings) ? data.camp.warnings : []
    if (warns.length) {
      genTips.value = [
        ...genTips.value,
        `有 ${warns.length} 项题目/课时不可用，已降级为说明任务`,
        ...warns.slice(0, 6),
      ]
    }
    return data.camp.slug as string
  }
  return undefined
}

function runPreview() {
  confirmGen(doPreview)
}

async function doPreview() {
  if (!auth.token || !gen.goal.trim()) return
  genBusy.value = true
  error.value = ''
  ok.value = ''
  persistGen()
  try {
    const { data } = await http.post('/camps/generate', basePayload({ action: 'PREVIEW' }), { timeout: 90000 })
    applyGenerateResult(data)
  } catch (e: any) {
    error.value = e?.message || '预览失败'
  } finally {
    genBusy.value = false
  }
}

function runPreviewSkip() {
  confirmGen(doPreviewSkip)
}

async function doPreviewSkip() {
  if (!auth.token || !gen.goal.trim()) return
  genBusy.value = true
  error.value = ''
  ok.value = ''
  persistGen()
  try {
    const { data } = await http.post(
      '/camps/generate',
      basePayload({ action: 'PREVIEW', skipClarification: true }),
      { timeout: 90000 },
    )
    applyGenerateResult(data)
  } catch (e: any) {
    error.value = e?.message || '预览失败'
  } finally {
    genBusy.value = false
  }
}

function runRevise() {
  confirmGen(doRevise)
}

async function doRevise() {
  if (!auth.token || !planJson.value || !revisionNotes.value.trim()) return
  genBusy.value = true
  error.value = ''
  ok.value = ''
  try {
    const { data } = await http.post(
      '/camps/generate',
      basePayload({
        action: 'REVISE',
        skipClarification: true,
        revisionNotes: revisionNotes.value.trim(),
        previousPlanJson: planJson.value,
      }),
      { timeout: 90000 },
    )
    applyGenerateResult(data)
    revisionNotes.value = ''
  } catch (e: any) {
    error.value = e?.message || '修订失败'
  } finally {
    genBusy.value = false
  }
}

async function runCreate() {
  if (!auth.token) return
  if (mineCount.value >= 20) {
    error.value = '个人集训营已达上限（20），请先删除不用的营'
    return
  }
  if (!planJson.value) {
    error.value = '请先预览方案再创建'
    return
  }
  genBusy.value = true
  error.value = ''
  ok.value = ''
  try {
    const { data } = await http.post(
      '/camps/generate',
      basePayload({
        action: 'CREATE',
        skipClarification: true,
        confirmedPlanJson: planJson.value,
        templateResult: genTemplate.value,
      }),
      { timeout: 90000 },
    )
    const slug = applyGenerateResult(data)
    flashOk(data?.templateResult ? '已用模板创建集训营' : '集训营已创建')
    await load()
    closeAiCampPanel()
    if (slug) await router.push(`/camps/${slug}`)
  } catch (e: any) {
    error.value = e?.message || '创建失败'
  } finally {
    genBusy.value = false
  }
}

function clearPreview() {
  preview.value = null
  planJson.value = ''
  conflicts.value = []
  clarifyQuestions.value = []
  revisionNotes.value = ''
  genTips.value = []
}

async function removeCamp(c: CampSummary) {
  if (!c?.slug || !c.mine) return
  if (!window.confirm(`确定删除「${c.title}」？进度将一并清除。`)) return
  deleting.value = c.slug
  error.value = ''
  try {
    await http.delete(`/camps/${encodeURIComponent(c.slug)}`)
    flashOk('已删除')
    await load()
  } catch (e: any) {
    error.value = e?.message || '删除失败'
  } finally {
    deleting.value = null
  }
}

watch(
  () => route.query.filter,
  (v) => {
    filter.value = parseFilter(v)
  },
)

function lockBodyScroll(lock: boolean) {
  if (typeof document === 'undefined') return
  document.body.style.overflow = lock ? 'hidden' : ''
}

async function openAiCampPanel() {
  craftOpen.value = true
  lockBodyScroll(true)
  if (route.hash !== '#ai-camp') {
    await router.replace({ path: route.path, query: route.query, hash: '#ai-camp' })
  }
  await nextTick()
  craftPanelEl.value?.focus()
  goalInput.value?.focus()
}

function closeAiCampPanel() {
  if (genBusy.value) return
  craftOpen.value = false
  lockBodyScroll(false)
  if (route.hash === '#ai-camp') {
    void router.replace({ path: route.path, query: route.query, hash: '' })
  }
}

watch(
  () => route.hash,
  (hash) => {
    if (hash === '#ai-camp') void openAiCampPanel()
    else if (craftOpen.value && hash !== '#ai-camp') closeAiCampPanel()
  },
)

onMounted(async () => {
  await load()
  await prefillRole()
  if (route.hash === '#ai-camp' || window.location.hash === '#ai-camp') {
    // 显式深链：无论是否登录都打开（未登录会在提交时提示登录）
    await openAiCampPanel()
  } else if (!camps.value.length && auth.token) {
    // 无营时自动引导生成；但匿名用户不应被强制弹面板（官方营对匿名可见）
    await openAiCampPanel()
  }
})

onUnmounted(() => {
  lockBodyScroll(false)
})
</script>

<style scoped>
.scaffold-fields { display: flex; flex-wrap: wrap; gap: 6px; margin: 6px 0; }

.gen-confirm-root {
  position: fixed;
  inset: 0;
  z-index: 90;
  display: grid;
  place-items: center;
  padding: 24px 16px;
}
.gen-confirm-panel {
  position: relative;
  z-index: 1;
  width: min(440px, 100%);
  padding: 18px 20px;
  box-shadow: 0 24px 64px color-mix(in srgb, #0b1220 28%, transparent);
}
.gen-confirm-head {
  display: flex;
  align-items: center;
  gap: 8px;
  margin-bottom: 10px;
  color: #b7791f;
}
.gen-confirm-head h3 { margin: 0; font-size: 16px; font-weight: 650; color: var(--ink); }
.gen-confirm-body { margin: 0 0 8px; font-size: 13.5px; line-height: 1.7; color: var(--ink2); }
.gen-confirm-body b { color: #b7791f; }
.gen-confirm-tip { margin: 0 0 14px; }
.gen-confirm-acts { display: flex; justify-content: flex-end; gap: 8px; }

.craft-modal-root {
  position: fixed;
  inset: 0;
  z-index: 80;
  display: grid;
  place-items: center;
  padding: 24px 16px;
}
.craft-modal-backdrop {
  position: absolute;
  inset: 0;
  background: color-mix(in srgb, #0b1220 48%, transparent);
  backdrop-filter: blur(2px);
}
.craft-modal-panel {
  position: relative;
  z-index: 1;
  width: min(920px, 100%);
  max-height: min(88vh, 920px);
  display: flex;
  flex-direction: column;
  padding: 0;
  overflow: hidden;
  box-shadow: 0 24px 64px color-mix(in srgb, #0b1220 28%, transparent);
}
.craft-modal-head {
  display: flex;
  align-items: flex-start;
  justify-content: space-between;
  gap: 12px;
  padding: 18px 20px 12px;
  border-bottom: 1px solid var(--line-soft);
}
.craft-modal-head h2 {
  margin: 0 0 4px;
  font-size: 1.15rem;
}
.craft-modal-head-acts {
  display: flex;
  align-items: center;
  gap: 8px;
  flex-shrink: 0;
}
.craft-close {
  display: inline-flex;
  align-items: center;
  justify-content: center;
  width: 32px;
  height: 32px;
  padding: 0;
}
.craft-modal-body {
  padding: 16px 20px 20px;
  overflow: auto;
  overscroll-behavior: contain;
}
.craft-modal-enter-active,
.craft-modal-leave-active {
  transition: opacity 160ms ease;
}
.craft-modal-enter-active .craft-modal-panel,
.craft-modal-leave-active .craft-modal-panel {
  transition: transform 180ms ease, opacity 160ms ease;
}
.craft-modal-enter-from,
.craft-modal-leave-to { opacity: 0; }
.craft-modal-enter-from .craft-modal-panel,
.craft-modal-leave-to .craft-modal-panel {
  opacity: 0;
  transform: translateY(10px) scale(0.98);
}
.craft-fields {
  display: grid;
  grid-template-columns: repeat(2, minmax(0, 1fr));
  gap: 12px;
}
.field > span { font-size: 12.5px; font-weight: 600; color: var(--ink2); }
.field.wide { grid-column: 1 / -1; }
.craft-foot {
  grid-column: 1 / -1;
  display: flex;
  align-items: center;
  gap: 12px;
  flex-wrap: wrap;
}
.tip-inline { font-size: 12.5px; }
.req { color: var(--danger); font-style: normal; font-weight: 600; font-size: 11px; margin-left: 4px; }
.craft-block { margin-top: 14px; }
.craft-block h3 { margin: 0 0 6px; font-size: 1rem; }
.craft-block h4 { margin: 0 0 8px; font-size: 0.85rem; color: var(--ink2); }
.craft-block ul, .craft-block ol { margin: 0; padding-left: 1.15rem; line-height: 1.6; font-size: 13px; }
.panel.soft {
  background: color-mix(in srgb, var(--panel) 80%, transparent);
  border: 1px solid var(--line);
  padding: 14px 16px;
  border-radius: var(--radius-md, 12px);
}
.clarify .hint { display: block; margin-top: 4px; font-size: 12px; color: var(--muted); }
.sm { font-size: 12.5px; }
.preview-head {
  display: flex;
  justify-content: space-between;
  gap: 12px;
  flex-wrap: wrap;
  margin-bottom: 12px;
}
.preview-head .tags { display: flex; flex-wrap: wrap; gap: 6px; align-items: flex-start; }
.plan-sum {
  margin: 6px 0 4px;
  font-size: 13.5px;
  line-height: 1.55;
  color: var(--ink2);
}
.conflict-hint { margin: 8px 0 0; }
.tips-under {
  margin: 8px 0 0;
  padding-left: 1.1em;
  font-size: 12.5px;
  color: var(--muted);
}
.preview-grid {
  display: grid;
  grid-template-columns: repeat(2, minmax(0, 1fr));
  gap: 14px 18px;
  margin-bottom: 12px;
}
.preview-grid .wide { grid-column: 1 / -1; }
.mono-list code, .preview-grid code {
  font-family: var(--font-mono, ui-monospace, monospace);
  font-size: 12px;
}
.stages { padding-left: 1.2rem; }
.gen-tips {
  margin-top: 14px;
  padding-top: 12px;
  border-top: 1px solid var(--line-soft);
}
.gen-tips ul {
  margin: 8px 0 0;
  padding-left: 1.1rem;
  font-size: 12.8px;
  color: var(--muted);
  line-height: 1.65;
}
@media (max-width: 720px) {
  .preview-grid { grid-template-columns: 1fr; }
}

.filters {
  display: flex;
  flex-wrap: wrap;
  gap: 8px;
  margin: 0 0 16px;
}
.chip {
  border: 1px solid var(--line);
  background: var(--panel);
  color: var(--ink2);
  border-radius: 999px;
  padding: 5px 12px;
  font-size: 12.5px;
  cursor: pointer;
}
.chip:hover { border-color: var(--link-hover-border, var(--line)); color: var(--ink); }
.chip.on {
  border-color: color-mix(in srgb, var(--brand) 35%, var(--line));
  background: color-mix(in srgb, var(--brand) 10%, transparent);
  color: var(--brand-ink, var(--ink));
  font-weight: 600;
}

.camp-grid {
  display: grid;
  grid-template-columns: repeat(auto-fill, minmax(280px, 1fr));
  gap: 14px;
}
.ccard {
  position: relative;
  padding: 18px 18px 16px;
  display: grid;
  gap: 8px;
  transition: border-color 180ms var(--ease), box-shadow 180ms var(--ease), transform 180ms var(--ease);
}
.ccard:hover {
  border-color: var(--link-hover-border, var(--line));
  box-shadow: var(--shadow-md);
  transform: translateY(-2px);
}
.stretch {
  position: absolute;
  inset: 0;
  z-index: 1;
  border-radius: inherit;
}
.ctop {
  display: flex;
  align-items: center;
  gap: 8px;
  flex-wrap: wrap;
}
.diff {
  font-size: 11.5px;
  font-weight: 650;
  padding: 2px 8px;
  border-radius: 999px;
  border: 1px solid var(--line);
  color: var(--ink2);
}
.diff[data-d='EASY'] {
  color: var(--ok);
  border-color: color-mix(in srgb, var(--ok) 30%, var(--line));
  background: color-mix(in srgb, var(--ok) 10%, transparent);
}
.diff[data-d='MEDIUM'] {
  color: #b7791f;
  border-color: color-mix(in srgb, #b7791f 28%, var(--line));
  background: color-mix(in srgb, #b7791f 8%, transparent);
}
.diff[data-d='HARD'] {
  color: var(--danger);
  border-color: color-mix(in srgb, var(--danger) 28%, var(--line));
  background: color-mix(in srgb, var(--danger) 8%, transparent);
}
.badge {
  font-size: 11px;
  font-weight: 650;
  padding: 2px 8px;
  border-radius: 999px;
  border: 1px solid var(--line);
  color: var(--ink2);
  background: var(--surface-soft);
}
.badge.ai {
  color: var(--brand-ink, var(--brand));
  border-color: color-mix(in srgb, var(--brand) 30%, var(--line));
  background: color-mix(in srgb, var(--brand) 10%, transparent);
}
.badge.ok {
  color: var(--ok);
  border-color: color-mix(in srgb, var(--ok) 30%, var(--line));
  background: color-mix(in srgb, var(--ok) 10%, transparent);
}
.ccard h2 {
  margin: 0;
  font-size: 17px;
  letter-spacing: -0.3px;
  color: var(--ink);
}
.desc {
  margin: 0;
  font-size: 13px;
  line-height: 1.65;
  color: var(--muted);
  display: -webkit-box;
  -webkit-line-clamp: 3;
  -webkit-box-orient: vertical;
  overflow: hidden;
  min-height: 3.9em;
}
.bar {
  height: 6px;
  border-radius: 99px;
  background: var(--line-soft);
  overflow: hidden;
  margin-top: 4px;
}
.bar i {
  display: block;
  height: 100%;
  border-radius: 99px;
  background: var(--brand, #1677ff);
  transition: width 320ms var(--ease);
}
.cfoot {
  display: flex;
  align-items: center;
  justify-content: space-between;
  gap: 10px;
  flex-wrap: wrap;
  margin-top: 2px;
}
.meta { font-size: 12px; color: var(--faint); }
.go {
  display: inline-flex;
  align-items: center;
  gap: 4px;
  font-size: 12.5px;
  color: var(--brand-ink, var(--brand));
  font-weight: 600;
}
.card-acts {
  position: relative;
  z-index: 2;
  display: flex;
  gap: 8px;
}
.row { display: flex; align-items: center; justify-content: space-between; gap: 12px; }
.linkish {
  appearance: none;
  border: 0;
  padding: 0;
  margin: 0;
  background: transparent;
  color: var(--brand);
  font: inherit;
  cursor: pointer;
}
.linkish:hover { text-decoration: underline; }

@media (max-width: 720px) {
  .craft-fields { grid-template-columns: minmax(0, 1fr); }
}
</style>
