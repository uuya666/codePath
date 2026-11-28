/** 小程序真机请改为可访问的后端地址；开发者工具可开「不校验合法域名」 */
export const API_BASE =
  (typeof process !== 'undefined' && (process as any).env?.VITE_API_BASE) ||
  'http://127.0.0.1:8080/api/v1'
