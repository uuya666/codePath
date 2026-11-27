<template>
  <div>
    <h2 style="font-family:var(--serif);margin-top:0">内容域</h2>
    <p class="muted">新增/合并/隐藏须由管理员审核；首版支持显示/隐藏</p>
    <p v-if="error" class="err">{{ error }}</p>
    <div class="panel">
      <table class="table">
        <thead>
          <tr><th>排序</th><th>代码</th><th>名称</th><th>可见</th><th>操作</th></tr>
        </thead>
        <tbody>
          <tr v-for="c in categories" :key="c.id">
            <td>{{ c.sort_order ?? c.sortOrder }}</td>
            <td>{{ c.code }}</td>
            <td>{{ c.name }}</td>
            <td>{{ (c.visible === true || c.visible === 1 || c.VISIBLE === true) ? '是' : '否' }}</td>
            <td>
              <button class="btn ghost" @click="toggle(c)">
                {{ (c.visible === true || c.visible === 1) ? '隐藏' : '显示' }}
              </button>
            </td>
          </tr>
        </tbody>
      </table>
    </div>
  </div>
</template>

<script setup lang="ts">
import { onMounted, ref } from 'vue'
import { http } from '../api'
const categories = ref<any[]>([])
const error = ref('')
async function load() {
  const { data } = await http.get('/admin/categories')
  categories.value = data || []
}
async function toggle(c: any) {
  error.value = ''
  const visible = !(c.visible === true || c.visible === 1)
  try {
    await http.post(`/admin/categories/${c.id}/visibility`, { visible })
    await load()
  } catch (e: any) {
    error.value = e?.message || '更新失败'
  }
}
onMounted(load)
</script>
