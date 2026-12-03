/** 与后端 ApiResponse 对齐 */
export interface ApiResponse<T = unknown> {
  code: number
  message: string
  data: T
  traceId?: string
}

export interface AuthSession {
  token: string
  userId: number
  username: string
  displayName: string
  role: string
  targetRole?: string | null
  learningPathId?: number | null
}

export interface ProblemSummary {
  id: number
  slug: string
  title: string
  difficulty: string
}

export interface ProblemDetail extends ProblemSummary {
  descriptionMd: string
  hintMd?: string | null
  solutionMd?: string | null
  timeLimitMs: number
  memoryLimitMb: number
  samples: Array<{ input: string; output: string }>
}

export interface LanguageMeta {
  id: string
  runtime: string
  label: string
}

export interface SubmissionStatus {
  submissionId: number
  status: string
  verdictSummary?: string | null
  passedCount?: number | null
  totalCount?: number | null
  maxTimeMs?: number | null
  maxMemoryKb?: number | null
  systemError?: string | null
  cases?: Array<{
    index: number
    verdict: string
    timeMs?: number
    memoryKb?: number
    sample?: boolean
    message?: string | null
  }>
}

export interface SubmissionSummary {
  submissionId: number
  problemId?: number
  problemSlug?: string
  problemTitle?: string
  language: string
  status: string
  verdictSummary?: string | null
  createdAt?: string
}

export interface AiProviderStatus {
  openaiEnabled: boolean
  apiKeyConfigured: boolean
  baseUrl: string
  model: string
  registeredProviders: string[]
  preferredProvider: string
  usingTemplateFallback: boolean
  hint: string
}
