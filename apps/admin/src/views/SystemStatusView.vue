<template>
  <div>
    <h2 style="font-family:var(--serif);margin-top:0">系统状态</h2>
    <p class="muted">数据库 / AI Provider / 判题队列 / 匿名限流 / 保留期一览</p>
    <div class="toolbar">
      <button class="btn ghost" :disabled="loading" @click="load">刷新</button>
    </div>
    <p v-if="error" class="err">{{ error }}</p>
    <p v-if="loading" class="muted">加载中…</p>
    <div v-else-if="s" class="grid">
      <div class="panel">
        <h3 style="margin-top:0">数据库</h3>
        <p>类型：{{ s.database?.type }}</p>
        <p>状态：{{ s.database?.status }}</p>
        <p class="muted" style="word-break:break-all">{{ s.database?.url }}</p>
      </div>
      <div class="panel">
        <h3 style="margin-top:0">AI</h3>
        <p>preferred：{{ s.ai?.preferredProvider }}</p>
        <p>model：{{ s.ai?.model }} · key：{{ s.ai?.apiKeyConfigured ? '已配置' : '未配置' }}</p>
        <p>providers：{{ (s.ai?.registeredProviders || []).join(', ') }}</p>
        <p class="muted">{{ s.ai?.hint }}</p>
        <p>
          LiveKit：{{ s.livekit?.configured ? '已启用' : '未启用' }}
          · {{ s.livekit?.url || '-' }}
        </p>
        <p>
          TTS：{{ s.ai?.tts?.available ? '可用' : '不可用' }}
          · {{ s.ai?.tts?.model || '-' }} / {{ s.ai?.tts?.voice || '-' }}
          · STT {{ s.ai?.speech?.sttAvailable ? '开' : '关' }}
        </p>
      </div>
      <div class="panel">
        <h3 style="margin-top:0">判题队列</h3>
        <p>模式：{{ s.judgeQueue?.mode }}</p>
        <p v-if="s.judgeQueue?.mode === 'rocketmq'">
          namesrv={{ s.judgeQueue?.nameServer }} · topic={{ s.judgeQueue?.topic }} · group={{ s.judgeQueue?.consumerGroup }}
        </p>
        <p v-else>队列：{{ s.judgeQueue?.queueSize }} / {{ s.judgeQueue?.capacity }}</p>
        <p>workers={{ s.judgeQueue?.workers }} · active={{ s.judgeQueue?.activeWorkers }}</p>
        <p>accepted={{ s.judgeQueue?.accepted }} completed={{ s.judgeQueue?.completed }} failed={{ s.judgeQueue?.failed }} rejected={{ s.judgeQueue?.rejectedFull }}</p>
        <p class="muted">{{ s.judgeQueue?.note }}</p>
      </div>
      <div class="panel">
        <div class="panel-head">
          <h3>判题沙箱</h3>
          <span class="tag" :class="sandboxDegraded ? 'draft' : 'pub'">
            {{ sandboxDegraded ? '已降级' : '正常' }}
          </span>
        </div>
        <p class="sandbox-line">{{ sandboxSummary }}</p>
        <dl class="kv">
          <dt>执行模式</dt>
          <dd>{{ sandboxMode }}<span class="kv-sub">配置 {{ s.sandbox?.configured || '-' }}</span></dd>
          <dt>Docker</dt>
          <dd>{{ s.sandbox?.dockerAvailable ? '可用' : '未检测到' }}</dd>
          <dt>沙箱镜像</dt>
          <dd class="mono">{{ s.sandbox?.image || '-' }}</dd>
          <dt>资源配额</dt>
          <dd>
            CPU {{ s.sandbox?.cpus ?? '-' }}
            · pids {{ s.sandbox?.pidsLimit ?? '-' }}
            · tmpfs {{ sandboxTmpfs }}
            · 编译超时 {{ sandboxCompileSec }}
          </dd>
          <dt>支持语言</dt>
          <dd>{{ (s.sandbox?.languages || []).join(' · ') || '-' }}</dd>
        </dl>
        <p class="kv-note">{{ s.sandbox?.note }}</p>
        <details v-if="sandboxDetail" class="kv-detail">
          <summary>探测详情</summary>
          <p>{{ sandboxDetail }}</p>
        </details>
      </div>
      <div class="panel">
        <h3 style="margin-top:0">访客限流</h3>
        <p>enabled={{ s.anonymous?.rateLimitEnabled }} · {{ s.anonymous?.rateLimitPerMinute }}/min</p>
        <h3>保留期</h3>
        <p class="muted">上次：{{ s.retention?.ranAt || '尚未执行' }}</p>
        <p class="muted">{{ s.retention?.note }}</p>
      </div>
      <div class="panel">
        <h3 style="margin-top:0">站内检索 / RAG</h3>
        <p>
          ES：{{ s.search?.backend || 'like' }}
          · 配置 {{ s.search?.configured || '-' }}
          · ready {{ s.search?.ready ? '是' : '否' }}
          · docs {{ s.search?.docCount ?? '-' }}
        </p>
        <p>
          knn：{{ s.search?.embeddingProvider || 'hash' }} / {{ s.search?.embeddingModel || '-' }}
          · dims {{ s.search?.embeddingDims ?? '-' }}
          · 云端对齐 {{ s.search?.cloudAligned ? '是' : '否' }}
        </p>
        <p>
          向量表：{{ s.search?.embedding?.provider || '-' }} / {{ s.search?.embedding?.model || '-' }}
          · dims {{ s.search?.embedding?.dimensions ?? '-' }}
          · 已索引 {{ s.search?.embedding?.indexedBlocks ?? 0 }}
          · ES 对齐 {{ s.search?.embedding?.esAligned ? '是' : '否' }}
        </p>
        <p class="muted">{{ s.search?.hint || s.search?.url || '' }}</p>
        <div style="display:flex;gap:8px;flex-wrap:wrap;margin-top:0.5rem;align-items:center">
          <button class="btn" :disabled="reindexing || !canEsReindex" @click="reindex">
            {{ reindexing ? '重建中…' : '重建 ES 索引' }}
          </button>
          <button class="btn ghost" :disabled="embeddingBusy" @click="reindexEmbedding">
            {{ embeddingBusy ? '向量重建中…' : '重建向量索引' }}
          </button>
          <input class="input" style="max-width:140px" v-model="smokeQ" placeholder="试搜关键词" />
          <button class="btn ghost" :disabled="smokeBusy || !smokeQ.trim()" @click="smokeSearch">试搜</button>
        </div>
        <p v-if="!canEsReindex" class="muted">ES 未就绪时不可重建全文索引（可先启动 ES / 设 auto）</p>
        <p v-if="reindexMsg" class="muted">{{ reindexMsg }}</p>
        <p v-if="embedMsg" class="muted">{{ embedMsg }}</p>
        <p v-if="smokeMsg" class="muted">{{ smokeMsg }}</p>
      </div>
    </div>
  </div>
</template>

<script setup lang="ts">
import { computed, onMounted, ref } from 'vue'
import { http } from '../api'

const s = ref<any>(null)
const error = ref('')
const loading = ref(false)
const reindexing = ref(false)
const embeddingBusy = ref(false)
const reindexMsg = ref('')
const embedMsg = ref('')
const smokeQ = ref('Java')
const smokeBusy = ref(false)
const smokeMsg = ref('')

const canEsReindex = computed(() => {
  const backend = String(s.value?.search?.backend || '')
  return !!s.value?.search?.ready || backend === 'elasticsearch'
})

/* —— 判题沙箱：模式名翻成中文、配额单位收成人能读的写法 ——
   summary 是后端给的一句话结论（未检测到 docker 命令 / 镜像未构建…），
   reason 是探测原文（可能带 Java 的 CreateProcess 报错），只放进「探测详情」，
   两者不再重复展示，也不再拼进 note。 */
const SANDBOX_MODES: Record<string, string> = {
  docker: 'Docker 容器',
  local: '本机进程',
  mock: 'Mock 模拟',
}

const sandboxMode = computed(() => {
  const active = String(s.value?.sandbox?.active || s.value?.sandbox?.executor || '').toLowerCase()
  return SANDBOX_MODES[active] || active || '-'
})

const sandboxDegraded = computed(() => !!s.value?.sandbox?.degraded)

const sandboxSummary = computed(() => {
  const box = s.value?.sandbox || {}
  if (box.summary) return box.summary
  // 旧版接口没有 summary，退回一句不啰嗦的模式说明
  if (sandboxDegraded.value) return '当前执行模式已降级'
  return '执行环境正常'
})

const sandboxCompileSec = computed(() => {
  const ms = Number(s.value?.sandbox?.compileTimeoutMs)
  if (!Number.isFinite(ms) || ms <= 0) return '-'
  const sec = ms / 1000
  // 数字和单位用不换行空格连在一起，窄屏下不会出现「90」换行「s」
  return `${Number.isInteger(sec) ? sec : sec.toFixed(1)}\u00A0秒`
})

const sandboxTmpfs = computed(() => {
  const mb = Number(s.value?.sandbox?.tmpfsSizeMb)
  return Number.isFinite(mb) && mb > 0 ? `${mb}\u00A0MB` : '-'
})

const sandboxDetail = computed(() => {
  const reason = String(s.value?.sandbox?.reason || '').trim()
  return reason && reason !== 'ok' ? reason : ''
})

async function load() {
  error.value = ''
  loading.value = true
  try {
    const { data } = await http.get('/admin/system-status')
    s.value = data
  } catch (e: any) {
    error.value = e?.message || '加载失败'
  } finally {
    loading.value = false
  }
}

async function reindex() {
  if (!canEsReindex.value) return
  if (!confirm('将清空并重建 ES 全文索引，确认继续？')) return
  reindexing.value = true
  reindexMsg.value = ''
  try {
    const { data } = await http.post('/admin/search/reindex')
    reindexMsg.value = data?.ok
      ? `ES 重建完成，文档数 ${data.docCount}`
      : (data?.message || 'ES 重建失败')
    await load()
  } catch (e: any) {
    reindexMsg.value = e?.message || 'ES 重建失败'
  } finally {
    reindexing.value = false
  }
}

async function reindexEmbedding() {
  if (!confirm('将重建内容块向量索引，可能较慢，确认继续？')) return
  embeddingBusy.value = true
  embedMsg.value = ''
  try {
    const { data } = await http.post('/admin/search/embeddings/reindex')
    embedMsg.value = data?.ok
      ? `向量重建完成：扫描 ${data.scanned} · 写入 ${data.upserted} · provider ${data.provider}`
      : (data?.message || '向量重建失败')
    await load()
  } catch (e: any) {
    embedMsg.value = e?.message || '向量重建失败'
  } finally {
    embeddingBusy.value = false
  }
}

async function smokeSearch() {
  const q = smokeQ.value.trim()
  if (!q) return
  smokeBusy.value = true
  smokeMsg.value = ''
  try {
    const { data } = await http.get('/search', { params: { q, limit: 5 } })
    const courses = data?.courses?.length || 0
    const lessons = data?.lessons?.length || 0
    const problems = data?.problems?.length || 0
    smokeMsg.value = `试搜「${q}」backend=${data?.backend || '-'} · 课程 ${courses} · 章节 ${lessons} · 题目 ${problems}`
  } catch (e: any) {
    smokeMsg.value = e?.message || '试搜失败'
  } finally {
    smokeBusy.value = false
  }
}

onMounted(load)
</script>

<style scoped>
.grid {
  display: grid;
  grid-template-columns: repeat(auto-fit, minmax(300px, 1fr));
  gap: 0.85rem;
}

.panel-head {
  display: flex;
  align-items: center;
  flex-wrap: wrap;
  gap: 8px;
  margin-bottom: 8px;
}
.panel-head h3 { margin: 0; }

.sandbox-line {
  margin: 0 0 10px;
  font-size: 13px;
  line-height: 1.55;
  color: var(--ink);
  overflow-wrap: anywhere;
}

/* 键值行：左列标签定宽，右列可换行；比一串「a=1 · b=2」好扫 */
.kv {
  display: grid;
  grid-template-columns: auto minmax(0, 1fr);
  gap: 5px 12px;
  margin: 0;
  font-size: 13px;
  line-height: 1.55;
}
.kv dt { color: var(--muted); white-space: nowrap; }
.kv dd { margin: 0; color: var(--ink2); overflow-wrap: anywhere; }
.kv-sub { margin-left: 6px; color: var(--muted); font-size: 12px; }
.mono { font-family: var(--font-mono); font-size: 12.5px; }

.kv-note {
  margin: 10px 0 0;
  font-size: 12.5px;
  line-height: 1.6;
  color: var(--muted);
}

.kv-detail { margin-top: 8px; }
.kv-detail summary {
  cursor: pointer;
  font-size: 12.5px;
  color: var(--muted);
  width: fit-content;
}
.kv-detail summary:hover { color: var(--ink2); }
.kv-detail p {
  margin: 6px 0 0;
  padding: 8px 10px;
  border-radius: var(--radius-sm);
  background: var(--surface-soft);
  font-family: var(--font-mono);
  font-size: 11.5px;
  line-height: 1.7;
  color: var(--muted);
  word-break: break-all;
}
</style>
