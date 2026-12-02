# CodePath 开发上下文

> 供后续对话 / Agent 接续使用。产品边界以根目录 `README.md` 为准；本文件只记录**实现进度与运行事实**，不新增产品需求。
>
> 更新日期：2026-12-02（合并 origin/backed：集训营 / 判题语言 / 简历工坊落地）

---

## 1. 当前阶段

**v0.1+ 可演示闭环（跳过微信）。**

---

## 2. 运行事实

| 项 | 值 |
| --- | --- |
| 判题语言 | java / cpp / python / javascript / go / rust / csharp（Mono） |
| 语言白名单 | `JudgeLanguages.java` |
| 已移除 | 比赛（V37）；微信 / uni-app |
| 暂缓 | LiveKit 语音面试 |

---

## 3. 本轮变更

- 主题弹窗分栏、动效、恢复默认；跟随系统明暗  
- 首页 Hero 浮卡改为「今日一句」  
- 学习站新增内容域 `AI`：提示词 / RAG·Agent / 评测与安全（V22–V23）  
- V23 再补 TypeScript、SQL·JPA、SSE、Git·CI、Mock 等课程，已发布课程约 22 门  
- 课程中心一次拉取全量（避免默认 12 条截断），侧栏计数 + 难度筛选；学习计划补空态/重试  
- 站内检索：课程直达首节、命中知识点；知识点页展示说明
- V24 给「Java 后端入门」的进阶要点章节补 4 节课时（JVM 内存 / GC 选型 / 线程池 / Spring 事务），并把该章 sort_order 由 2 修正为 3
- 课时页：问答/笔记收成标题行两个图标按钮（笔记本 / 机器人）+ 居中弹窗；正文改为「阅读窗口」（面包屑、代码块着色），窗口表面色、边框、强调色全部取主题令牌，浅色/深色都跟随全局主题；左侧目录改为菜单面板（课程名作菜单标题、章节名作分组标签、课时为 42px 高整行菜单项、当前项深色圆角高亮）；标题区只保留两个功能入口，不再展示课程 slug / 内容版本号 / 复制链接
- 学习站界面移除等宽字体；README「七、界面与体验」新增字体规范
- README「七、界面与体验」新增「按键图标规范（IconPark）」：快捷键提示/操作说明里的按键图形参照 IconPark 线性轮廓（24 网格、圆角键帽、2px 圆头描边、单色 currentColor），只借轮廓语言、不引依赖与 CDN，落地走 `AppIcon.vue` 的 `IconName` + `PATHS`；键帽用 CSS 画（`--surface-soft` 底 + `--line` 细边 + 2px 下边模拟键程），字符禁用等宽字体与 emoji，符号按平台取（macOS `⌘` / Windows `Ctrl`），并列不用 `+` 连接。顺带把搜索按钮 `title` 里写死的 `⌘K` 改为按平台显示（`App.vue` 的 `searchHint`）。
- 课时页「目录内问答」图标换成 IconPark `two-triangles`（两个交叠三角形，视觉上是六角星）：48 网格路径 × 0.5 后进 `AppIcon.vue` 的 24 网格，沿用 `currentColor` + 1.8 描边、尺寸仍 16px（与笔记本按钮一致），`robot` 从图标表删除；未引入 `@icon-park/*` 依赖，也没有写死 `fill="#333"`（深色主题下会看不见）。问答弹窗标题前同步加 17px 同款图标（阅读笔记用 `notebook`），`h2` 改 flex 居中对齐、图标取 `--muted`。
- 合并 `origin/backed` 到 `feat/frontend`：四处冲突（`AppIcon.vue` / `LessonView.vue` / `README.md` / `tsconfig.tsbuildinfo`）。`AppIcon` 取并集（上游 13 个新图标 + `two-triangles`，去掉 `robot`）；`LessonView` 整体采用上游的浮窗重构（`cp-window` 可拖拽缩放、气泡对话、底部输入条），只把标题图标换成 `two-triangles`，并保留上游没有的 `diagramSvg` import；README 变更记录取并集、上游「移除小程序」行归回 11-30 组。`vue-tsc -b --force` 与 `vite build` 均通过，合并提交与后端重新打包待用户确认。
- 合并 `origin/backed` 到 `feat/frontend`（2026-12-02）：9 处冲突。`LessonView` 以本分支为准（笔记 + 问答双面板），补回上游「返回集训营」面包屑与 `fromCamp`；`HomeView` 手工合并出「项目集训营」区块并保留本分支的课程错误/空态；`ResumeJdView` 保留上游「AI 简历工坊」，沿用 `panel--solid` 与 `#resume-form`/`#jd-form` 锚点；`AppIcon` 取并集。**迁移撞号**：上游 V34~V37（project_camp / camp_ai_owner / restore_contest / drop_contest_again）与本分支内容迁移同号，顺延为 V81~V84，本地库已应用到 v84。
- V25 修复种子代码块里字面量 `\n` 未换行的问题  
- V26 按 Java 教程大纲给「Java 后端入门」补「Java 入门」（4 节）与「Java 语言核心」（13 节）两章，共 17 课时、68 个内容块；原三章后移，原「环境与语言基础」更名「工程与面向对象」
- V27–V32 按进阶大纲再补 5 章 37 节：「Java 面向对象」(11)、「Java 常用类库」(6)、「Java 集合与泛型」(8)、「Java IO、网络与并发」(7)、「Java 新特性与数据库」(4)，以及「Java 语言核心」末尾的「异常处理」；共 149 个内容块、8 个新知识点。课程现为 10 章 62 节，原三章后移到 8–10
- 全站下拉框统一（web）：新增 `components/AppSelect.vue`（button 触发器 + teleport 到 body 的 listbox 弹层），替换全部 6 处原生 `<select>`——原生弹层由系统渲染，圆角/间距/选中条不可控。触发器沿用 36px（窄屏 38px）/ `--radius-sm` / `--surface-input`，四态走令牌；弹层 10px 圆角 + `--panel` 底 + 浮起阴影 + 32px 选项，选中项品牌色 + check；支持 ↑↓/Home/End/Enter/Esc/Tab、点击外部关闭、滚动跟随、下方不足翻转到上方。主样式表移除原生 `.select` 自绘箭头块；工具栏宽度规则改挂 `.diff-select` / `.lang`（fragment 根节点不继承 attrs，组件必须单根）。
- V33 补 7 门主流技术栈课程（均 3 章 6 节 18 个内容块，共 42 节 126 块）：`python-basics`、`python-data-automation`（pandas）、`mysql-database-basics`、`mysql-index-tuning`、`nodejs-server-basics`、`javascript-core`、`linux-command-line`；已发布课程 22 → 29 门；课时页 `highlightCode` 补 Python 关键字与 `#` 注释；图标已登记 `utils/courseIcons.ts`。
- V52 把 MySQL 课程按主流教程目录补全为 8 章 36 节：运行与连接(2)、库与表结构(7)、数据增删改查(5)、查询进阶(7)、函数与运算符(2)、事务与索引(2)、表维护与数据搬运(7)、安全与工具(4)；新增 30 节 90 个内容块，原 3 章改名为「数据增删改查 / 查询进阶 / 安全与工具」，原 6 节课时保留 id 与 slug 只改挂章节；课时页 `highlightCode` 补 SQL `--` 注释与 MySQL 关键字词表。
- V53 把 Node.js 课程按主流教程目录补全为 8 章 38 节：上手与工具(6)、运行机制与异步(7)、模块与内置对象(7)、流与文件(3)、Web 服务与路由(5)、Express 与 API(3)、包管理与工程化(3)、进程、打包与数据(4)；新增 32 节 96 个内容块，原 3 章改名复用、原 6 节课时保留 id 与 slug 只改挂章节；JXcore 一节改写为 SEA / pkg / 容器的现代替代。
- V58 给 15 节抽象概念课插了 SVG 图示：新增 `block_type = FIGURE`（`body_md` 存 key、`title` 存图注），SVG 落在 `apps/web/src/assets/diagrams/`，由 `utils/lessonDiagrams.ts` 内联进 DOM（只有内联才能吃到 `--dg-*` 主题变量），样式在 `main.css` 的 `.prose .dg-fig`，窄屏横向滚动。生成器在 `.workbuddy/dg/`（`python build.py` 出资源 + 预览 + 迁移）。
- V59 修数据：3 张表格的换行被写成字面量反斜杠 n（整表退化成一段文本）；同时修 `simpleTable()` 丢表格后说明文字的缺陷（影响 46 节课时）。
- V54–V57 把剩余 4 门课程按教程目录补全，均为 8 章：JavaScript 语言核心（31 节：语言基础 5 / 函数与作用域 4 / 对象与原型 5 / 数组与迭代 4 / 字符串与正则 3 / 异步编程 4 / 模块与运行时 3 / 浏览器与接口 3）、Linux 与命令行实战（29 节：入门与 Shell 3 / 文件与权限 5 / 文本处理 3 / 进程与服务 4 / 磁盘与归档 3 / 网络与远程 4 / 用户与环境 3 / 排障与自动化 4）、MySQL 索引与慢查询优化（29 节：索引原理 4 / 索引设计 4 / 执行计划 4 / 查询改写 4 / 锁与并发 4 / 慢查询治理 4 / 表结构与大表 3 / 参数与实战 2）、Python 数据处理与自动化（30 节：文件与路径 4 / 网络与接口 4 / pandas 基础 5 / 数据处理进阶 4 / 自动化脚本 4 / 报表与图表 3 / 办公与系统自动化 3 / 工程化 3）。共新增 95 节 285 块，原 18 节课时保留 id 与 slug。
- 坑：`block_type` 写成了 `SQL`（把语言当类型），前端只认 CODE/TABLE/PARAGRAPH/TIP，整块静默不渲染；生成脚本里统一用 `CODE` 常量，并已用 `flyway repair` 修正校验和。

- V64–V68 把「部署与运维」四门导学短课展开为完整课程（各 8 章 20 节，共 80 节 402 块）：Docker 部署实战、Git 协作与 CI 流水线、可观测性入门、消息队列入门。原 7 节课时保留 id/slug 只改挂章节；四门课 `summary` 统一成「8 章 20 节：……」。
- 新增两张图示：`observability-pillars`（日志/指标/链路三视角 + traceId 关联 + 下钻顺序）、`mq-delivery-lifecycle`（投递 → 重试 → 死信 → 重放 + 三种投递语义）。
- 口径对齐（重要）：`Migrate.java` 漏了 `.placeholderReplacement(false)`，与 `application.yml` 不一致，导致带 `${{ }}` / `${TAG:-latest}` 的课程正文过不了本地迁移。两边现已一致，`gen_course.py` 的 `${` 预检降级为提示。
- 坑：代码块 `language` 写了前端白名单外的值（`markdown` / `text` / `promql`）不报错，只是静默退化成无高亮——生成后要按白名单过一遍。
- 剩余 14 门导学短课：http-rest、frontend-web、junit、campus-interview、common-interview、vue-component、api-auth、integration-e2e、typescript-frontend、sse-stream、test-doubles，以及三门 LLM 课（提示词 5 节 / RAG·Agent 5 节 / 评测安全 4 节）。

- V70–V72 把「测试与质量」三门导学短课展开为完整课程（各 8 章 20 节 100 块，共 60 节 300 块）：单元测试入门、测试替身与 Mock、集成与端到端测试。原 6 节课时保留 id/slug 只改挂章节；三门 `summary` 统一成「8 章 20 节：……」。
- 新增图示 `test-layers-cost`（四层测试的数量 / 耗时 / 各自擅长抓什么，柱状图；配文点明「能在下层发现的 bug 不要留到上层」）。
- 认知补充：`TABLE` 块允许在表格后空一行附说明文字，`simpleTable()` 会渲染成 `.tbl-note` 段落（V59 修的就是这个能力）。写规范时已补进 README；审计脚本要把这类行按白名单放行，否则会误报「列数不一致」。
- 剩余 11 门导学短课：http-rest、frontend-web、campus-interview、common-interview、vue-component、api-auth、typescript-frontend、sse-stream，以及三门 LLM 课（提示词 5 节 / RAG·Agent 5 节 / 评测安全 4 节）。

- V75–V80 把「接口与前端」四门导学短课按一条线展开（各 8 章 20 节，共 80 节 403 块）：HTTP 与 REST 基础（方法与状态码语义 → 头部与连接 → 资源与幂等 → 契约与分页 → 错误与 4xx/5xx → 缓存与 CORS → curl 与链路 ID → OpenAPI 比对 → 超时退避与网关）、接口鉴权与联调（威胁模型 → 会话/令牌 → JWT 三段 → OAuth2 与 PKCE → OIDC → Cookie 与集群会话 → RBAC/ABAC → 轮换与吊销 → 401/403 排障 → 上线清单）、SSE 流式接口（流式取舍 → 事件格式与续传 → 心跳 → SseEmitter/Flux → 背压 → EventSource/fetch → 流式 UI → LLM token 与取消 → 网关缓冲 → 容量与清单）、前端页面基础（三层职责 → 渲染流水线 → DOM 与事件 → 语义与表单 → 可访问性 → 盒模型与 Flex/Grid → fetch → SPA 状态与组件 → 路由 → 构建与类型 → 性能与加载态 → 代理与部署）。
- 原 8 节课时（`http-methods-status` / `rest-error-contract` / `bearer-token-basics` / `api-debug-checklist` / `sse-event-format` / `sse-reconnect` / `html-css-js-overview` / `spa-state-overview`）保留 id 与 slug，只改挂章节；原 6 章改名复用。
- 新增四张图示（一门前端一张）：`http-idempotency`（同一方法矩阵看「重试 3 次」的最终状态 + Idempotency-Key 抢锁分支）、`jwt-structure`（三段明文/签名 + 服务端四步校验）、`sse-connection-lifecycle`（发起→已连接→断线→重连→续传的五态 + 游标语义）、`browser-render-pipeline`（HTML/CSS/JS → DOM+CSSOM → 渲染树 → 布局/绘制/合成，附「改哪个属性触发哪一步」）。
- 坑：V11 建的旧章节标题是「实践清单」，不是「实战清单」，`renames` 按标题改名没命中，两门课各留下一个没有课时的空章节（sort_order 与新课重号）。补 V79 统一删除空章节（幂等：`DELETE FROM chapter WHERE NOT EXISTS (SELECT 1 FROM lesson ...)`）。
- 现状：30 门课 / 199 章 / 623 节 / 2879 块，其中 23 门为 20 节以上的完整课；剩余 7 门导学短课：campus-interview-flow(2)、common-interview-questions(3)、vue-component-basics(2)、typescript-frontend-basics(2)，以及三门 LLM 课（提示词 5 / RAG·Agent 5 / 评测安全 4）。

---

## 4. 建议下一步

1. Kotlin 等语言或运营侧配额面板  
2. 勿主动做微信 / LiveKit / 比赛  

**接续：`README.md` → 本文件 → `docs/ops-stack.md`。**
