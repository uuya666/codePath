import { createApiClient } from '@codepath/api'
import { useAuthStore } from '../stores/auth'

/** 用户端共享 API 客户端（类型来自 @codepath/api） */
export const api = createApiClient({
  baseURL: '/api/v1',
  getToken: () => useAuthStore().token,
})
