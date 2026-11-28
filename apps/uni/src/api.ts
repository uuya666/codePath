import { useAuthStore } from './store'
import { request as uniRequest } from './shims/uni'

const BASE = '/api/v1'

async function call<T>(method: string, path: string, data?: unknown): Promise<{ data: T }> {
  const auth = useAuthStore()
  const header: Record<string, string> = {}
  if (auth.token) header.Authorization = `Bearer ${auth.token}`
  const { data: body, statusCode } = await uniRequest<{
    code?: number
    message?: string
    data?: T
  }>({
    url: `${BASE}${path}`,
    method,
    data,
    header,
  })
  if (statusCode >= 400) {
    throw new Error((body as any)?.message || `HTTP ${statusCode}`)
  }
  if (body && typeof body.code === 'number' && body.code !== 0) {
    throw new Error(body.message || '请求失败')
  }
  return { data: (body?.data as T) }
}

/** 兼容原 axios 风格调用面，底层走 uni.request shim，便于迁小程序 */
export const http = {
  get: <T = any>(url: string, cfg?: { params?: Record<string, unknown> }) => {
    const q = cfg?.params
      ? '?' + new URLSearchParams(
          Object.entries(cfg.params)
            .filter(([, v]) => v != null)
            .map(([k, v]) => [k, String(v)]),
        ).toString()
      : ''
    return call<T>('GET', url + q)
  },
  post: <T = any>(url: string, data?: unknown) => call<T>('POST', url, data),
  put: <T = any>(url: string, data?: unknown) => call<T>('PUT', url, data),
  delete: <T = any>(url: string) => call<T>('DELETE', url),
}
