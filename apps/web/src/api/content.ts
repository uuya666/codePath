import { http } from './http'

export interface Category {
  id: number
  code: string
  name: string
  sortOrder: number
  visible: boolean
  description?: string
}

export interface CourseCard {
  id: number
  slug: string
  title: string
  summary: string
  difficulty: string
  categoryCode: string
  categoryName: string
  updatedAt: string
  progressPercent: number
}

export interface LessonDetail {
  id: number
  slug: string
  title: string
  courseId: number
  courseSlug: string
  courseTitle: string
  courseSummary: string
  contentVersion: string
  sourceUrl: string
  licenseInfo: string
  blocks: Array<{
    id: number
    blockType: string
    language?: string
    title?: string
    bodyMd?: string
    externalUrl?: string
  }>
  catalog: Array<{
    id: number
    title: string
    lessons: Array<{
      id: number
      slug: string
      title: string
      current: boolean
      completed: boolean
    }>
  }>
  prevLessonId?: number
  prevLessonSlug?: string
  nextLessonId?: number
  nextLessonSlug?: string
  relatedProblems: Array<{ id: number; slug: string; title: string; difficulty: string }>
  completed: boolean
}

export async function fetchCategories() {
  const { data } = await http.get<Category[]>('/categories')
  return data
}

export async function fetchCourses(params: { category?: string; q?: string; page?: number }) {
  const { data } = await http.get<{ total: number; items: CourseCard[] }>('/courses', { params })
  return data
}

export async function fetchLesson(courseSlug: string, lessonSlug: string) {
  const { data } = await http.get<LessonDetail>(`/courses/${courseSlug}/lessons/${lessonSlug}`)
  return data
}

export async function completeLesson(lessonId: number) {
  await http.post('/progress/complete', { lessonId })
}
