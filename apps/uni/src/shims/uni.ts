/**
 * uni-app API 薄封装：H5 下用浏览器实现，迁入 @dcloudio 后可改为直接调全局 uni。
 */
type RequestOpts = {
  url: string
  method?: string
  data?: unknown
  header?: Record<string, string>
  timeout?: number
}

export function navigateTo(url: string) {
  if (typeof window !== 'undefined') {
    window.location.hash = url.startsWith('/') ? `#${url}` : `#/${url}`
  }
}

export function showToast(title: string) {
  if (typeof window !== 'undefined') {
    // H5 简易提示；正式小程序用 uni.showToast
    console.info('[toast]', title)
  }
}

/** H5 用 speechSynthesis；小程序侧可改为插件 TTS */
export function speakText(text: string) {
  const t = (text || '').trim()
  if (!t || typeof window === 'undefined' || !('speechSynthesis' in window)) return
  try {
    window.speechSynthesis.cancel()
    const u = new SpeechSynthesisUtterance(t)
    u.lang = 'zh-CN'
    window.speechSynthesis.speak(u)
  } catch {
    /* ignore */
  }
}

export function getStorageSync(key: string): string {
  try {
    return localStorage.getItem(key) || ''
  } catch {
    return ''
  }
}

export function setStorageSync(key: string, value: string) {
  try {
    localStorage.setItem(key, value)
  } catch {
    /* ignore */
  }
}

export function request<T = unknown>(opts: RequestOpts): Promise<{ data: T; statusCode: number }> {
  const method = (opts.method || 'GET').toUpperCase()
  const headers: Record<string, string> = {
    'Content-Type': 'application/json',
    ...(opts.header || {}),
  }
  return fetch(opts.url, {
    method,
    headers,
    body: method === 'GET' || method === 'HEAD' ? undefined : JSON.stringify(opts.data ?? {}),
    signal: AbortSignal.timeout(opts.timeout || 15000),
  }).then(async (res) => {
    const data = (await res.json()) as T
    return { data, statusCode: res.status }
  })
}

export const uniShim = { navigateTo, showToast, getStorageSync, setStorageSync, request, speakText }
