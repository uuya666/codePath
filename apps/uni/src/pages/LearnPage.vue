<template>
  <div>
    <h1>学习站</h1>
    <p class="muted">按内容域浏览课程</p>
    <p v-if="error" class="err">{{ error }}</p>
    <div v-for="c in categories" :key="c.id" class="card">
      <strong>{{ c.name }}</strong>
      <p class="muted">{{ c.description }}</p>
    </div>
    <div v-for="course in courses" :key="course.id" class="card">
      <strong>{{ course.title }}</strong>
      <p class="muted">{{ course.categoryName || course.difficulty }} · {{ course.summary }}</p>
    </div>
  </div>
</template>

<script setup lang="ts">
import { onMounted, ref } from 'vue'
import { http } from '../api'

const categories = ref<any[]>([])
const courses = ref<any[]>([])
const error = ref('')

onMounted(async () => {
  try {
    const [cat, list] = await Promise.all([
      http.get('/categories'),
      http.get('/courses'),
    ])
    categories.value = cat.data || []
    courses.value = list.data || []
  } catch (e: any) {
    error.value = e?.message || '加载失败'
  }
})
</script>
