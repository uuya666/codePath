<template>
  <div>
    <h2 style="font-family:var(--serif);margin-top:0">外链巡检</h2>
    <p class="muted">检查章节/题目 source_url 与 LINK 内容块可达性；演示占位域名自动跳过</p>
    <div class="toolbar">
      <button class="btn ghost" @click="load">刷新记录</button>
      <button class="btn" :disabled="running" @click="run">立即巡检</button>
    </div>
    <p v-if="error" class="err">{{ error }}</p>
    <p v-if="loading" class="muted">加载中…</p>
    <p v-if="report" class="muted">
      上次：{{ fmtTime(report.checkedAt) }} · 共 {{ report.total }} · 通过 {{ report.ok }} · 失败 {{ report.fail }}
    </p>
    <table v-if="!loading" class="table">
      <thead>
        <tr><th>ID</th><th>类型</th><th>实体</th><th>HTTP</th><th>OK</th><th>URL</th><th>说明</th><th>时间</th></tr>
      </thead>
      <tbody>
        <tr v-for="r in rows" :key="r.id">
          <td>{{ r.id }}</td>
          <td>{{ r.entity_type || r.entityType }}</td>
          <td>{{ r.entity_id || r.entityId }}</td>
          <td>{{ r.http_status ?? r.httpStatus ?? '-' }}</td>
          <td>{{ (r.ok === true || r.ok === 1) ? 'Y' : 'N' }}</td>
          <td class="url">{{ r.url }}</td>
          <td>{{ r.message }}</td>
          <td class="nowrap">{{ fmtTime(r.checked_at || r.checkedAt) }}</td>
        </tr>
        <tr v-if="!rows.length">
          <td colspan="8" class="muted">暂无巡检记录，可点「立即巡检」</td>
        </tr>
      </tbody>
    </table>
  </div>
</template>

<script setup lang="ts">
import { onMounted, ref } from 'vue'
import { http } from '../api'
import { fmtTime } from '../utils/time'

const rows = ref<any[]>([])
const report = ref<any>(null)
const error = ref('')
const running = ref(false)
const loading = ref(false)

async function load() {
  error.value = ''
  loading.value = true
  try {
    const { data } = await http.get('/admin/content/link-check', { params: { limit: 50 } })
    rows.value = data || []
  } catch (e: any) {
    error.value = e?.message || '加载失败'
  } finally {
    loading.value = false
  }
}

async function run() {
  running.value = true
  error.value = ''
  try {
    const { data } = await http.post('/admin/content/link-check', null, { params: { limit: 80 } })
    report.value = data
    await load()
  } catch (e: any) {
    error.value = e?.message || '巡检失败'
  } finally {
    running.value = false
  }
}

onMounted(load)
</script>

<style scoped>
.url { max-width: 240px; overflow: hidden; text-overflow: ellipsis; white-space: nowrap; }
</style>
