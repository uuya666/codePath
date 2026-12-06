<template>
  <div>
    <h2 style="font-family:var(--serif);margin-top:0">内容域</h2>
    <p class="muted">新增、改名、排序与显示/隐藏；合并域请用运营流程另行处理</p>
    <p v-if="error" class="err">{{ error }}</p>
    <p v-if="ok" class="ok">{{ ok }}</p>
    <p v-if="loading" class="muted">加载中…</p>

    <div class="panel" style="margin-bottom:14px">
      <h3 style="margin-top:0">新建内容域</h3>
      <div class="row">
        <input class="input" v-model="form.code" placeholder="code，如 ops" />
        <input class="input" v-model="form.name" placeholder="名称" />
        <input class="input" v-model="form.description" placeholder="描述（可选）" />
        <button class="btn" :disabled="busy" @click="create">创建</button>
      </div>
    </div>

    <div v-if="!loading" class="panel">
      <table class="table">
        <thead>
          <tr><th>排序</th><th>代码</th><th>名称</th><th>可见</th><th>操作</th></tr>
        </thead>
        <tbody>
          <tr v-for="c in categories" :key="c.id">
            <td>{{ c.sort_order ?? c.sortOrder }}</td>
            <td>{{ c.code }}</td>
            <td>
              <input
                class="input"
                style="min-width:120px"
                :value="c.name"
                @change="(e) => rename(c, (e.target as HTMLInputElement).value)"
              />
            </td>
            <td>{{ (c.visible === true || c.visible === 1 || c.VISIBLE === true) ? '是' : '否' }}</td>
            <td class="acts">
              <button class="btn ghost" @click="move(c, 'up')">上移</button>
              <button class="btn ghost" @click="move(c, 'down')">下移</button>
              <button class="btn ghost" @click="toggle(c)">
                {{ (c.visible === true || c.visible === 1) ? '隐藏' : '显示' }}
              </button>
            </td>
          </tr>
          <tr v-if="!categories.length">
            <td colspan="5" class="muted">暂无内容域</td>
          </tr>
        </tbody>
      </table>
    </div>
  </div>
</template>

<script setup lang="ts">
import { onMounted, reactive, ref } from 'vue'
import { http } from '../api'

const categories = ref<any[]>([])
const error = ref('')
const ok = ref('')
const busy = ref(false)
const loading = ref(false)
const form = reactive({ code: '', name: '', description: '' })

async function load() {
  loading.value = true
  error.value = ''
  try {
    const { data } = await http.get('/admin/categories')
    categories.value = data || []
  } catch (e: any) {
    error.value = e?.message || '加载失败'
  } finally {
    loading.value = false
  }
}

async function create() {
  busy.value = true
  error.value = ''
  ok.value = ''
  try {
    await http.post('/admin/categories', {
      code: form.code,
      name: form.name,
      description: form.description || null,
      visible: true,
    })
    form.code = ''
    form.name = ''
    form.description = ''
    ok.value = '已创建'
    await load()
  } catch (e: any) {
    error.value = e?.message || '创建失败'
  } finally {
    busy.value = false
  }
}

async function rename(c: any, name: string) {
  const next = (name || '').trim()
  if (!next || next === c.name) return
  error.value = ''
  try {
    await http.put(`/admin/categories/${c.id}`, { name: next })
    await load()
  } catch (e: any) {
    error.value = e?.message || '更新失败'
  }
}

async function move(c: any, direction: 'up' | 'down') {
  error.value = ''
  try {
    await http.post(`/admin/categories/${c.id}/move`, { direction })
    await load()
  } catch (e: any) {
    error.value = e?.message || '排序失败'
  }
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

<style scoped>
.row { display: flex; flex-wrap: wrap; gap: 8px; }
.row .input { flex: 1; min-width: 140px; }
.acts { display: flex; flex-wrap: wrap; gap: 6px; }
.ok { color: var(--ok); }
</style>
