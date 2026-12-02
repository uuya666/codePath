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
        <h3 style="margin-top:0">判题沙箱</h3>
        <p>
          生效：{{ s.sandbox?.active || s.sandbox?.executor }}
          · 配置 {{ s.sandbox?.configured }}
          <span v-if="s.sandbox?.degraded" class="err"> · 已降级</span>
        </p>
        <p class="muted">image：{{ s.sandbox?.image }} · dockerAvailable={{ s.sandbox?.dockerAvailable }}</p>
        <p class="muted">
          配额：cpus={{ s.sandbox?.cpus ?? '-' }}
          · pids={{ s.sandbox?.pidsLimit ?? '-' }}
          · tmpfs={{ s.sandbox?.tmpfsSizeMb ?? '-' }}MB
          · compileTimeout={{ s.sandbox?.compileTimeoutMs ?? '-' }}ms
        </p>
        <p class="muted">语言：{{ (s.sandbox?.languages || []).join(', ') || '-' }}</p>
        <p class="muted">{{ s.sandbox?.reason }}</p>
        <p class="muted">{{ s.sandbox?.note }}</p>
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
  grid-template-columns: repeat(auto-fit, minmax(260px, 1fr));
  gap: 0.85rem;
}
</style>
