<template>
  <div class="page page--narrow">
    <header class="page-head">
      <div>
        <h1>选择学习路线</h1>
        <p class="sub">选定目标岗位与准备周期后进入学习站</p>
      </div>
      <div class="page-actions">
        <span class="tag plain">共 {{ paths.length }} 条路线</span>
      </div>
    </header>

    <div v-if="error" class="notice notice--err">
      <div class="row">
        <span>{{ error }}</span>
        <button class="btn ghost sm" type="button" @click="load">重试</button>
      </div>
    </div>
    <p v-if="loading" class="empty">加载路线…</p>

    <div class="path-grid">
      <button
        v-for="p in paths"
        :key="p.id"
        type="button"
        class="panel path-card"
        :class="{ active: selected === p.id }"
        @click="pickPath(p)"
      >
        <span class="mark" aria-hidden="true">
          <AppIcon v-if="selected === p.id" name="check" :size="12" :stroke="2.1" />
        </span>
        <h3>{{ p.name }}</h3>
        <p class="desc">{{ p.description }}</p>
        <p class="meta">目标 {{ p.targetRole }} · 约 {{ p.prepareWeeks }} 周</p>
      </button>
      <p v-if="!loading && !paths.length" class="empty">
        暂无可选路线。可先去
        <RouterLink to="/learn">学习站</RouterLink>
        或
        <RouterLink to="/practice">练习沙箱</RouterLink>
        。
      </p>
    </div>

    <div class="panel confirm">
      <div class="fields">
        <label class="field">
          <span>目标岗位</span>
          <input class="input" v-model="targetRole" placeholder="目标岗位" />
        </label>
        <label class="field">
          <span>准备周期（周）</span>
          <input class="input" v-model.number="weeks" type="number" min="1" placeholder="周数" />
        </label>
      </div>
      <div class="confirm-foot">
        <button class="btn" :disabled="!selected || saving" @click="confirm">
          {{ auth.token ? (saving ? '保存中…' : '确认路线') : '登录后确认' }}
        </button>
        <RouterLink
          v-if="!auth.token"
          class="btn ghost"
          :to="{ path: '/login', query: { redirect: route.fullPath } }"
        >去登录</RouterLink>
        <span class="hint">确认后会按该路线安排学习进度</span>
      </div>
    </div>
  </div>
</template>

<script setup lang="ts">
import { onMounted, ref } from 'vue'
import AppIcon from '../../components/AppIcon.vue'
import { useRoute, useRouter } from 'vue-router'
import { http } from '../../api/http'
import { useAuthStore } from '../../stores/auth'
import { safeRedirect } from '../../utils/redirect'

const auth = useAuthStore()
const route = useRoute()
const router = useRouter()
const paths = ref<any[]>([])
const selected = ref<number | null>(null)
const targetRole = ref('Java后端')
const weeks = ref(12)
const loading = ref(false)
const saving = ref(false)
const error = ref('')

function pickPath(p: any) {
  selected.value = p.id
  if (p.targetRole) targetRole.value = p.targetRole
  if (p.prepareWeeks) weeks.value = p.prepareWeeks
}

async function load() {
  loading.value = true
  error.value = ''
  try {
    const { data } = await http.get('/learning-paths')
    paths.value = data || []
    let me: any = null
    if (auth.token) {
      try {
        const res = await http.get('/auth/me')
        me = res.data
      } catch {
        /* ignore */
      }
    }
    if (me?.learningPathId && paths.value.some((p: any) => p.id === me.learningPathId)) {
      selected.value = me.learningPathId
      targetRole.value = me.targetRole || targetRole.value
      weeks.value = me.prepareWeeks || weeks.value
    } else if (paths.value.length) {
      selected.value = paths.value[0].id
      targetRole.value = paths.value[0].targetRole || targetRole.value
      weeks.value = paths.value[0].prepareWeeks || weeks.value
    }
    if (me?.targetRole) targetRole.value = me.targetRole
    if (me?.prepareWeeks) weeks.value = me.prepareWeeks
  } catch (e: any) {
    error.value = e?.message || '路线加载失败'
  } finally {
    loading.value = false
  }
}

onMounted(() => {
  void load()
})

async function confirm() {
  if (!auth.token) {
    router.push({ path: '/login', query: { redirect: route.fullPath } })
    return
  }
  if (!selected.value) return
  saving.value = true
  error.value = ''
  try {
    const { data } = await http.post('/auth/learning-path', {
      targetRole: targetRole.value,
      prepareWeeks: weeks.value,
      learningPathId: selected.value,
    })
    auth.applySession(data)
    try {
      await http.post('/learning-plan/refresh')
    } catch {
      /* 计划生成失败不阻断选路 */
    }
    router.push(safeRedirect(route.query.redirect, '/plan'))
  } catch (e: any) {
    error.value = e?.message || '保存失败'
  } finally {
    saving.value = false
  }
}
</script>

<style scoped>
.row {
  display: flex;
  align-items: center;
  justify-content: space-between;
  gap: 12px;
  flex-wrap: wrap;
}
.path-grid {
  display: grid;
  grid-template-columns: repeat(auto-fill, minmax(240px, 1fr));
  gap: 12px;
}
.path-card {
  position: relative;
  padding: 16px 17px;
  text-align: left;
  cursor: pointer;
  background: var(--panel);
  transition: transform 180ms var(--ease), box-shadow 180ms var(--ease), border-color 180ms var(--ease);
}
.path-card:hover { border-color: var(--link-hover-border); transform: translateY(-2px); box-shadow: var(--glass-elev-2); }
.path-card.active { border-color: var(--ink); box-shadow: 0 0 0 1px var(--ink); }
.path-card h3 {
  margin: 0 0 6px;
  font-size: 14.5px;
  font-weight: 600;
  letter-spacing: -0.2px;
  color: var(--ink);
}
.path-card .desc {
  margin: 0 0 10px;
  font-size: 12.8px;
  line-height: 1.66;
  color: var(--muted);
  display: -webkit-box;
  -webkit-line-clamp: 3;
  -webkit-box-orient: vertical;
  overflow: hidden;
}
.path-card .meta { margin: 0; font-size: 11px; color: var(--faint); }
.mark {
  position: absolute;
  top: 14px;
  right: 14px;
  width: 18px;
  height: 18px;
  border: 1px solid var(--line);
  border-radius: 50%;
  display: grid;
  place-items: center;
  font-size: 10px;
  color: var(--muted);
  background: var(--panel);
  transition: background 160ms var(--ease), border-color 160ms var(--ease);
}
.path-card.active .mark { background: var(--solid-bg); border-color: var(--solid-border); color: var(--solid-ink); }

.confirm { margin-top: 14px; padding: 18px 20px 20px; }
.fields { display: flex; gap: 14px; flex-wrap: wrap; }
.field { flex: 1; min-width: 150px; display: grid; gap: 6px; }
.field > span { font-size: 12.5px; font-weight: 600; color: var(--ink2); }
.confirm-foot { display: flex; align-items: center; gap: 10px; flex-wrap: wrap; margin-top: 16px; }
.confirm-foot .hint { font-size: 12px; color: var(--faint); }

@media (max-width: 680px) {
  .path-grid { grid-template-columns: minmax(0, 1fr); }
  .confirm { padding: 16px; }
}
</style>
