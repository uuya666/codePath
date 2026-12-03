<template>
  <div class="page page--narrow">
    <header class="page-head">
      <div>
        <h1>简历 / 岗位描述</h1>
      </div>
      <div class="page-actions">
        <button class="btn" type="button" @click="openCraft()">
          <AppIcon name="two-triangles" :size="15" />
          AI 简历工坊
        </button>
        <a class="btn ghost" href="/templates/resume-blue.html" target="_blank" rel="noopener">简历模板</a>
        <label class="btn ghost file-btn" :aria-disabled="!auth.token || busy">
          导入简历
          <input
            ref="importInput"
            type="file"
            accept=".txt,.md,.markdown,.html,.htm,text/plain,text/markdown,text/html"
            hidden
            :disabled="!auth.token || busy"
            @change="onImportFile"
          />
        </label>
      </div>
    </header>

    <div v-if="!auth.token" class="notice notice--warn">
      请先
      <RouterLink :to="{ path: '/login', query: { redirect: '/resume' } }">登录</RouterLink>
      后管理简历与岗位描述
    </div>
    <div v-if="error" class="notice notice--err">
      <div class="row">
        <span>{{ error }}</span>
        <button class="btn ghost sm" type="button" @click="error = ''">知道了</button>
      </div>
    </div>
    <p v-if="ok" class="notice notice--ok">{{ ok }}</p>
    <p v-if="loading && auth.token" class="empty">简历与岗位描述加载中…</p>

    <FloatWindow
      v-if="auth.token && !loading"
      id="ai-craft"
      v-model="craftOpen"
      title="AI 简历工坊"
      :width="800"
      :height="craftHeight"
      :min-width="420"
      :min-height="420"
    >
      <template #icon>
        <AppIcon name="two-triangles" :size="15" />
      </template>
      <template #meta>
        <span class="tag plain">{{ craftBusy ? '处理中…' : '生成 · 优化 · 包装' }}</span>
      </template>

      <div class="craft-tabs" role="tablist">
        <button
          type="button"
          class="chip"
          role="tab"
          :class="{ on: craftTab === 'generate' }"
          :aria-selected="craftTab === 'generate'"
          @click="craftTab = 'generate'"
        >生成</button>
        <button
          type="button"
          class="chip"
          role="tab"
          :class="{ on: craftTab === 'optimize' }"
          :aria-selected="craftTab === 'optimize'"
          @click="craftTab = 'optimize'"
        >优化</button>
        <button
          type="button"
          class="chip"
          role="tab"
          :class="{ on: craftTab === 'polish' }"
          :aria-selected="craftTab === 'polish'"
          @click="craftTab = 'polish'"
        >包装润色</button>
      </div>

      <div v-if="craftTab === 'generate'" class="fields craft-fields">
        <label class="field">
          <span>目标岗位</span>
          <input class="input" v-model="gen.targetRole" placeholder="如：Java 后端" />
        </label>
        <label class="field">
          <span>工作年限</span>
          <input class="input" v-model="gen.years" placeholder="如：应届 / 2 年" />
        </label>
        <label class="field">
          <span>语气风格</span>
          <AppSelect v-model="gen.tone" :options="toneOptions" aria-label="语气风格" />
        </label>
        <label class="field">
          <span>对齐岗位描述（可选）</span>
          <AppSelect v-model="gen.jdId" :options="jdSelectOptions" aria-label="对齐岗位描述" />
        </label>
        <label class="field wide">
          <span>技能关键词</span>
          <input class="input" v-model="gen.skillsText" placeholder="逗号或空格分隔，如：Java, Spring, MySQL" />
        </label>
        <label class="field wide">
          <span>项目 / 经历要点</span>
          <textarea class="textarea" v-model="gen.highlights" rows="3" placeholder="每行一个要点，勿编造未做过的项目" />
        </label>
        <label class="field wide">
          <span>教育经历</span>
          <input class="input" v-model="gen.education" placeholder="如：XX 大学 · 计算机 · 2024" />
        </label>
        <div class="craft-foot">
          <button class="btn" type="button" :disabled="craftBusy || !gen.targetRole.trim()" @click="runGenerate">
            {{ craftBusy && craftTab === 'generate' ? '生成中…' : 'AI 生成简历' }}
          </button>
        </div>
      </div>

      <div v-else-if="craftTab === 'optimize'" class="fields craft-fields">
        <label class="field">
          <span>目标简历</span>
          <AppSelect v-model="opt.resumeId" :options="resumeSelectOptions" aria-label="目标简历" />
        </label>
        <label class="field">
          <span>优化侧重</span>
          <AppSelect v-model="opt.focus" :options="focusOptions" aria-label="优化侧重" />
        </label>
        <label class="field wide">
          <span>对齐岗位描述（可选）</span>
          <AppSelect v-model="opt.jdId" :options="jdSelectOptions" aria-label="对齐岗位描述" />
        </label>
        <p class="muted tip">也可不选列表项，直接优化页面上的简历正文。</p>
        <div class="craft-foot">
          <button class="btn" type="button" :disabled="craftBusy || !canOptimize" @click="runOptimize">
            {{ craftBusy && craftTab === 'optimize' ? '优化中…' : 'AI 优化' }}
          </button>
        </div>
      </div>

      <div v-else class="fields craft-fields">
        <label class="field">
          <span>目标简历</span>
          <AppSelect v-model="pol.resumeId" :options="resumeSelectOptions" aria-label="目标简历" />
        </label>
        <label class="field">
          <span>包装风格</span>
          <AppSelect v-model="pol.style" :options="toneOptions" aria-label="包装风格" />
        </label>
        <label class="field">
          <span>篇幅</span>
          <AppSelect v-model="pol.length" :options="lengthOptions" aria-label="篇幅" />
        </label>
        <p class="muted tip">包装只改措辞与结构，不新增虚假经历。</p>
        <div class="craft-foot">
          <button class="btn" type="button" :disabled="craftBusy || !canPolish" @click="runPolish">
            {{ craftBusy && craftTab === 'polish' ? '包装中…' : 'AI 包装润色' }}
          </button>
        </div>
      </div>

      <div v-if="craft" class="craft-result">
        <div class="section-head">
          <h3>{{ craftModeLabel }}结果</h3>
          <span class="tag">{{ craft.templateResult ? '模板降级' : '模型结果' }}</span>
        </div>
        <p class="craft-title"><b>{{ craft.title }}</b></p>
        <div v-if="craftMissing.length" class="missing-box">
          <p class="missing-label">待补充</p>
          <ul class="craft-list missing">
            <li v-for="(m, i) in craftMissing" :key="'m'+i">{{ m }}</li>
          </ul>
        </div>
        <ul v-if="craft.changes?.length" class="craft-list">
          <li v-for="(c, i) in craft.changes" :key="'c'+i">{{ c }}</li>
        </ul>
        <div v-if="craft.changeDetails?.length" class="diff-box">
          <p class="missing-label">改动明细（可逐条回退）</p>
          <div
            v-for="(d, i) in craft.changeDetails"
            :key="'d'+i"
            class="diff-item"
            :class="{ reverted: revertedDetails.has(i) }"
          >
            <p class="diff-path mono">{{ d.path || 'contentText' }}</p>
            <p v-if="d.reason" class="diff-reason">{{ d.reason }}</p>
            <div class="diff-cols">
              <div>
                <span class="diff-tag">改前</span>
                <pre class="diff-pre">{{ d.before || '（空）' }}</pre>
              </div>
              <div>
                <span class="diff-tag after">改后</span>
                <pre class="diff-pre">{{ d.after || '（空）' }}</pre>
              </div>
            </div>
            <button
              class="btn ghost sm"
              type="button"
              :disabled="revertedDetails.has(i) || !d.after"
              @click="revertCraftDetail(i)"
            >{{ revertedDetails.has(i) ? '已回退' : '回退本条' }}</button>
          </div>
        </div>
        <ul v-if="craft.tips?.length" class="craft-list tips">
          <li v-for="(t, i) in craft.tips" :key="'t'+i">{{ t }}</li>
        </ul>
        <pre class="parse mono">{{ craft.contentText }}</pre>
        <div class="acts craft-acts">
          <button class="btn sm" type="button" @click="applyCraftToEditor">应用到编辑器</button>
          <button class="btn ghost sm" type="button" :disabled="busy" @click="saveCraftAsNew">另存为新简历</button>
          <button
            v-if="craft.resumeId"
            class="btn ghost sm"
            type="button"
            :disabled="busy"
            @click="overwriteCraft"
          >覆盖原简历</button>
          <button
            class="btn ghost sm"
            type="button"
            :disabled="!craft.contentText"
            @click="previewCraftA4"
          >A4 预览</button>
          <button
            class="btn ghost sm"
            type="button"
            :disabled="!craft.contentText"
            @click="exportResumeHtml({ title: craft.title || 'AI 简历', content: craft.contentText || '' })"
          >导出 HTML</button>
          <button class="btn ghost sm" type="button" @click="closeCraft">关闭</button>
        </div>
      </div>
    </FloatWindow>

    <div v-if="auth.token && !loading" class="grid">
      <section id="resume-form" class="panel col">
        <div class="section-head">
          <h2>简历</h2>
          <span class="tag plain">{{ resumes.length }} 份</span>
        </div>
        <div class="fields">
          <label class="field">
            <span>标题</span>
            <input
              ref="resumeTitleInput"
              class="input"
              v-model="resumeTitle"
              placeholder="如：Java 后端简历"
            />
          </label>
          <label class="field">
            <span>正文</span>
            <textarea class="textarea" v-model="resumeBody" rows="8" placeholder="粘贴简历正文，或用右上角「AI 简历工坊」生成；推荐【章节名】分段" />
          </label>
          <div class="struct-box">
            <button class="craft-toggle struct-toggle" type="button" :aria-expanded="structOpen" @click="toggleStruct">
              <span>{{ structOpen ? '收起结构化编辑' : '结构化编辑（抬头 / 常用章节）' }}</span>
              <AppIcon :name="structOpen ? 'chevron-up' : 'chevron-down'" :size="14" />
            </button>
            <div v-if="structOpen" class="fields craft-fields struct-fields">
              <label class="field">
                <span>姓名</span>
                <input class="input" v-model="structBasics.name" placeholder="如：李明" />
              </label>
              <label class="field">
                <span>电话</span>
                <input class="input" v-model="structBasics.phone" placeholder="手机号" />
              </label>
              <label class="field">
                <span>邮箱</span>
                <input class="input" v-model="structBasics.email" placeholder="email@example.com" />
              </label>
              <label class="field">
                <span>求职意向</span>
                <input class="input" v-model="structBasics.intention" placeholder="如：Java 后端" />
              </label>
              <label class="field">
                <span>期望薪资</span>
                <input class="input" v-model="structBasics.salary" placeholder="如：8-13K" />
              </label>
              <label class="field">
                <span>期望城市</span>
                <input class="input" v-model="structBasics.city" placeholder="如：成都" />
              </label>
              <label class="field wide">
                <span>个人优势</span>
                <textarea class="textarea" v-model="structBasics.summary" rows="3" placeholder="每行一条" />
              </label>
              <label class="field wide">
                <span>教育经历</span>
                <textarea class="textarea" v-model="structBasics.education" rows="2" placeholder="学校｜学历｜专业｜时间" />
              </label>
              <label class="field wide">
                <span>专业技能</span>
                <textarea class="textarea" v-model="structBasics.skills" rows="3" placeholder="类别：内容" />
              </label>
              <label class="field wide">
                <span>项目经历</span>
                <textarea class="textarea" v-model="structBasics.projects" rows="4" placeholder="项目名与要点；成果尽量带数字" />
              </label>
              <div class="craft-foot">
                <button class="btn sm" type="button" @click="syncStructToBody">写回正文</button>
                <button class="btn ghost sm" type="button" @click="syncBodyToStruct">从正文填充</button>
              </div>
            </div>
          </div>
          <div v-if="editorMissing.length" class="missing-box editor-missing">
            <p class="missing-label">章节 / 字段提示</p>
            <ul class="craft-list missing">
              <li v-for="(m, i) in editorMissing" :key="'em'+i">{{ m }}</li>
            </ul>
          </div>
          <div v-if="checkResult" class="check-box">
            <div class="check-head">
              <b class="check-score" :data-level="checkResult.level">{{ checkResult.score }} 分</b>
              <span class="muted sm">
                {{ checkLevelLabel }} · {{ checkResult.stats.chars }} 字 ·
                {{ checkResult.stats.bullets }} 条要点 · {{ checkResult.stats.quantified }} 条量化
              </span>
              <span class="check-acts">
                <button class="btn ghost sm" type="button" @click="runCheck">复检</button>
                <button class="btn ghost sm" type="button" @click="checkResult = null">收起</button>
              </span>
            </div>
            <ul v-if="checkResult.issues.length" class="check-list">
              <li v-for="(it, i) in checkResult.issues" :key="'ck'+i" :data-level="it.level">
                <span class="check-tag">{{ it.level === 'error' ? '必改' : it.level === 'warn' ? '建议' : '提示' }}</span>
                <span>{{ it.text }}</span>
              </li>
            </ul>
            <p v-else class="muted sm check-pass">未发现问题，可投递。</p>
            <div class="craft-foot">
              <button class="btn ghost sm" type="button" @click="openStructFromCheck">打开结构化编辑修改</button>
            </div>
          </div>
        </div>
        <div class="resume-actions">
          <button class="btn" :disabled="busy" @click="saveResume">
            {{ editingResumeId ? '更新简历' : '保存简历' }}
          </button>
          <button
            v-if="editingResumeId"
            class="btn ghost"
            type="button"
            :disabled="busy"
            @click="clearResumeEditor"
          >改为新建</button>
          <button class="btn ghost" type="button" :disabled="busy || !resumeBody.trim()" @click="runCheck">简历体检</button>
          <button class="btn ghost" type="button" :disabled="busy || !resumeBody.trim()" @click="previewEditorA4">A4 预览</button>
          <button class="btn ghost" type="button" :disabled="busy || !resumeBody.trim()" @click="exportEditor('word')">导出 Word</button>
          <button class="btn ghost" type="button" :disabled="busy || !resumeBody.trim()" @click="exportEditor('md')">导出 MD</button>
          <button class="btn ghost" type="button" :disabled="busy || !resumeBody.trim()" @click="exportEditor('html')">导出 HTML</button>
          <button class="btn ghost" type="button" :disabled="busy || !resumeBody.trim()" @click="exportEditor('pdf')">导出 PDF</button>
        </div>

        <div class="items">
          <div v-for="r in resumes" :key="r.id" class="item" :class="{ on: selectedResume === r.id }">
            <div class="item-top">
              <b>{{ r.title }}</b>
              <span v-if="selectedResume === r.id" class="tag">已选</span>
            </div>
            <p class="preview">{{ r.preview }}</p>
            <p v-if="r.objectKey" class="mono key">对象键：{{ r.objectKey }}</p>
            <div class="acts">
              <button class="btn ghost sm" type="button" @click="selectResume(r.id)">
                {{ selectedResume === r.id ? '已选中' : '选中匹配' }}
              </button>
              <button class="btn ghost sm" type="button" :disabled="busy || craftBusy" @click="loadResumeToEditor(r.id)">载入编辑</button>
              <button class="btn ghost sm" type="button" :disabled="busy || exportBusy" @click="exportSaved(r, 'preview')">A4 预览</button>
              <button class="btn ghost sm" type="button" :disabled="busy || exportBusy" @click="exportSaved(r, 'html')">导出 HTML</button>
              <button class="btn ghost sm" type="button" :disabled="busy || exportBusy" @click="exportSaved(r, 'word')">导出 Word</button>
              <button class="btn ghost sm" type="button" :disabled="busy || exportBusy" @click="exportSaved(r, 'pdf')">导出 PDF</button>
              <button class="btn ghost sm" type="button" :disabled="busy || craftBusy" @click="parseResume(r.id)">AI 解析</button>
              <button class="btn ghost sm" type="button" :disabled="busy || craftBusy" @click="quickOptimize(r.id)">优化</button>
              <button class="btn ghost sm" type="button" :disabled="busy || craftBusy" @click="quickPolish(r.id)">包装</button>
              <button class="btn ghost sm" type="button" @click="removeResume(r.id)">删除</button>
            </div>
          </div>
          <p v-if="!resumes.length" class="empty">
            还没有简历。
            <button class="linkish" type="button" @click="openCraft('generate')">去 AI 生成</button>
            或
            <button class="linkish" type="button" @click="focusForm('resume')">手动粘贴</button>
            。
          </p>
        </div>
      </section>

      <section id="jd-form" class="panel col">
        <div class="section-head">
          <h2>岗位描述</h2>
          <span class="tag plain">{{ jds.length }} 条</span>
        </div>
        <div class="fields">
          <label class="field">
            <span>标题</span>
            <input
              ref="jdTitleInput"
              class="input"
              v-model="jdTitle"
              placeholder="如：某司 Java 岗"
            />
          </label>
          <label class="field">
            <span>正文</span>
            <textarea class="textarea" v-model="jdBody" rows="8" placeholder="粘贴岗位描述正文" />
          </label>
        </div>
        <div class="resume-actions">
          <button class="btn" :disabled="busy" @click="saveJd">
            {{ editingJdId ? '更新岗位描述' : '保存岗位描述' }}
          </button>
          <button
            v-if="editingJdId"
            class="btn ghost"
            type="button"
            :disabled="busy"
            @click="clearJdEditor"
          >改为新建</button>
        </div>

        <div class="items">
          <div v-for="j in jds" :key="j.id" class="item" :class="{ on: selectedJd === j.id }">
            <div class="item-top">
              <b>{{ j.title }}</b>
              <span v-if="selectedJd === j.id" class="tag">已选</span>
            </div>
            <p class="preview">{{ j.preview }}</p>
            <div class="acts">
              <button class="btn ghost sm" type="button" @click="selectedJd = j.id">
                {{ selectedJd === j.id ? '已选中' : '选中匹配' }}
              </button>
              <button class="btn ghost sm" type="button" :disabled="busy" @click="loadJdToEditor(j.id)">载入编辑</button>
              <button class="btn ghost sm" type="button" @click="removeJd(j.id)">删除</button>
            </div>
          </div>
          <p v-if="!jds.length" class="empty">
            还没有岗位描述。
            <button class="linkish" type="button" @click="focusForm('jd')">在上方粘贴保存</button>
          </p>
        </div>
      </section>
    </div>

    <section v-if="auth.token && !loading" class="block panel match">
      <div class="section-head">
        <h2>匹配分析</h2>
        <span class="tag plain mono">简历 #{{ selectedResume || '-' }} × 岗位描述 #{{ selectedJd || '-' }}</span>
      </div>
      <div class="match-foot">
        <button class="btn ghost" type="button" :disabled="!selectedResume || !selectedJd || busy" @click="runMatch(false)">关键词匹配</button>
        <button class="btn" type="button" :disabled="!selectedResume || !selectedJd || busy" @click="runMatch(true)">深度 AI 匹配</button>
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
import { computed, nextTick, onMounted, reactive, ref, watch } from 'vue'
import { useRoute } from 'vue-router'
import AppIcon from '../../components/AppIcon.vue'
import AppSelect from '../../components/AppSelect.vue'
import FloatWindow from '../../components/FloatWindow.vue'
import { http } from '../../api/http'
import { useAuthStore } from '../../stores/auth'
import {
  applyResumeBasics,
  detectMissingFields,
  emptyResumeBasics,
  extractResumeBasics,
  exportResumeHtml,
  exportResumeMd,
  exportResumePdf,
  exportResumeWord,
  importResumeFile,
  openResumePreview,
  type ResumeStructuredBasics,
} from '../../utils/resumeIo'
import { checkResume, type ResumeCheckResult } from '../../utils/resumeCheck'

type ChangeDetail = {
  path?: string
  before?: string
  after?: string
  reason?: string
}

type CraftResult = {
  resumeId?: number | null
  title?: string
  contentText?: string
  changes?: string[]
  changeDetails?: ChangeDetail[]
  missing?: string[]
  tips?: string[]
  templateResult?: boolean
  traceId?: string
}

const AI_TIMEOUT = 90000

const auth = useAuthStore()
const route = useRoute()
const error = ref('')
const ok = ref('')
const busy = ref(false)
const craftBusy = ref(false)
const exportBusy = ref(false)
const loading = ref(false)
const resumes = ref<any[]>([])
const jds = ref<any[]>([])
const resumeTitle = ref('')
const resumeBody = ref('')
const jdTitle = ref('')
const jdBody = ref('')
const resumeTitleInput = ref<HTMLInputElement | null>(null)
const jdTitleInput = ref<HTMLInputElement | null>(null)
const importInput = ref<HTMLInputElement | null>(null)
const selectedResume = ref<number | null>(null)
const editingResumeId = ref<number | null>(null)
const selectedJd = ref<number | null>(null)
const editingJdId = ref<number | null>(null)
const structOpen = ref(false)
const structBasics = reactive<ResumeStructuredBasics>(emptyResumeBasics())
const match = ref<any>(null)
const deepAnalysis = ref<any>(null)
const parsed = ref<any>(null)

/* 工坊是浮窗，按钮 / 空态 / 深链 / 生成完成都从这里打开 */
const craftOpen = ref(false)
/* 窗口高度跟着页签内容走：只有表单时不留大片空白，出结果后自动撑高 */
const craftHeight = computed(() => (craft.value ? 780 : craftTab.value === 'generate' ? 720 : 480))
const craftTab = ref<'generate' | 'optimize' | 'polish'>('generate')

function openCraft(mode?: 'generate' | 'optimize' | 'polish') {
  if (mode) craftTab.value = mode
  craftOpen.value = true
}
const craft = ref<CraftResult | null>(null)
const craftMode = ref<'generate' | 'optimize' | 'polish'>('generate')
const revertedDetails = ref<Set<number>>(new Set())

const checkResult = ref<ResumeCheckResult | null>(null)

function runCheck() {
  if (!resumeBody.value.trim()) return
  checkResult.value = checkResume(resumeBody.value)
}

function openStructFromCheck() {
  if (!structOpen.value) toggleStruct()
  document.getElementById('resume-form')?.scrollIntoView({ behavior: 'smooth', block: 'start' })
}

const checkLevelLabel = computed(() => {
  const l = checkResult.value?.level
  return l === 'good' ? '可投递' : l === 'fair' ? '建议修改' : '需大改'
})

// ---- 草稿自动保存（localStorage，防误关丢失）
const DRAFT_KEY = 'codepath.resumeDraft.v1'
let draftTimer: number | undefined

watch([resumeTitle, resumeBody], () => {
  window.clearTimeout(draftTimer)
  draftTimer = window.setTimeout(() => {
    try {
      if (!resumeTitle.value.trim() && !resumeBody.value.trim()) {
        localStorage.removeItem(DRAFT_KEY)
      } else {
        localStorage.setItem(DRAFT_KEY, JSON.stringify({
          title: resumeTitle.value,
          body: resumeBody.value,
          ts: Date.now(),
        }))
      }
    } catch { /* 存储不可用时静默 */ }
  }, 600)
})

function restoreDraft() {
  try {
    const raw = localStorage.getItem(DRAFT_KEY)
    if (!raw) return
    const d = JSON.parse(raw)
    if (d?.body && !resumeBody.value.trim()) {
      resumeTitle.value = d.title || ''
      resumeBody.value = d.body
      flashOk('已恢复未保存的草稿')
    }
  } catch { /* 忽略损坏草稿 */ }
}

function clearDraft() {
  try { localStorage.removeItem(DRAFT_KEY) } catch { /* 静默 */ }
}

const editorMissing = computed(() =>
  resumeBody.value.trim() ? detectMissingFields(resumeBody.value) : [],
)

const craftMissing = computed(() => {
  if (!craft.value?.contentText) return []
  const fromApi = craft.value.missing || []
  const fromLocal = detectMissingFields(craft.value.contentText)
  return [...new Set([...fromApi, ...fromLocal])]
})

const gen = reactive({
  targetRole: 'Java 后端',
  years: '应届 / 1 年以内',
  tone: '社招成果导向',
  jdId: '' as string | number,
  skillsText: 'Java, Spring Boot, MySQL, Redis',
  highlights: '',
  education: '',
})

const opt = reactive({
  resumeId: '' as string | number,
  focus: 'STAR + 量化',
  jdId: '' as string | number,
})

const pol = reactive({
  resumeId: '' as string | number,
  style: '社招成果导向',
  length: 'medium',
})

const toneOptions = [
  { value: '校招简洁', label: '校招简洁' },
  { value: '社招成果导向', label: '社招成果导向' },
  { value: '英文简洁', label: '英文简洁' },
]

const focusOptions = [
  { value: 'STAR + 量化', label: 'STAR + 量化' },
  { value: 'STAR 叙述', label: 'STAR 叙述' },
  { value: '量化结果', label: '量化结果' },
  { value: 'ATS 关键词', label: 'ATS 关键词' },
  { value: '精简篇幅', label: '精简篇幅' },
]

const lengthOptions = [
  { value: 'short', label: '精简' },
  { value: 'medium', label: '适中' },
  { value: 'long', label: '详尽' },
]

const resumeSelectOptions = computed(() => [
  { value: '', label: '使用页面编辑器正文' },
  ...resumes.value.map((r) => ({ value: r.id, label: `#${r.id} ${r.title}` })),
])

const jdSelectOptions = computed(() => [
  { value: '', label: '不对齐岗位描述' },
  ...jds.value.map((j) => ({ value: j.id, label: `#${j.id} ${j.title}` })),
])

const craftModeLabel = computed(() =>
  craftMode.value === 'generate' ? '生成' : craftMode.value === 'optimize' ? '优化' : '包装',
)

const canOptimize = computed(() =>
  !!opt.resumeId || !!resumeBody.value.trim(),
)

const canPolish = computed(() =>
  !!pol.resumeId || !!resumeBody.value.trim(),
)

function splitSkills(text: string) {
  return text
    .split(/[,，、/\s]+/)
    .map((s) => s.trim())
    .filter(Boolean)
}

function toOptionalId(v: string | number) {
  if (v === '' || v == null) return undefined
  const n = Number(v)
  return Number.isFinite(n) && n > 0 ? n : undefined
}

function flashOk(msg: string) {
  ok.value = msg
  window.setTimeout(() => {
    if (ok.value === msg) ok.value = ''
  }, 2200)
}

async function focusForm(which: 'resume' | 'jd') {
  const id = which === 'resume' ? 'resume-form' : 'jd-form'
  document.getElementById(id)?.scrollIntoView({ behavior: 'smooth', block: 'start' })
  await nextTick()
  const input = which === 'resume' ? resumeTitleInput.value : jdTitleInput.value
  input?.focus()
}

function selectResume(id: number) {
  selectedResume.value = id
  opt.resumeId = id
  pol.resumeId = id
}

async function load() {
  if (!auth.token) return
  error.value = ''
  loading.value = true
  try {
    const [r, j] = await Promise.all([http.get('/resumes'), http.get('/jds')])
    resumes.value = r.data || []
    jds.value = j.data || []
    if (!opt.resumeId && resumes.value[0]) opt.resumeId = resumes.value[0].id
    if (!pol.resumeId && resumes.value[0]) pol.resumeId = resumes.value[0].id
    if (!selectedResume.value && resumes.value[0]) selectedResume.value = resumes.value[0].id
    if (!selectedJd.value && jds.value[0]) selectedJd.value = jds.value[0].id
  } catch (e: any) {
    error.value = e?.message || '加载失败'
  } finally {
    loading.value = false
  }
}

function clearResumeEditor() {
  editingResumeId.value = null
  resumeTitle.value = ''
  resumeBody.value = ''
  Object.assign(structBasics, emptyResumeBasics())
  checkResult.value = null
  clearDraft()
}

function toggleStruct() {
  structOpen.value = !structOpen.value
  if (structOpen.value) syncBodyToStruct()
}

function syncBodyToStruct() {
  Object.assign(structBasics, extractResumeBasics(resumeBody.value))
}

function syncStructToBody() {
  resumeBody.value = applyResumeBasics(resumeBody.value, { ...structBasics })
  flashOk('已写回正文（保留未编辑章节）')
}

async function saveResume() {
  busy.value = true
  error.value = ''
  try {
    const title = resumeTitle.value.trim() || '未命名简历'
    const content = resumeBody.value
    if (editingResumeId.value) {
      await http.put(`/resumes/${editingResumeId.value}`, { title, content })
      clearDraft()
      flashOk('简历已更新')
    } else {
      const { data } = await http.post('/resumes', { title, content })
      if (data?.id) editingResumeId.value = data.id
      clearDraft()
      checkResult.value = null
      flashOk('简历已保存')
      resumeTitle.value = ''
      resumeBody.value = ''
      editingResumeId.value = null
    }
    await load()
  } catch (e: any) {
    error.value = e?.message || '保存简历失败'
  } finally {
    busy.value = false
  }
}

type ExportFormat = 'word' | 'md' | 'html' | 'pdf'

function exportEditor(fmt: ExportFormat) {
  const title = resumeTitle.value.trim() || '未命名简历'
  const content = resumeBody.value.trim()
  if (!content) {
    error.value = '编辑器正文为空，无法导出'
    return
  }
  try {
    exportPayload({ title, content }, fmt)
  } catch (e: any) {
    error.value = e?.message || '导出失败'
  }
}

/** 三种导出目标共用：Word / Markdown / HTML 直接下载，PDF 走浏览器打印引擎 */
function exportPayload(payload: { title: string; content: string }, fmt: ExportFormat) {
  if (fmt === 'word') {
    exportResumeWord(payload)
    flashOk('已导出 Word（.docx，可用 Word / WPS 打开继续编辑）')
    return
  }
  if (fmt === 'md') {
    exportResumeMd(payload)
    flashOk('已导出 MD')
    return
  }
  if (fmt === 'html') {
    exportResumeHtml(payload)
    flashOk('已导出 HTML')
    return
  }
  exportResumePdf(payload)
  flashOk('已打开打印视图，请在对话框中选择「另存为 PDF」')
}

async function exportSaved(r: { id: number; title?: string }, fmt: 'word' | 'html' | 'pdf' | 'preview') {
  exportBusy.value = true
  error.value = ''
  try {
    const { data } = await http.get(`/resumes/${r.id}`)
    const title = data?.title || r.title || '简历'
    const content = (data?.contentText || data?.content || '').trim()
    if (!content) throw new Error('该简历正文为空')
    if (fmt === 'preview') {
      openResumePreview({ title, content })
      flashOk('已打开 A4 预览')
    } else {
      exportPayload({ title, content }, fmt)
    }
  } catch (e: any) {
    error.value = e?.message || (fmt === 'preview' ? '预览失败' : '导出失败')
  } finally {
    exportBusy.value = false
  }
}

async function onImportFile(ev: Event) {
  const input = ev.target as HTMLInputElement
  const file = input.files?.[0]
  input.value = ''
  if (!file) return
  if (!auth.token) {
    error.value = '请先登录再导入'
    return
  }
  const max = 2 * 1024 * 1024
  if (file.size > max) {
    error.value = '文件过大（上限 2MB）'
    return
  }
  busy.value = true
  error.value = ''
  try {
    const parsed = await importResumeFile(file)
    resumeTitle.value = parsed.title.slice(0, 120)
    resumeBody.value = parsed.content
    editingResumeId.value = null
    Object.assign(structBasics, extractResumeBasics(resumeBody.value))
    await focusForm('resume')
    flashOk('已导入到编辑器，确认后点「保存简历」')
  } catch (e: any) {
    error.value = e?.message || '导入失败'
  } finally {
    busy.value = false
  }
}

function clearJdEditor() {
  editingJdId.value = null
  jdTitle.value = ''
  jdBody.value = ''
}

async function saveJd() {
  busy.value = true
  error.value = ''
  try {
    const title = jdTitle.value.trim() || '未命名岗位描述'
    const content = jdBody.value
    if (editingJdId.value) {
      await http.put(`/jds/${editingJdId.value}`, { title, content })
      flashOk('岗位描述已更新')
    } else {
      await http.post('/jds', { title, content })
      flashOk('岗位描述已保存')
      clearJdEditor()
    }
    await load()
  } catch (e: any) {
    error.value = e?.message || '保存岗位描述失败'
  } finally {
    busy.value = false
  }
}

async function loadJdToEditor(id: number) {
  busy.value = true
  error.value = ''
  try {
    const { data } = await http.get(`/jds/${id}`)
    jdTitle.value = data?.title || ''
    jdBody.value = data?.contentText || data?.content || ''
    editingJdId.value = id
    selectedJd.value = id
    await focusForm('jd')
  } catch (e: any) {
    error.value = e?.message || '载入失败'
  } finally {
    busy.value = false
  }
}

async function removeResume(id: number) {
  if (!window.confirm('确定删除这份简历？')) return
  try {
    await http.delete(`/resumes/${id}`)
    if (selectedResume.value === id) selectedResume.value = null
    if (editingResumeId.value === id) clearResumeEditor()
    if (Number(opt.resumeId) === id) opt.resumeId = ''
    if (Number(pol.resumeId) === id) pol.resumeId = ''
    await load()
  } catch (e: any) {
    error.value = e?.message || '删除简历失败'
  }
}

async function removeJd(id: number) {
  if (!window.confirm('确定删除这条岗位描述？')) return
  try {
    await http.delete(`/jds/${id}`)
    if (selectedJd.value === id) selectedJd.value = null
    if (editingJdId.value === id) clearJdEditor()
    if (Number(gen.jdId) === id) gen.jdId = ''
    if (Number(opt.jdId) === id) opt.jdId = ''
    await load()
  } catch (e: any) {
    error.value = e?.message || '删除岗位描述失败'
  }
}

async function loadResumeToEditor(id: number) {
  busy.value = true
  error.value = ''
  try {
    const { data } = await http.get(`/resumes/${id}`)
    resumeTitle.value = data?.title || ''
    resumeBody.value = data?.contentText || data?.content || ''
    editingResumeId.value = id
    Object.assign(structBasics, extractResumeBasics(resumeBody.value))
    selectResume(id)
    await focusForm('resume')
  } catch (e: any) {
    error.value = e?.message || '载入失败'
  } finally {
    busy.value = false
  }
}

async function parseResume(id: number) {
  busy.value = true
  error.value = ''
  try {
    const { data } = await http.post(`/resumes/${id}/parse`, null, { timeout: AI_TIMEOUT })
    parsed.value = data
    selectResume(id)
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
    const { data } = await http.post(
      '/resume-jd-match',
      { resumeId: selectedResume.value, jdId: selectedJd.value },
      { params: { deep: deep ? 'true' : 'false' }, timeout: deep ? AI_TIMEOUT : 15000 },
    )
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

function showCraft(mode: 'generate' | 'optimize' | 'polish', data: CraftResult) {
  craftMode.value = mode
  craft.value = data
  craftTab.value = mode
  revertedDetails.value = new Set()
  craftOpen.value = true
}

function closeCraft() {
  craftOpen.value = false
  craft.value = null
  revertedDetails.value = new Set()
}

function revertCraftDetail(index: number) {
  const current = craft.value
  const detail = current?.changeDetails?.[index]
  if (!current || !detail || revertedDetails.value.has(index)) return
  const after = detail.after || ''
  if (!after) return
  const text = current.contentText || ''
  if (!text.includes(after)) {
    error.value = '正文中未找到该改写片段，可能已手动修改'
    return
  }
  current.contentText = text.replace(after, detail.before || '')
  const next = new Set(revertedDetails.value)
  next.add(index)
  revertedDetails.value = next
  flashOk('已回退本条改动')
}

function previewCraftA4() {
  if (!craft.value?.contentText) return
  try {
    openResumePreview({
      title: craft.value.title || 'AI 简历',
      content: craft.value.contentText,
    })
  } catch (e: any) {
    error.value = e?.message || '预览失败'
  }
}

function previewEditorA4() {
  if (!resumeBody.value.trim()) return
  try {
    openResumePreview({
      title: resumeTitle.value || '简历',
      content: resumeBody.value,
    })
  } catch (e: any) {
    error.value = e?.message || '预览失败'
  }
}

async function runGenerate() {
  craftBusy.value = true
  error.value = ''
  try {
    const { data } = await http.post(
      '/resumes/generate',
      {
        targetRole: gen.targetRole.trim(),
        years: gen.years.trim(),
        skills: splitSkills(gen.skillsText),
        highlights: gen.highlights.trim(),
        education: gen.education.trim(),
        tone: gen.tone,
        jdId: toOptionalId(gen.jdId),
      },
      { timeout: AI_TIMEOUT },
    )
    showCraft('generate', data)
  } catch (e: any) {
    error.value = e?.message || '生成失败'
  } finally {
    craftBusy.value = false
  }
}

async function runOptimize() {
  craftBusy.value = true
  error.value = ''
  try {
    const resumeId = toOptionalId(opt.resumeId)
    const body: Record<string, unknown> = {
      focus: opt.focus,
      jdId: toOptionalId(opt.jdId),
    }
    if (resumeId) body.resumeId = resumeId
    else {
      body.title = resumeTitle.value || '未命名简历'
      body.content = resumeBody.value
    }
    const url = resumeId ? `/resumes/${resumeId}/optimize` : '/resumes/optimize'
    const { data } = await http.post(url, body, { timeout: AI_TIMEOUT })
    showCraft('optimize', { ...data, resumeId: data?.resumeId ?? resumeId ?? null })
  } catch (e: any) {
    error.value = e?.message || '优化失败'
  } finally {
    craftBusy.value = false
  }
}

async function runPolish() {
  craftBusy.value = true
  error.value = ''
  try {
    const resumeId = toOptionalId(pol.resumeId)
    const body: Record<string, unknown> = {
      style: pol.style,
      length: pol.length,
    }
    if (resumeId) body.resumeId = resumeId
    else {
      body.title = resumeTitle.value || '未命名简历'
      body.content = resumeBody.value
    }
    const url = resumeId ? `/resumes/${resumeId}/polish` : '/resumes/polish'
    const { data } = await http.post(url, body, { timeout: AI_TIMEOUT })
    showCraft('polish', { ...data, resumeId: data?.resumeId ?? resumeId ?? null })
  } catch (e: any) {
    error.value = e?.message || '包装失败'
  } finally {
    craftBusy.value = false
  }
}

function quickOptimize(id: number) {
  craftTab.value = 'optimize'
  opt.resumeId = id
  selectResume(id)
  void runOptimize()
}

function quickPolish(id: number) {
  craftTab.value = 'polish'
  pol.resumeId = id
  selectResume(id)
  void runPolish()
}

function applyCraftToEditor() {
  if (!craft.value) return
  resumeTitle.value = craft.value.title || resumeTitle.value
  resumeBody.value = craft.value.contentText || ''
  void focusForm('resume')
  flashOk('已写入编辑器，确认后可保存')
}

async function saveCraftAsNew() {
  if (!craft.value?.contentText) return
  busy.value = true
  error.value = ''
  try {
    await http.post('/resumes', {
      title: craft.value.title || 'AI 简历',
      content: craft.value.contentText,
    })
    flashOk('已另存为新简历')
    await load()
  } catch (e: any) {
    error.value = e?.message || '保存失败'
  } finally {
    busy.value = false
  }
}

async function overwriteCraft() {
  if (!craft.value?.resumeId || !craft.value.contentText) return
  if (!window.confirm('确定用当前结果覆盖原简历？解析缓存将清空。')) return
  busy.value = true
  error.value = ''
  try {
    await http.put(`/resumes/${craft.value.resumeId}`, {
      title: craft.value.title || '简历',
      content: craft.value.contentText,
    })
    flashOk('原简历已更新')
    await load()
  } catch (e: any) {
    error.value = e?.message || '覆盖失败'
  } finally {
    busy.value = false
  }
}

onMounted(async () => {
  restoreDraft()
  await load()
  if (route.hash === '#jd-form') await focusForm('jd')
  else if (route.hash === '#resume-form') await focusForm('resume')
  else if (route.hash === '#ai-craft') openCraft()
})
</script>

<style scoped>
.grid { display: grid; grid-template-columns: repeat(2, minmax(0, 1fr)); gap: 14px; }
.col { padding: 18px 20px 20px; }
.fields { display: grid; gap: 12px; margin-bottom: 14px; }
.field > span { font-size: 12.5px; font-weight: 600; color: var(--ink2); }
.field.wide { grid-column: 1 / -1; }
.row { display: flex; align-items: center; justify-content: space-between; gap: 12px; flex-wrap: wrap; }
.resume-actions {
  display: flex;
  flex-wrap: wrap;
  gap: 8px;
  margin-bottom: 4px;
}
.check-box {
  border: 1px solid var(--line);
  border-radius: 10px;
  background: var(--surface-soft);
  padding: 12px 14px;
  display: grid;
  gap: 8px;
}
.check-head { display: flex; align-items: center; gap: 10px; flex-wrap: wrap; }
.check-score { font-size: 18px; letter-spacing: -0.4px; }
.check-score[data-level='good'] { color: var(--ok); }
.check-score[data-level='fair'] { color: #b7791f; }
.check-score[data-level='poor'] { color: var(--danger); }
.check-acts { margin-left: auto; display: flex; gap: 6px; }
.check-list { list-style: none; margin: 0; padding: 0; display: grid; gap: 6px; }
.check-list li { display: flex; gap: 8px; align-items: flex-start; font-size: 13px; line-height: 1.6; color: var(--ink2); }
.check-tag {
  flex: none;
  font-size: 11px;
  font-weight: 650;
  padding: 1px 7px;
  border-radius: 999px;
  border: 1px solid var(--line);
  margin-top: 2px;
}
.check-list li[data-level='error'] .check-tag {
  color: var(--danger);
  border-color: color-mix(in srgb, var(--danger) 30%, var(--line));
  background: color-mix(in srgb, var(--danger) 8%, transparent);
}
.check-list li[data-level='warn'] .check-tag {
  color: #b7791f;
  border-color: color-mix(in srgb, #b7791f 28%, var(--line));
  background: color-mix(in srgb, #b7791f 8%, transparent);
}
.check-list li[data-level='tip'] .check-tag { color: var(--muted); }
.check-pass { margin: 0; color: var(--ok); }
.struct-box { margin-top: 4px; }
.struct-toggle {
  appearance: none;
  border: 0;
  background: transparent;
  padding: 0;
  margin: 0 0 8px;
  display: inline-flex;
  align-items: center;
  gap: 6px;
  cursor: pointer;
  color: var(--ink2);
  font: inherit;
  font-size: 12.5px;
  font-weight: 600;
}
.struct-toggle:hover { color: var(--ink); }
.struct-fields { margin-bottom: 8px; }
.file-btn {
  display: inline-flex;
  align-items: center;
  cursor: pointer;
}
.file-btn[aria-disabled='true'] {
  opacity: .55;
  pointer-events: none;
  cursor: not-allowed;
}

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
.craft { padding: 0; }
.craft-tabs { display: flex; flex-wrap: wrap; gap: 8px; margin: 0 0 14px; }
.chip {
  border: 1px solid var(--line);
  background: var(--panel);
  color: var(--ink2);
  border-radius: 999px;
  padding: 5px 12px;
  font-size: 12.5px;
  cursor: pointer;
  transition: border-color 160ms var(--ease), background 160ms var(--ease), color 160ms var(--ease);
}
.chip:hover { border-color: var(--link-hover-border, var(--line)); color: var(--ink); }
.chip.on {
  border-color: var(--solid-border, color-mix(in srgb, var(--brand) 35%, var(--line)));
  background: var(--solid-bg, color-mix(in srgb, var(--brand) 10%, transparent));
  color: var(--solid-ink, var(--brand-ink, var(--ink)));
}
.craft-fields {
  grid-template-columns: repeat(2, minmax(0, 1fr));
  margin-bottom: 0;
}
.craft-foot { grid-column: 1 / -1; display: flex; gap: 10px; flex-wrap: wrap; }
.tip { margin: 0; font-size: 12.5px; grid-column: 1 / -1; }
.craft-result {
  margin-top: 16px;
  padding-top: 14px;
  border-top: 1px solid var(--line-soft);
}
.craft-result h3 { margin: 0; font-size: 15px; }
.craft-title { margin: 8px 0 10px; font-size: 14px; color: var(--ink); }
.craft-list {
  margin: 0 0 10px;
  padding-left: 1.1rem;
  font-size: 12.8px;
  color: var(--ink2);
  line-height: 1.65;
}
.craft-list.tips { color: var(--muted); }
.craft-list.missing { color: var(--warn-ink, #a15c00); margin-bottom: 0; }
.craft-acts { margin-top: 10px; }
.missing-box {
  margin: 0 0 12px;
  padding: 10px 12px;
  border: 1px solid color-mix(in srgb, #e6a23c 45%, var(--line));
  border-radius: var(--radius-sm);
  background: color-mix(in srgb, #e6a23c 10%, transparent);
}
.editor-missing { margin-top: 4px; }
.missing-label {
  margin: 0 0 4px;
  font-size: 12px;
  font-weight: 600;
  color: var(--warn-ink, #a15c00);
}
.diff-box { margin: 0 0 12px; display: grid; gap: 10px; }
.diff-item {
  padding: 10px 12px;
  border: 1px solid var(--line-soft);
  border-radius: var(--radius-sm);
  background: var(--surface-muted, transparent);
}
.diff-item.reverted { opacity: .55; }
.diff-path { margin: 0 0 4px; font-size: 11.5px; color: var(--faint); }
.diff-reason { margin: 0 0 8px; font-size: 12.5px; color: var(--muted); }
.diff-cols {
  display: grid;
  grid-template-columns: repeat(2, minmax(0, 1fr));
  gap: 8px;
  margin-bottom: 8px;
}
.diff-tag {
  display: inline-block;
  margin-bottom: 4px;
  font-size: 11px;
  font-weight: 600;
  color: var(--muted);
}
.diff-tag.after { color: var(--brand-ink, var(--brand)); }
.diff-pre {
  margin: 0;
  padding: 8px 10px;
  border: 1px solid var(--line);
  border-radius: var(--radius-sm);
  background: var(--panel);
  font-size: 11.5px;
  line-height: 1.55;
  white-space: pre-wrap;
  word-break: break-word;
  max-height: 120px;
  overflow: auto;
}
@media (max-width: 700px) {
  .diff-cols { grid-template-columns: minmax(0, 1fr); }
}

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
@media (max-width: 900px) {
  .deep-grid { grid-template-columns: minmax(0, 1fr); }
  .craft-fields { grid-template-columns: minmax(0, 1fr); }
}

/* 工坊放进浮窗后，宽度由窗口决定：窗口拖窄就降为单列 */
@container (max-width: 560px) {
  .craft-fields { grid-template-columns: minmax(0, 1fr); }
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
  .col, .craft { padding: 16px; }
}
</style>
