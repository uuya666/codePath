<template>
  <view class="page-pad">
    <view class="title">成长</view>
    <view v-if="!auth.token" class="err" style="margin:0 24rpx">请先到「我的」登录</view>
    <view v-if="error" class="err" style="margin:0 24rpx">{{ error }}</view>
    <view v-if="profile" class="card">
      <view>成长值 <text style="font-weight:700">{{ profile.totalPoints }}</text></view>
      <view>连续打卡 <text style="font-weight:700">{{ profile.checkinStreak }}</text> 天</view>
      <button
        class="btn"
        style="margin-top:16rpx"
        :disabled="profile.checkedInToday || busy"
        @click="checkin"
      >{{ profile.checkedInToday ? '今日已打卡' : '立即打卡' }}</button>
    </view>
    <view class="title" style="font-size:32rpx">排行榜</view>
    <view v-for="e in board" :key="e.userId" class="card">
      #{{ e.rank }} {{ e.displayName || e.username }} · {{ e.score }}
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
