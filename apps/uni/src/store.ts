import { defineStore } from 'pinia'
import { ref } from 'vue'

const KEY = 'cp_uni_token'

export const useAuthStore = defineStore('auth', () => {
  const token = ref(localStorage.getItem(KEY) || '')
  const displayName = ref(localStorage.getItem('cp_uni_name') || '')

  function setSession(t: string, name: string) {
    token.value = t
    displayName.value = name
    localStorage.setItem(KEY, t)
    localStorage.setItem('cp_uni_name', name)
  }

  function logout() {
    token.value = ''
    displayName.value = ''
    localStorage.removeItem(KEY)
    localStorage.removeItem('cp_uni_name')
  }

  return { token, displayName, setSession, logout }
})
