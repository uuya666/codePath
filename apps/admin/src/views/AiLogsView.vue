<template>
  <div>
    <h2 style="font-family:var(--serif);margin-top:0">AI 调用日志</h2>
    <p class="muted">trace / provider / token 粗估 / 耗时 / 是否降级；按会话回放可对齐 interview_session</p>
    <div v-if="aiStatus" class="panel">
      <p style="margin:0 0 0.4rem"><strong>Provider 自检</strong></p>
      <p class="muted" style="margin:0.2rem 0">preferred={{ aiStatus.preferredProvider }} · model={{ aiStatus.model }} · key={{ aiStatus.apiKeyConfigured ? '已配置' : '未配置' }} · enabled={{ aiStatus.openaiEnabled }}</p>
      <p class="muted" style="margin:0.2rem 0">registered={{ (aiStatus.registeredProviders || []).join(', ') }}</p>
      <p style="margin:0.4rem 0 0">{{ aiStatus.hint }}</p>
    </div>
    <div class="toolbar">
      <button class="btn ghost" :disabled="loading" @click="load">刷新</button>
    </div>
    <p v-if="error" class="err">{{ error }}</p>
    <p v-if="loading" class="muted">加载中…</p>
    <div v-else class="panel">
      <table class="table">
        <thead>
          <tr>
            <th>时间</th><th>场景</th><th>Provider</th><th>Trace</th><th>会话</th>
            <th>耗时</th><th>Token</th><th>结果</th>
          </tr>
        </thead>
        <tbody>
          <tr v-for="(r, i) in rows" :key="r.traceId + '-' + i">
            <td class="muted nowrap">{{ fmtTime(r.createdAt) }}</td>
            <td>{{ r.scene }}</td>
            <td>{{ r.provider }}{{ r.degraded ? ' · 降级' : '' }}</td>
            <td class="muted" style="font-size:0.75rem;max-width:120px;overflow:hidden;text-overflow:ellipsis">{{ r.traceId }}</td>
            <td>{{ r.sessionId ?? '-' }}</td>
            <td>{{ r.latencyMs }} ms</td>
            <td class="muted">{{ r.promptTokens ?? '-' }}/{{ r.completionTokens ?? '-' }}</td>
            <td>
              <StatusTag
                :status="r.success ? 'OK' : 'FAILED'"
                :text="r.success ? (r.schemaOk === false ? '结构异常' : '成功') : '失败'"
              />
              <div v-if="r.errorMessage" class="err" style="font-size:0.75rem">{{ r.errorMessage }}</div>
            </td>
          </tr>
          <tr v-if="!rows.length">
            <td colspan="8" class="muted">暂无调用记录（完成一次 AI 面试后会出现）</td>
          </tr>
        </tbody>
      </table>
    </div>
  </div>
</template>

<script setup lang="ts">
import { onMounted, ref } from 'vue'
import { createApiClient } from '@codepath/api'
import { StatusTag } from '@codepath/ui'
import { http } from '../api'
import { fmtTime } from '../utils/time'

const TOKEN_KEY = 'cp_admin_token'
const api = createApiClient({
  baseURL: '/api/v1',
  getToken: () => localStorage.getItem(TOKEN_KEY),
})

const rows = ref<any[]>([])
const aiStatus = ref<any>(null)
const error = ref('')
const loading = ref(false)

async function load() {
  error.value = ''
  loading.value = true
  try {
    const [logs, st] = await Promise.all([
      http.get('/admin/ai-call-logs', { params: { limit: 80 } }),
      api.getAiStatus(),
    ])
    rows.value = logs.data || []
    aiStatus.value = st
  } catch (e: any) {
    error.value = e?.message || '加载失败'
  } finally {
    loading.value = false
  }
}

onMounted(load)
</script>
