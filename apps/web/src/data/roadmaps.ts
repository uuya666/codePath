/**
 * /path「学习路线总览」的静态内容（纯展示数据，不进库）。
 *
 * 三条约定：
 * ① `id` 必须与后端 `learning_path.id` 一一对应（1..5），「确认这条路线」提交的就是它；
 * ② `slug` 同时是 hash 白名单（`#python` / `#python-3-10`），一旦对外分享就不能再改；
 * ③ `targetRole` 是**单值**，直接作为确认区输入框的默认值（会被原样 POST 回去）；
 *    带斜杠的复合串只用于 hero 下方 meta 的展示（`roles`），不要混用。
 *
 * 章节标题与后端 V101 迁移里的 description 对得上，改标题时两边一起看。
 */

export type RmChapter = {
  /** '1.1' … '5.5'，点号是分隔符；DOM id / hash 里换成横线（1.1 → 1-1） */
  no: string
  title: string
  /** 2~3 条，写「学什么 / 用什么 / 做到什么」，单条 ≤ 26 字（超了整行会折成两行） */
  points: string[]
  /** 仅在能对上站内课程时填；当前留空 → 「去学习」统一走 /learn */
  courseSlug?: string
}

export type Roadmap = {
  id: 1 | 2 | 3 | 4 | 5
  slug: string
  /** 中文序数，目录组头用「一、」 */
  ordinal: string
  name: string
  /** 一句话定位，30~40 字，列表里最多两行 */
  tagline: string
  /** kicker 后半，≤ 6 字，如「全栈方向」 */
  direction: string
  /** 确认区输入框默认值：单值，不要带斜杠 */
  targetRole: string
  /** meta「目标岗位」展示值：可以是复合串 */
  roles: string
  weeks: number
  /** meta「难度」，如「入门 → 进阶」 */
  level: string
  chapters: RmChapter[]
}

export const ROADMAPS: Roadmap[] = [
  {
    id: 1,
    slug: 'java',
    ordinal: '一',
    name: 'Java 全栈学习路线',
    tagline: '从装 JDK 到上线微服务，八段按「跑起来、讲清楚、扛住量」推进，每段留一个可交付项目。',
    direction: '全栈方向',
    targetRole: 'Java 后端工程师',
    roles: 'Java 后端 / 全栈工程师',
    weeks: 20,
    level: '入门 → 进阶',
    chapters: [
      {
        no: '1.1',
        title: '开发环境与工具',
        points: [
          '装 JDK 21，用 SDKMAN 管多版本切换',
          'IDEA 常用插件、条件断点与远程调试',
          'Maven 依赖仲裁、多模块拆分与私服发布',
        ],
      },
      {
        no: '1.2',
        title: 'Java 基础',
        points: [
          '集合与泛型：HashMap 扩容与并发修改的坑',
          '异常体系与资源关闭：避免句柄泄漏',
          'IO / NIO、反射与注解：框架读代码的方式',
        ],
      },
      {
        no: '1.3',
        title: 'Java Web 与数据库',
        points: [
          'HTTP 语义、Servlet 生命周期与过滤器链',
          'JDBC 连接池与事务边界，别让注解失效',
          'MySQL 索引、执行计划与慢查询定位',
        ],
      },
      {
        no: '1.4',
        title: '主流框架学习',
        points: [
          'IoC 与 AOP：Bean 生命周期与代理机制',
          '自动配置原理，会写一个自定义 starter',
          'MyBatis 映射、动态 SQL 与分页插件',
        ],
      },
      {
        no: '1.5',
        title: '前后端分离与微服务',
        points: [
          'RESTful 接口设计、统一响应与跨域处理',
          'JWT 鉴权、网关路由与限流降级',
          'Nacos 注册配置、OpenFeign 与熔断降级',
        ],
      },
      {
        no: '1.6',
        title: '项目实战',
        points: [
          '从需求到上线：拆表、写接口、接前端',
          '用 Docker 打包，配 Nginx 反代与日志',
          '压测与调优：定位慢接口，加缓存与索引',
        ],
      },
      {
        no: '1.7',
        title: 'Java 高阶学习（架构方向）',
        points: [
          'JVM 内存模型、GC 日志与线上问题排查',
          '并发编程：线程池参数、锁与 AQS 原理',
          '缓存、消息队列与分库分表的分层设计',
        ],
      },
      {
        no: '1.8',
        title: 'Java 学习目录参考',
        points: [
          '按「基础 → 框架 → 分布式 → 源码」重排书单',
          '用一份 checklist 对照自己的知识缺口',
          '每学完一块写一篇复盘，沉淀成面试素材',
        ],
      },
    ],
  },
  {
    id: 2,
    slug: 'frontend',
    ordinal: '二',
    name: '前端学习路线',
    tagline: '三件套打底，再补框架、UI 库与工程化工具，最后用小程序把同一套接口搬到端上。',
    direction: '前端方向',
    targetRole: '前端工程师',
    roles: '前端 / 小程序开发',
    weeks: 16,
    level: '入门 → 进阶',
    chapters: [
      {
        no: '2.1',
        title: '前端三件套',
        points: [
          'HTML 语义化结构、表单与可访问性基础',
          'CSS 盒模型、Flex / Grid 与响应式断点',
          'JavaScript 闭包、原型链与事件循环',
        ],
      },
      {
        no: '2.2',
        title: '前端框架',
        points: [
          'Vue 3 组合式 API、响应式原理与 ref',
          '组件通信、路由与 Pinia 状态管理',
          'React 组件模型、Hooks 与服务端渲染',
        ],
      },
      {
        no: '2.3',
        title: 'Web UI 框架',
        points: [
          'Element Plus 表单校验与表格分页',
          'Tailwind 原子类与设计令牌统一配色',
          '按设计稿还原：栅格、字号阶梯与间距尺',
        ],
      },
      {
        no: '2.4',
        title: '开发工具',
        points: [
          'Vite 构建、环境变量与本地代理配置',
          'Git 分支策略、Code Review 与提交规范',
          'ESLint 规则与 TypeScript 类型检查',
        ],
      },
      {
        no: '2.5',
        title: '小程序 UI 组件库',
        points: [
          '小程序页面结构、生命周期与分包加载',
          'Vant Weapp / TDesign 按需引入',
          'H5 与小程序共用一套数据接口与登录态',
        ],
      },
    ],
  },
  {
    id: 3,
    slug: 'python',
    ordinal: '三',
    name: 'Python 全栈学习路线',
    tagline: '语法、并发与算法打底，走到 Web 框架、数据分析与采集，最后用一套架构把项目撑起来。',
    direction: '全栈方向',
    targetRole: 'Python 后端工程师',
    roles: 'Python 后端 / 数据开发',
    weeks: 20,
    level: '入门 → 进阶',
    chapters: [
      {
        no: '3.1',
        title: '开发环境',
        points: [
          '装 Python 3.12，用 pyenv 管多版本',
          'venv / conda 隔离环境并锁定依赖版本',
          'VS Code 调试配置、格式化与类型检查',
        ],
      },
      {
        no: '3.2',
        title: 'Python 基础语法',
        points: [
          '数据类型、切片与字符串常用操作',
          '函数参数、装饰器与上下文管理器',
          '异常处理与模块、包的组织方式',
        ],
      },
      {
        no: '3.3',
        title: '面向对象与并发编程',
        points: [
          '类、继承与魔术方法：写可复用的模型',
          '多线程 / 多进程与 GIL 的真实边界',
          'asyncio 协程、事件循环与并发抓取',
        ],
      },
      {
        no: '3.4',
        title: '数据结构与算法',
        points: [
          '线性表、哈希表与树的 Python 实现',
          '排序、二分与双指针的常见题型',
          '复杂度分析：把嵌套循环压成一次遍历',
        ],
      },
      {
        no: '3.5',
        title: '前端基础（Python 全栈方向）',
        points: [
          'HTML / CSS / JS 够用就好的最小集合',
          '用 Jinja2 模板渲染后端页面',
          '对接 REST 接口，处理跨域与登录态',
        ],
      },
      {
        no: '3.6',
        title: '数据库与 ORM',
        points: [
          'MySQL 建表规范、索引与慢查询分析',
          'SQLAlchemy 模型、关系与事务边界',
          'Alembic 迁移与 Redis 缓存读写',
        ],
      },
      {
        no: '3.7',
        title: 'Web 框架',
        points: [
          'Django 路由、视图、中间件与 Admin',
          'FastAPI 依赖注入与请求体校验',
          '接口鉴权、限流与统一异常处理',
        ],
      },
      {
        no: '3.8',
        title: '数据分析与可视化',
        points: [
          'pandas 读写、清洗与分组聚合',
          'matplotlib / pyecharts 画图表',
          '在 Jupyter 里做一份可复现的分析报告',
        ],
      },
      {
        no: '3.9',
        title: '爬虫与数据采集',
        points: [
          'requests / httpx 会话、重试与代理池',
          '解析 HTML、翻页并按主键去重入库',
          'Scrapy 工程化拆分与定时调度部署',
        ],
      },
      {
        no: '3.10',
        title: '架构设计与优化',
        points: [
          '分层拆分：接口层、服务层与任务队列',
          'Celery 异步任务与定时调度',
          '压测找瓶颈，加缓存与读写分离',
        ],
      },
      {
        no: '3.11',
        title: '项目实战',
        points: [
          '从零做一个带后台的数据平台',
          'Docker 编排部署，配日志与监控',
          '写清接口文档与部署手册再交付',
        ],
      },
    ],
  },
  {
    id: 4,
    slug: 'python-reverse',
    ordinal: '四',
    name: 'Python 爬虫与逆向学习路线',
    tagline: '先会抓、再会拆：从抓包定位接口到加解密、验证码、补环境，最后落到多端逆向。',
    direction: '爬虫方向',
    targetRole: '爬虫工程师',
    roles: '爬虫 / 逆向工程师',
    weeks: 12,
    level: '进阶 → 高阶',
    chapters: [
      {
        no: '4.1',
        title: '基础与工具',
        points: [
          'requests / httpx 会话保持与接口定位',
          'DevTools 断点与 Network 过滤',
          'Charles / mitmproxy 抓包改包',
        ],
      },
      {
        no: '4.2',
        title: '加解密算法',
        points: [
          'MD5 / SHA / HMAC 的识别与复现',
          'AES / DES 在 JS 里的调用位置',
          '用 Python 对齐前端加密结果做校验',
        ],
      },
      {
        no: '4.3',
        title: '验证码与风控',
        points: [
          '滑块、点选与图形验证码的识别流程',
          '设备指纹、UA 与请求头校验的识别',
          '风控触发后的重试节奏与代理轮换',
        ],
      },
      {
        no: '4.4',
        title: '补环境',
        points: [
          '看懂 window / navigator 的取用',
          '用 Node 补齐 DOM、Canvas 等缺失对象',
          '把加密函数抽成独立模块并回归验证',
        ],
      },
      {
        no: '4.5',
        title: '多端逆向',
        points: [
          'App 抓包、证书校验与 hook 入口定位',
          '小程序包解压、代码还原与接口还原',
          '把逆向结果封装成稳定的采集服务',
        ],
      },
    ],
  },
  {
    id: 5,
    slug: 'ai',
    ordinal: '五',
    name: '大模型与 AI 智能体学习路线',
    tagline: '从会用模型到会搭智能体：编程模型、工具链、提示词模板与 Agent 技术栈按序推进。',
    direction: 'AI 方向',
    targetRole: 'AI 应用开发工程师',
    roles: 'AI 应用 / 智能体开发',
    weeks: 10,
    level: '入门 → 实战',
    chapters: [
      {
        no: '5.1',
        title: 'AI 编程模型',
        points: [
          '主流模型的上下文、费用与选型对比',
          '提示词结构：角色、约束、示例与输出格式',
          '用结构化输出把模型接进业务代码',
        ],
      },
      {
        no: '5.2',
        title: 'AI 编程工具',
        points: [
          'Cursor / Copilot 的补全与多文件改写',
          '命令行代理的工作方式与权限边界',
          '用 MCP 把本地工具与数据接给模型',
        ],
      },
      {
        no: '5.3',
        title: 'AI 原型设计提示词',
        points: [
          '一句话描述需求，产出可点的页面原型',
          '把品牌色、字号与间距写进提示词约束',
          '让模型自检：布局、层级与可访问性',
        ],
      },
      {
        no: '5.4',
        title: '完整项目开发提示词模板',
        points: [
          '需求 → 数据模型 → 接口 → 页面的分步模板',
          '让模型按约定输出代码与目录结构',
          '带上下文增量迭代，而不是整段重写',
        ],
      },
      {
        no: '5.5',
        title: 'AI 智能体技术栈',
        points: [
          'Agent 循环：规划、调用工具、回填结果',
          'RAG 检索、向量库与知识切片策略',
          '多智能体编排、评测与线上监控',
        ],
      },
    ],
  },
]

const BY_ID = new Map<number, Roadmap>(ROADMAPS.map((r) => [r.id, r]))
const BY_SLUG = new Map<string, Roadmap>(ROADMAPS.map((r) => [r.slug, r]))

export function roadmapById(id: number): Roadmap | undefined {
  return BY_ID.get(id)
}

export function roadmapBySlug(slug: string): Roadmap | undefined {
  return BY_SLUG.get(slug)
}

/** 34：页面副标题与「路线 01 / 05」里的总数都取这个值，不写死 */
export const TOTAL_CHAPTERS = ROADMAPS.reduce((n, r) => n + r.chapters.length, 0)

/** '3.10' → '3-10'，用于 DOM id（ch-3-10 / nav-3-10）与 hash（#python-3-10） */
export function chapterKey(no: string): string {
  return no.replace(/\./g, '-')
}
