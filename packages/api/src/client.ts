import axios, { type AxiosInstance } from 'axios'
import type {
  AiProviderStatus,
  ApiResponse,
  AuthSession,
  LanguageMeta,
  ProblemDetail,
  ProblemSummary,
  SubmissionStatus,
  SubmissionSummary,
} from './types'

export interface CreateApiClientOptions {
  baseURL?: string
  timeout?: number
  getToken?: () => string | null | undefined
}

export interface CodePathApi {
  raw: AxiosInstance
  login: (username: string, password: string) => Promise<AuthSession>
  listProblems: (difficulty?: string) => Promise<ProblemSummary[]>
  getProblem: (slug: string) => Promise<ProblemDetail>
  listLanguages: () => Promise<LanguageMeta[]>
  submit: (body: {
    problemId: number
    language: string
    code: string
  }) => Promise<{ submissionId: number; status: string }>
  getSubmission: (id: number) => Promise<SubmissionStatus>
  deleteSubmission: (id: number) => Promise<void>
  /** 批量删除；判题中的会被跳过，skipped 里回传 id */
  deleteSubmissions: (ids: number[]) => Promise<{ deleted: number; skipped: number[] }>
  listSubmissions: (opts?: { problemId?: number; limit?: number }) => Promise<SubmissionSummary[]>
  getAiStatus: () => Promise<AiProviderStatus>
}

function unwrap<T>(resp: { data: ApiResponse<T> | T }): T {
  const body = resp.data as ApiResponse<T>
  if (body && typeof body === 'object' && 'code' in body) {
    if (body.code !== 0) {
      throw new Error(body.message || '请求失败')
    }
    return body.data
  }
  return resp.data as T
}

export function createApiClient(opts: CreateApiClientOptions = {}): CodePathApi {
  const raw = axios.create({
    baseURL: opts.baseURL ?? '/api/v1',
    timeout: opts.timeout ?? 15000,
  })

  raw.interceptors.request.use((config) => {
    const token = opts.getToken?.()
    if (token) {
      config.headers.Authorization = `Bearer ${token}`
    }
    return config
  })

  return {
    raw,
    async login(username, password) {
      return unwrap(await raw.post<ApiResponse<AuthSession>>('/auth/login', { username, password }))
    },
    async listProblems(difficulty) {
      return unwrap(
        await raw.get<ApiResponse<ProblemSummary[]>>('/problems', {
          params: { difficulty: difficulty || undefined },
        }),
      )
    },
    async getProblem(slug) {
      return unwrap(await raw.get<ApiResponse<ProblemDetail>>(`/problems/${slug}`))
    },
    async listLanguages() {
      return unwrap(await raw.get<ApiResponse<LanguageMeta[]>>('/meta/languages'))
    },
    async submit(body) {
      return unwrap(await raw.post('/submissions', body))
    },
    async getSubmission(id) {
      return unwrap(await raw.get<ApiResponse<SubmissionStatus>>(`/submissions/${id}`))
    },
    async deleteSubmission(id) {
      unwrap(await raw.delete<ApiResponse<null>>(`/submissions/${id}`))
    },
    async deleteSubmissions(ids) {
      return unwrap(
        await raw.post<ApiResponse<{ deleted: number; skipped: number[] }>>(
          '/submissions/batch-delete',
          { ids },
        ),
      )
    },
    async listSubmissions(opts) {
      return unwrap(
        await raw.get<ApiResponse<SubmissionSummary[]>>('/submissions', {
          params: {
            problemId: opts?.problemId,
            limit: opts?.limit,
          },
        }),
      )
    },
    async getAiStatus() {
      return unwrap(await raw.get<ApiResponse<AiProviderStatus>>('/admin/ai-status'))
    },
  }
}
