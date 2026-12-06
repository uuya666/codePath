<template>
  <div>
    <h2 style="font-family:var(--serif);margin-top:0">审计日志</h2>
    <p class="muted">管理员操作留有审计记录（MVP-11）</p>
    <button class="btn ghost" :disabled="loading" @click="load">刷新</button>
    <p v-if="error" class="err">{{ error }}</p>
    <p v-if="loading" class="muted">加载中…</p>
    <div v-else class="panel" style="margin-top:0.75rem">
      <table class="table">
        <thead>
          <tr><th>时间</th><th>操作者</th><th>动作</th><th>对象</th><th>详情</th></tr>
        </thead>
        <tbody>
          <tr v-for="a in logs" :key="a.id">
            <td class="muted nowrap">{{ fmtTime(a.created_at || a.CREATED_AT) }}</td>
            <td>{{ a.actor_name || a.ACTOR_NAME || a.actor_id }}</td>
            <td>{{ a.action || a.ACTION }}</td>
            <td>{{ a.target_type || a.TARGET_TYPE }} #{{ a.target_id || a.TARGET_ID }}</td>
            <td class="muted">{{ a.detail || a.DETAIL || '-' }}</td>
          </tr>
          <tr v-if="!logs.length">
            <td colspan="5" class="muted">暂无审计记录</td>
          </tr>
        </tbody>
      </table>
    </div>
  </div>
</template>

<script setup lang="ts">
import { onMounted, ref } from 'vue'
import { http } from '../api'
import { fmtTime } from '../utils/time'
const logs = ref<any[]>([])
const error = ref('')
const loading = ref(false)
async function load() {
  loading.value = true
  error.value = ''
  try {
    const { data } = await http.get('/admin/audit-logs', { params: { limit: 50 } })
    logs.value = data || []
  } catch (e: any) {
    error.value = e?.message || '加载失败'
  } finally {
    loading.value = false
  }
}
onMounted(load)
</script>
