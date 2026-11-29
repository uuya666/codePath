<template>
  <view class="page">
    <view class="page-head">
      <view class="page-head__main">
        <view class="page-title">成长</view>
        <view class="page-sub">每日打卡与本周排行榜</view>
      </view>
    </view>

    <view v-if="!auth.token" class="notice notice--warn">
      <text>请先到「我的」登录后再打卡。</text>
      <view class="notice__row">
        <navigator url="/pages/login/login" class="btn btn--sm">去登录</navigator>
      </view>
    </view>

    <view v-if="error" class="notice notice--err">{{ error }}</view>

    <view v-if="profile" class="card growth">
      <view class="kpis">
        <view class="kpi">
          <view class="kpi__num">{{ profile.totalPoints ?? 0 }}</view>
          <view class="kpi__label">成长值</view>
        </view>
        <view class="kpi">
          <view class="kpi__num">{{ profile.checkinStreak ?? 0 }}<text class="growth__unit">天</text></view>
          <view class="kpi__label">连续打卡</view>
        </view>
      </view>
      <button
        class="btn btn--block growth__btn"
        :disabled="profile.checkedInToday || busy"
        hover-class="btn--press"
        @click="checkin"
      >{{ profile.checkedInToday ? '今日已打卡' : (busy ? '打卡中…' : '立即打卡') }}</button>
    </view>

    <view class="section-head">
      <view class="section-title">排行榜</view>
      <text v-if="board.length" class="section-note mono">TOP {{ board.length }}</text>
    </view>

    <view v-if="!board.length" class="empty">暂无排行数据</view>
    <view v-else class="rows">
      <view v-for="e in board" :key="e.userId" class="row">
        <view class="rank" :class="{ 'rank--top': e.rank <= 3 }">{{ e.rank }}</view>
        <view class="row__main">
          <view class="row__title">{{ e.displayName || e.username }}</view>
        </view>
        <text class="row__num">{{ e.score }}</text>
      </view>
    </view>
  </view>
</template>

<script setup lang="ts">
import { onMounted, ref } from 'vue'
import { http } from '../../utils/http'
import { useAuthStore } from '../../stores/auth'

const auth = useAuthStore()
const profile = ref<any>(null)
const board = ref<any[]>([])
const error = ref('')
const busy = ref(false)

async function load() {
  error.value = ''
  try {
    const b = await http.get('/growth/leaderboard', { params: { limit: 10 } })
    board.value = (b.data as any) || []
    if (auth.token) {
      const p = await http.get('/growth/me')
      profile.value = p.data
    }
  } catch (e: any) {
    error.value = e?.message || '加载失败'
  }
}

async function checkin() {
  busy.value = true
  try {
    await http.post('/growth/checkin')
    await load()
  } catch (e: any) {
    error.value = e?.message || '打卡失败'
  } finally {
    busy.value = false
  }
}

onMounted(load)
</script>

<style scoped>
.growth { padding-bottom: 14px; }
.growth__unit { font-size: 13px; font-weight: 600; margin-left: 2px; }
.growth__btn { margin-top: 14px; }

.rank {
  flex: none;
  display: flex;
  align-items: center;
  justify-content: center;
  width: 24px;
  height: 24px;
  border: 1px solid var(--line);
  border-radius: 7px;
  background: #fbfcfe;
  font-family: var(--font-mono);
  font-size: 11.5px;
  font-weight: 600;
  color: var(--muted);
}
.rank--top { border-color: var(--ink); background: var(--ink); color: #fff; }
</style>
