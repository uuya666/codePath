import { createRouter, createWebHistory, type RouteRecordRaw } from 'vue-router'

const routes: RouteRecordRaw[] = [
  { path: '/', component: () => import('../views/HomeView.vue'), meta: { title: '首页' } },
  { path: '/path', component: () => import('../views/learning/RoadmapView.vue'), meta: { title: '学习路线' } },
  { path: '/plan', component: () => import('../views/learning/LearningPlanView.vue'), meta: { title: '学习计划' } },
  { path: '/login', component: () => import('../views/auth/LoginView.vue'), meta: { title: '登录' } },
  { path: '/register', component: () => import('../views/auth/RegisterView.vue'), meta: { title: '注册' } },
  { path: '/account', component: () => import('../views/auth/AccountView.vue'), meta: { title: '我的资料' } },
  { path: '/feedback', component: () => import('../views/feedback/FeedbackView.vue'), meta: { title: '问题反馈' } },
  { path: '/search', component: () => import('../views/search/SearchView.vue'), meta: { title: '站内搜索' } },
  { path: '/knowledge/:code', component: () => import('../views/knowledge/KnowledgeView.vue'), meta: { title: '知识点' } },
  { path: '/learn', component: () => import('../views/learning/CourseCenterView.vue'), meta: { title: '学习站' } },
  { path: '/favorites', component: () => import('../views/learning/FavoritesView.vue'), meta: { title: '我的收藏' } },
  { path: '/learn/:courseSlug/:lessonSlug', component: () => import('../views/learning/LessonView.vue'), meta: { title: '章节阅读' } },
  { path: '/problems', component: () => import('../views/judge/ProblemListView.vue'), meta: { title: '题库' } },
  { path: '/camps', component: () => import('../views/judge/CampListView.vue'), meta: { title: '项目集训营' } },
  { path: '/camps/:slug', component: () => import('../views/judge/CampDetailView.vue'), meta: { title: '集训营' } },
  { path: '/submissions', component: () => import('../views/judge/SubmissionsView.vue'), meta: { title: '提交记录' } },
  { path: '/problems/:slug', component: () => import('../views/judge/ProblemView.vue'), meta: { title: '题目' } },
  { path: '/practice', component: () => import('../views/judge/PracticeView.vue'), meta: { title: '练习沙箱' } },
  { path: '/mistakes', component: () => import('../views/mistakes/MistakeView.vue'), meta: { title: '错题本' } },
  { path: '/training', component: () => import('../views/training/TrainingView.vue'), meta: { title: '训练反馈' } },
  { path: '/interview', component: () => import('../views/interview/InterviewView.vue'), meta: { title: 'AI 面试' } },
  { path: '/resume', component: () => import('../views/resume/ResumeJdView.vue'), meta: { title: '简历 / 岗位描述' } },
  { path: '/community', component: () => import('../views/community/CommunityView.vue'), meta: { title: '社区' } },
  { path: '/community/:id', component: () => import('../views/community/CommunityPostView.vue'), meta: { title: '帖子' } },
  { path: '/growth', component: () => import('../views/growth/GrowthView.vue'), meta: { title: '打卡日历' } },
  { path: '/:pathMatch(.*)*', component: () => import('../views/NotFoundView.vue'), meta: { title: '未找到' } },
]

const router = createRouter({
  history: createWebHistory(),
  routes,
  scrollBehavior: () => ({ top: 0 }),
})

router.afterEach((to) => {
  const page = typeof to.meta.title === 'string' ? to.meta.title : ''
  document.title = page ? `${page} · CodePath` : 'CodePath'
})

export default router
