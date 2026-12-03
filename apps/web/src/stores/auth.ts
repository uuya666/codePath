import { defineStore } from 'pinia'
import { ref } from 'vue'
import { http } from '../api/http'
import { useFavoritesStore } from './favorites'

const TOKEN_KEY = 'cp_token'
const PROFILE_KEY = 'cp_profile'

export const useAuthStore = defineStore('auth', () => {
  const token = ref<string | null>(localStorage.getItem(TOKEN_KEY))
  const saved = localStorage.getItem(PROFILE_KEY)
  const parsed = saved ? JSON.parse(saved) : null
  const displayName = ref(parsed?.displayName || '')
  const userId = ref<number | null>(parsed?.userId ?? null)
  const avatarUrl = ref<string>(parsed?.avatarUrl || '')
  const role = ref<string>(parsed?.role || '')

  function persist(payload: {
    token: string
    displayName: string
    userId: number
    avatarUrl?: string | null
    role?: string | null
  }) {
    token.value = payload.token
    displayName.value = payload.displayName
    userId.value = payload.userId
    avatarUrl.value = payload.avatarUrl || ''
    role.value = payload.role || ''
    localStorage.setItem(TOKEN_KEY, payload.token)
    localStorage.setItem(
      PROFILE_KEY,
      JSON.stringify({
        displayName: payload.displayName,
        userId: payload.userId,
        avatarUrl: avatarUrl.value,
        role: role.value,
      }),
    )
  }

  function applySession(data: {
    token: string
    displayName: string
    userId: number
    avatarUrl?: string | null
    role?: string | null
  }) {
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
    avatarUrl.value = ''
    role.value = ''
    localStorage.removeItem(TOKEN_KEY)
    localStorage.removeItem(PROFILE_KEY)
  }

  return { token, displayName, userId, avatarUrl, role, login, register, logout, applySession, persist }
})
