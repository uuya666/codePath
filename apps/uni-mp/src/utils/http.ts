import { useAuthStore } from '../stores/auth'
import { API_BASE } from './config'

type Resp<T> = { code?: number; message?: string; data?: T }

function request<T>(method: string, path: string, data?: unknown): Promise<{ data: T }> {
  const auth = useAuthStore()
  const header: Record<string, string> = { 'Content-Type': 'application/json' }
  if (auth.token) header.Authorization = `Bearer ${auth.token}`
  return new Promise((resolve, reject) => {
    uni.request({
      url: `${API_BASE}${path}`,
      method: method as any,
      data: data as any,
      header,
      timeout: 20000,
      success: (res) => {
        const body = res.data as Resp<T>
        if (res.statusCode && res.statusCode >= 400) {
          reject(new Error((body as any)?.message || `HTTP ${res.statusCode}`))
          return
        }
        if (body && typeof body.code === 'number' && body.code !== 0) {
          reject(new Error(body.message || '请求失败'))
          return
        }
        resolve({ data: body?.data as T })
      },
      fail: (err) => reject(new Error(err.errMsg || '网络错误')),
    })
  })
}

export const http = {
  get: <T = any>(url: string, cfg?: { params?: Record<string, unknown> }) => {
    let path = url
    if (cfg?.params) {
      const q = Object.entries(cfg.params)
        .filter(([, v]) => v != null)
        .map(([k, v]) => `${encodeURIComponent(k)}=${encodeURIComponent(String(v))}`)
        .join('&')
      if (q) path += (path.includes('?') ? '&' : '?') + q
    }
    return request<T>('GET', path)
  },
  post: <T = any>(url: string, data?: unknown) => request<T>('POST', url, data),
}
