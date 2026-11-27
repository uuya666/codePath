<template>
  <div class="content-area" style="max-width:860px;margin:0 auto">
    <h1 style="font-family:var(--font-serif)">选择学习路线</h1>
    <p class="muted">MVP-01：选定目标岗位与准备周期后进入学习站</p>
    <p v-if="error" class="err">{{ error }}</p>
    <div v-if="loading" class="muted">加载路线…</div>
    <div class="path-grid">
      <button
        v-for="p in paths"
        :key="p.id"
        type="button"
        class="panel path-card"
        :class="{ active: selected === p.id }"
        @click="selected = p.id"
      >
        <h3>{{ p.name }}</h3>
        <p class="muted">{{ p.description }}</p>
        <p class="muted">目标：{{ p.targetRole }} · 约 {{ p.prepareWeeks }} 周</p>
      </button>
    </div>
    <div class="toolbar" style="margin-top:1rem">
      <input class="input" style="max-width:200px" v-model="targetRole" placeholder="目标岗位" />
      <input class="input" style="max-width:120px" v-model.number="weeks" type="number" min="1" placeholder="周数" />
      <button class="btn" :disabled="!selected || saving" @click="confirm">
        {{ auth.token ? (saving ? '保存中…' : '确认路线') : '登录后确认' }}
      </button>
      <RouterLink v-if="!auth.token" class="btn ghost" to="/login">去登录</RouterLink>
    </div>
  </div>
</template>

<script setup lang="ts">
import { onMounted, ref } from 'vue'
import { useRouter } from 'vue-router'
import { http } from '../../api/http'
import { useAuthStore } from '../../stores/auth'

const auth = useAuthStore()
const router = useRouter()
const paths = ref<any[]>([])
const selected = ref<number | null>(null)
const targetRole = ref('Java后端')
const weeks = ref(12)
const loading = ref(false)
const saving = ref(false)
const error = ref('')

onMounted(async () => {
  loading.value = true
  try {
    const { data } = await http.get('/learning-paths')
    paths.value = data || []
    if (paths.value.length) {
      selected.value = paths.value[0].id
      targetRole.value = paths.value[0].targetRole || targetRole.value
      weeks.value = paths.value[0].prepareWeeks || weeks.value
    }
  } catch (e: any) {
    error.value = e?.message || '路线加载失败'
  } finally {
    loading.value = false
  }
})

async function confirm() {
  if (!auth.token) {
    router.push('/login')
    return
  }
  if (!selected.value) return
  saving.value = true
  error.value = ''
  try {
    await http.post('/auth/learning-path', {
      targetRole: targetRole.value,
      prepareWeeks: weeks.value,
      learningPathId: selected.value,
    })
    router.push('/learn')
  } catch (e: any) {
    error.value = e?.message || '保存失败'
  } finally {
    saving.value = false
  }
}
</script>

<style scoped>
.path-grid {
  display: grid;
  grid-template-columns: repeat(auto-fill, minmax(220px, 1fr));
  gap: 0.85rem;
  margin-top: 1rem;
}
.path-card {
  text-align: left;
  cursor: pointer;
  border: 1px solid var(--line);
  background: var(--panel);
  padding: 1rem;
  border-radius: 12px;
}
.path-card.active { border-color: var(--brand); box-shadow: inset 0 0 0 1px var(--brand); }
.path-card h3 { margin: 0 0 0.4rem; font-family: var(--font-serif); }
</style>
