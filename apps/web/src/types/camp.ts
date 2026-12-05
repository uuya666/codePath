/**
 * 项目集训营（Project Camp）接口类型定义。
 *
 * 与后端 `ProjectCampService` / `ProjectCampAssetService` 的内部视图模型一一对应，
 * 用于替换视图中的 `any`，让字段增删在编译期暴露。
 */

/** 任务类型：编程题 / 课程章节 / 纯说明。 */
export type CampTaskType = 'PROBLEM' | 'LESSON' | 'GUIDE'

/** 难度：与后端 normalizeDifficulty 的归一化结果一致。 */
export type CampDifficulty = 'EASY' | 'MEDIUM' | 'HARD'

/** 营来源：SEED 为运营种子官方营，AI 为用户生成的个人营。 */
export type CampSource = 'SEED' | 'AI'

/** 物料种类。 */
export type CampAssetKind = 'API_DOC' | 'FRAMEWORK' | 'FRONTEND' | 'BACKEND' | 'DATABASE'

/** 营列表项。 */
export interface CampSummary {
  id: number
  slug: string
  title: string
  summary: string
  difficulty: CampDifficulty | string
  category: string
  estimatedHours: number
  sortOrder: number
  ownerUserId: number | null
  source: CampSource | string
  templateResult: boolean
  /** 是否为当前用户自己创建的营 */
  mine: boolean
  taskTotal: number
  taskDone: number
  problemTotal: number
  problemDone: number
  progressPercent: number
  started: boolean
}

/** 营内任务。 */
export interface CampTask {
  id: number
  stageId: number
  title: string
  taskType: CampTaskType | string
  problemSlug: string | null
  problemId: number | null
  problemTitle: string | null
  problemDifficulty: string | null
  /** 题目是否仍处于上架状态；false 时前端展示「题目不可用」 */
  problemAvailable: boolean
  courseSlug: string | null
  lessonSlug: string | null
  /** 任务说明，可能为完整 Markdown 方案 */
  guideMd: string | null
  required: boolean
  sortOrder: number
  href: string | null
  done: boolean
}

/** 营内阶段。 */
export interface CampStage {
  id: number
  title: string
  summary: string | null
  sortOrder: number
  tasks: CampTask[]
}

/** 营详情。 */
export interface CampDetail extends Omit<CampSummary, 'sortOrder'> {
  sortOrder: number
  stages: CampStage[]
  /** 仅创建响应携带：无效题目/课时被降级为说明任务的说明 */
  warnings?: string[]
}

/** 物料列表项。 */
export interface CampAsset {
  id: number
  code: string
  kind: CampAssetKind | string
  title: string
  summary: string | null
  filename: string
  sortOrder: number
  /** 正文由生成器产出的版本号；低于后端当前版本表示待升级 */
  generatorVersion: number
  /** 人工加锁：刷新时跳过，避免覆盖人工内容 */
  manualLocked: boolean
  claimed: boolean
}

/** 物料正文（在线预览 / 下载）。 */
export interface CampAssetContent extends Omit<CampAsset, 'sortOrder'> {
  contentMd: string | null
}

/** 列表分页结果（仅在请求带 page/size 参数时返回）。 */
export interface CampPage {
  items: CampSummary[]
  total: number
  page: number
  size: number
}
