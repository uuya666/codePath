import { defineStore } from 'pinia'
import { ref } from 'vue'
import { http } from '../api/http'
import { useFavoritesStore } from './favorites'

const TOKEN_KEY = 'cp_token'
const PROFILE_KEY = 'cp_profile'

export const useAuthStore = defineStore('auth', () => {
  const token = ref<string | null>(localStorage.getItem(TOKEN_KEY))
  const saved = localStorage.getItem(PROFILE_KEY)
  const displayName = ref(saved ? JSON.parse(saved).displayName : '')
  const userId = ref<number | null>(saved ? JSON.parse(saved).userId : null)

  function persist(payload: { token: string; displayName: string; userId: number }) {
    token.value = payload.token
    displayName.value = payload.displayName
    userId.value = payload.userId
    localStorage.setItem(TOKEN_KEY, payload.token)
    localStorage.setItem(PROFILE_KEY, JSON.stringify({ displayName: payload.displayName, userId: payload.userId }))
  }

  function applySession(data: { token: string; displayName: string; userId: number }) {
    persist(data)
    void useFavoritesStore().syncWithCloud()
  }

  async function login(username: string, password: string) {
    const { data } = await http.post('/auth/login', { username, password })
    persist(data)
    void useFavoritesStore().syncWithCloud()
  }

  async function register(payload: {
    username: string
    password: string
    displayName: string
    targetRole?: string
    prepareWeeks?: number
  }) {
    const { data } = await http.post('/auth/register', { ...payload, learningPathId: 1 })
    persist(data)
    void useFavoritesStore().syncWithCloud()
  }

  function logout() {
    token.value = null
    displayName.value = ''
    userId.value = null
    localStorage.removeItem(TOKEN_KEY)
    localStorage.removeItem(PROFILE_KEY)
  }

  return { token, displayName, userId, login, register, logout, applySession, persist }
})
