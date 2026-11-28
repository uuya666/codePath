import { defineStore } from 'pinia'
import { ref } from 'vue'
import { getStorageSync, setStorageSync } from './shims/uni'

const KEY = 'cp_uni_token'
const NAME_KEY = 'cp_uni_name'

export const useAuthStore = defineStore('auth', () => {
  const token = ref(getStorageSync(KEY) || '')
  const displayName = ref(getStorageSync(NAME_KEY) || '')

  function setSession(t: string, name: string) {
    token.value = t
    displayName.value = name
    setStorageSync(KEY, t)
    setStorageSync(NAME_KEY, name)
  }

  function logout() {
    token.value = ''
    displayName.value = ''
    setStorageSync(KEY, '')
    setStorageSync(NAME_KEY, '')
  }

  return { token, displayName, setSession, logout }
})
