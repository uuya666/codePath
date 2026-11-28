<template>
  <div>
    <h2 style="font-family:var(--serif);margin-top:0">数据保留</h2>
    <p class="muted">对齐 mvp-defaults：面试对话 90 天、报告 365 天、简历/JD 30 天</p>
    <div class="toolbar">
      <button class="btn ghost" :disabled="loading || running" @click="load">刷新状态</button>
      <button class="btn" :disabled="running || loading" @click="runCleanup">立即清理</button>
    </div>
    <p v-if="error" class="err">{{ error }}</p>
    <p v-if="loading" class="muted">加载中…</p>
    <div v-else-if="status" class="panel">
      <p><strong>上次执行</strong>：{{ status.ranAt || '尚未执行' }}</p>
      <p class="muted">消息截止：{{ status.messageCutoff }}</p>
      <p class="muted">报告截止：{{ status.reportCutoff }}</p>
      <p class="muted">简历/JD 截止：{{ status.resumeCutoff }}（{{ status.resumeJdDaysConfigured }} 天 · {{ status.note }}）</p>
      <table class="table" style="margin-top:0.75rem">
        <thead>
          <tr><th>对象</th><th>删除条数</th></tr>
        </thead>
        <tbody>
          <tr><td>interview_message</td><td>{{ status.interviewMessagesDeleted }}</td></tr>
          <tr><td>interview_report</td><td>{{ status.interviewReportsDeleted }}</td></tr>
          <tr><td>ai_call_log</td><td>{{ status.aiCallLogsDeleted }}</td></tr>
          <tr><td>user_resume</td><td>{{ status.resumesDeleted ?? 0 }}</td></tr>
          <tr><td>user_jd</td><td>{{ status.jdsDeleted ?? 0 }}</td></tr>
          <tr><td>resume_jd_match</td><td>{{ status.matchesDeleted ?? 0 }}</td></tr>
        </tbody>
      </table>
    </div>
  </div>
</template>

<script setup lang="ts">
import { onMounted, ref } from 'vue'
import { http } from '../api'

const status = ref<any>(null)
const error = ref('')
const running = ref(false)
const loading = ref(false)

async function load() {
  error.value = ''
  loading.value = true
  try {
    const { data } = await http.get('/admin/retention/status')
    status.value = data
  } catch (e: any) {
    error.value = e?.message || '加载失败'
  } finally {
    loading.value = false
  }
}

async function runCleanup() {
  running.value = true
  error.value = ''
  try {
    const { data } = await http.post('/admin/retention/cleanup')
    status.value = data
  } catch (e: any) {
    error.value = e?.message || '清理失败'
  } finally {
    running.value = false
  }
}

onMounted(load)
</script>
