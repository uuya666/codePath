<template>
  <div>
    <h2 style="font-family:var(--serif);margin-top:0">问题反馈</h2>
    <p class="muted">仅管理员可见。用户端「问题反馈」提交的记录会出现在这里。</p>
    <p v-if="error" class="err">{{ error }}</p>
    <p v-if="loading" class="muted">加载中…</p>
    <div v-else class="panel">
      <table class="table">
        <thead>
          <tr>
            <th>ID</th>
            <th>用户</th>
            <th>分类</th>
            <th>标题</th>
            <th>状态</th>
            <th>时间</th>
            <th>操作</th>
          </tr>
        </thead>
        <tbody>
          <tr v-for="f in rows" :key="f.id">
            <td>{{ f.id }}</td>
            <td>{{ f.displayName || f.username || f.userId || '匿名' }}</td>
            <td>{{ f.category }}</td>
            <td>
              <b>{{ f.title }}</b>
              <div class="muted body">{{ f.bodyMd }}</div>
              <div v-if="f.contact" class="muted">联系：{{ f.contact }}</div>
            </td>
            <td>{{ f.status }}</td>
            <td class="muted">{{ f.createdAt }}</td>
            <td class="acts">
              <button class="btn ghost" type="button" @click="setStatus(f.id, 'DONE')">完成</button>
              <button class="btn ghost" type="button" @click="setStatus(f.id, 'IGNORED')">忽略</button>
              <button class="btn ghost" type="button" @click="setStatus(f.id, 'OPEN')">重开</button>
            </td>
          </tr>
          <tr v-if="!rows.length">
            <td colspan="7" class="muted">暂无反馈</td>
          </tr>
        </tbody>
      </table>
    </div>
  </div>
</template>

<script setup lang="ts">
import { onMounted, ref } from 'vue'
import { http } from '../api'

const rows = ref<any[]>([])
const error = ref('')
const loading = ref(true)

async function load() {
  loading.value = true
  error.value = ''
  try {
    const { data } = await http.get('/admin/feedback', { params: { limit: 200 } })
    rows.value = data || []
  } catch (e: any) {
    error.value = e?.message || '加载失败'
  } finally {
    loading.value = false
  }
}

async function setStatus(id: number, status: string) {
  try {
    await http.post(`/admin/feedback/${id}/status`, { status })
    await load()
  } catch (e: any) {
    error.value = e?.message || '更新失败'
  }
}

onMounted(() => {
  void load()
})
</script>

<style scoped>
.body { margin-top: 4px; white-space: pre-wrap; max-width: 420px; }
.acts { display: flex; flex-wrap: wrap; gap: 4px; }
</style>
