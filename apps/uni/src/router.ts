import { createRouter, createWebHistory } from 'vue-router'

export default createRouter({
  history: createWebHistory(),
  routes: [
    { path: '/', component: () => import('./pages/HomePage.vue') },
    { path: '/learn', component: () => import('./pages/LearnPage.vue') },
    { path: '/plan', component: () => import('./pages/PlanPage.vue') },
    { path: '/interview', component: () => import('./pages/InterviewPage.vue') },
    { path: '/mistakes', component: () => import('./pages/MistakesPage.vue') },
    { path: '/growth', component: () => import('./pages/GrowthPage.vue') },
    { path: '/me', component: () => import('./pages/MePage.vue') },
    { path: '/login', component: () => import('./pages/LoginPage.vue') },
  ],
})
