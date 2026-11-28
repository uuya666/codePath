import { defineStore } from 'pinia'
import { ref } from 'vue'

const KEY = 'cp_uni_token'
const NAME_KEY = 'cp_uni_name'

export const useAuthStore = defineStore('auth', () => {
  const token = ref(uni.getStorageSync(KEY) || '')
  const displayName = ref(uni.getStorageSync(NAME_KEY) || '')

  function setSession(t: string, name: string) {
    token.value = t
    displayName.value = name
    uni.setStorageSync(KEY, t)
    uni.setStorageSync(NAME_KEY, name)
  }

  function logout() {
    token.value = ''
    displayName.value = ''
    uni.removeStorageSync(KEY)
    uni.removeStorageSync(NAME_KEY)
  }

  return { token, displayName, setSession, logout }
})
