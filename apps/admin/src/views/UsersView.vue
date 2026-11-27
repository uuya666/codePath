<template>
  <div>
    <h2 style="font-family:var(--serif);margin-top:0">用户</h2>
    <p v-if="error" class="err">{{ error }}</p>
    <div class="panel">
      <table class="table">
        <thead>
          <tr><th>ID</th><th>用户名</th><th>昵称</th><th>角色</th><th>目标岗位</th><th>路线</th><th>注册时间</th></tr>
        </thead>
        <tbody>
          <tr v-for="u in users" :key="u.id">
            <td>{{ u.id }}</td>
            <td>{{ u.username }}</td>
            <td>{{ u.display_name || u.displayName }}</td>
            <td>{{ u.role }}</td>
            <td>{{ u.target_role || u.targetRole || '-' }}</td>
            <td>{{ u.learning_path_id || u.learningPathId || '-' }}</td>
            <td class="muted">{{ u.created_at || u.createdAt }}</td>
          </tr>
        </tbody>
      </table>
    </div>
  </div>
</template>

<script setup lang="ts">
import { onMounted, ref } from 'vue'
import { http } from '../api'
const users = ref<any[]>([])
const error = ref('')
onMounted(async () => {
  try {
    const { data } = await http.get('/admin/users')
    users.value = data || []
  } catch (e: any) {
    error.value = e?.message || '加载失败'
  }
})
</script>
