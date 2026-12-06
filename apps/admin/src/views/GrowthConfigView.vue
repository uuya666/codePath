<template>
  <div>
    <h2 style="font-family:var(--serif);margin-top:0">成长值配置</h2>
    <p class="muted">运营可调整各动作积分、能力维度与开关；打卡连续加成仍按 streak 计算。</p>
    <div class="toolbar">
      <button class="btn ghost" :disabled="loading" @click="load">刷新</button>
    </div>
    <p v-if="error" class="err">{{ error }}</p>
    <p v-if="ok" class="muted">{{ ok }}</p>
    <p v-if="loading" class="muted">加载中…</p>
    <table v-else class="table">
      <thead>
        <tr>
          <th>动作</th>
          <th>名称</th>
          <th>积分</th>
          <th>能力维度</th>
          <th>启用</th>
          <th></th>
        </tr>
      </thead>
      <tbody>
        <tr v-for="row in rows" :key="row.actionCode">
          <td><code>{{ row.actionCode }}</code></td>
          <td><input class="input" v-model="row.label" /></td>
          <td><input class="input" type="number" min="0" max="1000" style="width:88px" v-model.number="row.points" /></td>
          <td>
            <select class="select" v-model="row.abilityDimension">
              <option value="knowledge">knowledge</option>
              <option value="coding">coding</option>
              <option value="interview">interview</option>
              <option value="community">community</option>
              <option value="consistency">consistency</option>
              <option value="">（无）</option>
            </select>
          </td>
          <td><input type="checkbox" v-model="row.enabled" /></td>
          <td><button class="btn ghost sm" :disabled="saving === row.actionCode" @click="save(row)">保存</button></td>
        </tr>
        <tr v-if="!rows.length">
          <td colspan="6" class="muted">暂无成长动作配置</td>
        </tr>
      </tbody>
    </table>
  </div>
</template>

<script setup lang="ts">
import { onMounted, ref } from 'vue'
import { http } from '../api'

type Row = {
  actionCode: string
  label: string
  points: number
  abilityDimension: string | null
  enabled: boolean
  updatedAt?: string
}

const rows = ref<Row[]>([])
const error = ref('')
const ok = ref('')
const saving = ref('')
const loading = ref(false)

async function load() {
  error.value = ''
  ok.value = ''
  loading.value = true
  try {
    const { data } = await http.get('/admin/growth/actions')
    rows.value = (data || []).map((r: any) => ({
      ...r,
      abilityDimension: r.abilityDimension ?? '',
    }))
  } catch (e: any) {
    error.value = e?.message || '加载失败'
  } finally {
    loading.value = false
  }
}

async function save(row: Row) {
  saving.value = row.actionCode
  error.value = ''
  ok.value = ''
  try {
    await http.put(`/admin/growth/actions/${row.actionCode}`, {
      label: row.label,
      points: row.points,
      enabled: row.enabled,
      abilityDimension: row.abilityDimension || '',
    })
    ok.value = `已保存 ${row.actionCode}`
    await load()
  } catch (e: any) {
    error.value = e?.message || '保存失败'
  } finally {
    saving.value = ''
  }
}

onMounted(load)
</script>
