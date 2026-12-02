import axios from 'axios'
import { useAuthStore } from '../stores/auth'

export const http = axios.create({
  baseURL: '/api/v1',
  timeout: 15000,
})

http.interceptors.request.use((config) => {
  const auth = useAuthStore()
  if (auth.token) {
    config.headers.Authorization = `Bearer ${auth.token}`
  }
  return config
})

http.interceptors.response.use(
  (resp) => {
    const body = resp.data
    if (body && typeof body.code === 'number' && body.code !== 0) {
      return Promise.reject(new Error(body.message || '请求失败'))
    }
    return body?.data !== undefined ? { ...resp, data: body.data } : resp
  },
  (err) => {
    const msg =
      err?.response?.data?.message
      || err?.message
      || '请求失败'
    return Promise.reject(Object.assign(new Error(msg), {
      response: err?.response,
      status: err?.response?.status,
      original: err,
    }))
  },
)
