import { createRouter, createWebHistory } from 'vue-router'
import { isLoggedIn } from './api'

const router = createRouter({
  history: createWebHistory(),
  routes: [
    { path: '/login', component: () => import('./views/LoginView.vue') },
    {
      path: '/',
      component: () => import('./views/Layout.vue'),
      children: [
        { path: '', redirect: '/dashboard' },
        { path: 'dashboard', component: () => import('./views/DashboardView.vue') },
        { path: 'lessons', component: () => import('./views/LessonsView.vue') },
        { path: 'problems', component: () => import('./views/ProblemsView.vue') },
        { path: 'users', component: () => import('./views/UsersView.vue') },
        { path: 'feedback', component: () => import('./views/FeedbackView.vue') },
        { path: 'audit', component: () => import('./views/AuditView.vue') },
        { path: 'ai-logs', component: () => import('./views/AiLogsView.vue') },
        { path: 'retention', component: () => import('./views/RetentionView.vue') },
        { path: 'link-check', component: () => import('./views/LinkCheckView.vue') },
        { path: 'growth', component: () => import('./views/GrowthConfigView.vue') },
        { path: 'system', component: () => import('./views/SystemStatusView.vue') },
        { path: 'categories', component: () => import('./views/CategoriesView.vue') },
        { path: ':pathMatch(.*)*', component: () => import('./views/NotFoundView.vue') },
      ],
    },
    { path: '/:pathMatch(.*)*', component: () => import('./views/NotFoundView.vue') },
  ],
})

router.beforeEach((to) => {
  if (to.path !== '/login' && !isLoggedIn()) return '/login'
  if (to.path === '/login' && isLoggedIn()) return '/dashboard'
})

export default router
