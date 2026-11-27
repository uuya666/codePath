import axios from 'axios'

const TOKEN_KEY = 'cp_admin_token'

export const http = axios.create({ baseURL: '/api/v1', timeout: 15000 })

http.interceptors.request.use((config) => {
  const token = localStorage.getItem(TOKEN_KEY)
  if (token) config.headers.Authorization = `Bearer ${token}`
  return config
})

http.interceptors.response.use(
  (resp) => {
    const body = resp.data
    if (body && typeof body.code === 'number' && body.code !== 0) {
      return Promise.reject(new Error(body.message || '请求失败'))
    }
    return { ...resp, data: body?.data }
  },
  (err) => Promise.reject(err),
)

export async function login(username: string, password: string) {
  const { data } = await http.post('/auth/login', { username, password })
  if (data.role !== 'ADMIN' && data.role !== 'CONTENT_OPS') {
    throw new Error('需要管理员或内容运营账号')
  }
  localStorage.setItem(TOKEN_KEY, data.token)
  localStorage.setItem('cp_admin_name', data.displayName)
  return data
}

export function logout() {
  localStorage.removeItem(TOKEN_KEY)
  localStorage.removeItem('cp_admin_name')
}

export function isLoggedIn() {
  return !!localStorage.getItem(TOKEN_KEY)
}
