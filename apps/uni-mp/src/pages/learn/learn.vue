<template>
  <view class="page">
    <view class="page-head">
      <view class="page-head__main">
        <view class="page-title">学习站</view>
        <view class="page-sub">按内容域浏览课程</view>
      </view>
    </view>

    <view v-if="error" class="notice notice--err">{{ error }}</view>

    <view class="section-head">
      <view class="section-title">内容域</view>
      <text class="section-note mono">{{ categories.length }} 个方向</text>
    </view>

    <view v-if="categories.length" class="list">
      <view v-for="c in categories" :key="c.id" class="card">
        <view class="card__title">{{ c.name }}</view>
        <view v-if="c.description" class="card__desc clamp2">{{ c.description }}</view>
      </view>
    </view>
    <view v-else class="empty">暂无内容域</view>

    <view class="section-head">
      <view class="section-title">课程</view>
      <text class="section-note mono">{{ courses.length }} 门</text>
    </view>

    <view v-if="courses.length" class="list">
      <view v-for="course in courses" :key="course.id" class="card">
        <view class="card__title">{{ course.title }}</view>
        <view class="course__tags">
          <text v-if="course.categoryName" class="tag tag--blue">{{ course.categoryName }}</text>
          <text v-if="course.difficulty" class="tag">{{ course.difficulty }}</text>
        </view>
        <view v-if="course.summary" class="card__desc clamp2">{{ course.summary }}</view>
      </view>
    </view>
    <view v-else class="empty">暂无课程</view>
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

<style scoped>
.course__tags {
  display: flex;
  flex-wrap: wrap;
  gap: 6px;
  margin-top: 8px;
}
</style>
