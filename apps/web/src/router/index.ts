import { createRouter, createWebHistory } from 'vue-router'

const router = createRouter({
  history: createWebHistory(),
  routes: [
    { path: '/', component: () => import('../views/HomeView.vue') },
    { path: '/path', component: () => import('../views/auth/PathSelectView.vue') },
    { path: '/plan', component: () => import('../views/learning/LearningPlanView.vue') },
    { path: '/login', component: () => import('../views/auth/LoginView.vue') },
    { path: '/register', component: () => import('../views/auth/RegisterView.vue') },
    { path: '/account', component: () => import('../views/auth/AccountView.vue') },
    { path: '/search', component: () => import('../views/search/SearchView.vue') },
    { path: '/knowledge/:code', component: () => import('../views/knowledge/KnowledgeView.vue') },
    { path: '/learn', component: () => import('../views/learning/CourseCenterView.vue') },
    { path: '/learn/:courseSlug/:lessonSlug', component: () => import('../views/learning/LessonView.vue') },
    { path: '/problems', component: () => import('../views/judge/ProblemListView.vue') },
    { path: '/problems/:slug', component: () => import('../views/judge/ProblemView.vue') },
    { path: '/contests', component: () => import('../views/judge/ContestListView.vue') },
    { path: '/contests/:slug', component: () => import('../views/judge/ContestDetailView.vue') },
    { path: '/mistakes', component: () => import('../views/mistakes/MistakeView.vue') },
    { path: '/training', component: () => import('../views/training/TrainingView.vue') },
    { path: '/interview', component: () => import('../views/interview/InterviewView.vue') },
    { path: '/resume', component: () => import('../views/resume/ResumeJdView.vue') },
    { path: '/community', component: () => import('../views/community/CommunityView.vue') },
    { path: '/community/:id', component: () => import('../views/community/CommunityPostView.vue') },
    { path: '/growth', component: () => import('../views/growth/GrowthView.vue') },
  ],
  scrollBehavior: () => ({ top: 0 }),
})

export default router
