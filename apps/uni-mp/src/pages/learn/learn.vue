<template>
  <view class="page-pad">
    <view class="title">学习站</view>
    <view class="muted" style="margin:0 24rpx">按内容域浏览课程</view>
    <view v-if="error" class="err" style="margin:16rpx 24rpx">{{ error }}</view>
    <view v-for="c in categories" :key="c.id" class="card">
      <view style="font-weight:600">{{ c.name }}</view>
      <view class="muted">{{ c.description }}</view>
    </view>
    <view v-for="course in courses" :key="course.id" class="card">
      <view style="font-weight:600">{{ course.title }}</view>
      <view class="muted">{{ course.categoryName || course.difficulty }} · {{ course.summary }}</view>
    </view>
  </view>
</template>

<script setup lang="ts">
import { onMounted, ref } from 'vue'
import { http } from '../../utils/http'

const categories = ref<any[]>([])
const courses = ref<any[]>([])
const error = ref('')

onMounted(async () => {
  try {
    const [cat, list] = await Promise.all([
      http.get('/categories'),
      http.get('/courses'),
    ])
    categories.value = (cat.data as any) || []
    courses.value = (list.data as any) || []
  } catch (e: any) {
    error.value = e?.message || '加载失败'
  }
})
</script>
