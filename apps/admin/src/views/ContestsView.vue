<template>
  <div>
    <h2 style="font-family:var(--serif);margin-top:0">比赛</h2>
    <p class="muted">创建草稿比赛并挂题，发布后用户可报名；提交需带 contestId</p>
    <div class="toolbar">
      <button class="btn ghost" :disabled="loading" @click="load">刷新</button>
    </div>
    <p v-if="error" class="err">{{ error }}</p>
    <p v-if="ok" class="muted">{{ ok }}</p>
    <p v-if="loading" class="muted">加载中…</p>

    <div class="panel">
      <h3 style="margin-top:0">新建草稿</h3>
      <div class="toolbar" style="flex-direction:column;align-items:stretch;max-width:560px">
        <input class="input" v-model="form.slug" placeholder="slug" />
        <input class="input" v-model="form.title" placeholder="标题" />
        <textarea class="textarea" v-model="form.descriptionMd" rows="3" placeholder="说明 Markdown" />
        <input class="input" v-model="form.startAt" placeholder="开始 2026-01-01T00:00:00" />
        <input class="input" v-model="form.endAt" placeholder="结束 2026-12-31T23:59:59" />
        <input class="input" v-model="form.problemIds" placeholder="题目 ID，逗号分隔，如 1,2,3" />
        <input class="input" type="number" min="0" v-model.number="form.freezeMinutesBeforeEnd" placeholder="结束前封榜分钟数，0=不封" />
        <button class="btn" :disabled="busy" @click="create">创建草稿</button>
      </div>
    </div>

    <div v-if="!loading" class="panel">
      <table class="table">
        <thead>
          <tr><th>ID</th><th>比赛</th><th>状态</th><th>封榜(分)</th><th>时间</th><th></th></tr>
        </thead>
        <tbody>
          <tr v-for="c in rows" :key="c.id">
            <td>{{ c.id }}</td>
            <td>{{ c.title }}<div class="muted">{{ c.slug }}</div></td>
            <td>{{ c.status }}</td>
            <td>
              <input
                class="input"
                type="number"
                min="0"
                style="width:88px"
                :value="c.freeze_minutes_before_end ?? c.freezeMinutesBeforeEnd ?? 0"
                @change="onFreezeChange(c.id, $event)"
              />
            </td>
            <td class="muted">{{ c.start_at || c.startAt }} → {{ c.end_at || c.endAt }}</td>
            <td>
              <button
                v-if="c.status === 'DRAFT'"
                class="btn"
                :disabled="busyId === c.id"
                @click="publish(c.id)"
              >发布</button>
            </td>
          </tr>
          <tr v-if="!rows.length">
            <td colspan="6" class="muted">暂无比赛</td>
          </tr>
        </tbody>
      </table>
    </div>
  </div>
</template>

<script setup lang="ts">
import { onMounted, reactive, ref } from 'vue'
import { http } from '../api'

const rows = ref<any[]>([])
const error = ref('')
const ok = ref('')
const busy = ref(false)
const busyId = ref<number | null>(null)
const loading = ref(false)
const form = reactive({
  slug: '',
  title: '',
  descriptionMd: '',
  startAt: '2026-01-01T00:00:00',
  endAt: '2026-12-31T23:59:59',
  problemIds: '',
  freezeMinutesBeforeEnd: 60,
})

async function load() {
  error.value = ''
  loading.value = true
  try {
    const { data } = await http.get('/admin/contests')
    rows.value = data || []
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
    const problemIds = form.problemIds
      .split(/[,，\s]+/)
      .map((s) => s.trim())
      .filter(Boolean)
      .map(Number)
      .filter((n) => !Number.isNaN(n))
    await http.post('/admin/contests', {
      slug: form.slug,
      title: form.title,
      descriptionMd: form.descriptionMd,
      startAt: form.startAt,
      endAt: form.endAt,
      problemIds,
      freezeMinutesBeforeEnd: form.freezeMinutesBeforeEnd,
    })
    ok.value = '已创建草稿'
    form.slug = ''
    form.title = ''
    await load()
  } catch (e: any) {
    error.value = e?.message || '创建失败'
  } finally {
    busy.value = false
  }
}

async function publish(id: number) {
  busyId.value = id
  error.value = ''
  try {
    await http.post(`/admin/contests/${id}/publish`)
    await load()
  } catch (e: any) {
    error.value = e?.message || '发布失败'
  } finally {
    busyId.value = null
  }
}

function onFreezeChange(id: number, ev: Event) {
  const raw = (ev.target as HTMLInputElement).value
  void setFreeze(id, raw)
}

async function setFreeze(id: number, raw: string) {
  error.value = ''
  ok.value = ''
  try {
    const freezeMinutesBeforeEnd = Math.max(0, Number(raw) || 0)
    await http.put(`/admin/contests/${id}/freeze`, { freezeMinutesBeforeEnd })
    ok.value = `已更新封榜：结束前 ${freezeMinutesBeforeEnd} 分钟`
    await load()
  } catch (e: any) {
    error.value = e?.message || '更新封榜失败'
  }
}

onMounted(load)
</script>
