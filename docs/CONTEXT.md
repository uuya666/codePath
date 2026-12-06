# CodePath 开发上下文

> 供后续对话 / Agent 接续使用。产品边界以 [`docs/README.md`](./README.md) 为准；本文件只记录**实现进度与运行事实**，不新增产品需求。
>
> 更新日期：2026-12-05（提交记录删除 + 批量删除）

---

## 1. 当前阶段

**v0.1+ 可演示闭环。**

---

## 2. 运行事实

| 项 | 值 |
| --- | --- |
| 判题语言 | java / cpp / python / javascript / go / rust / csharp（Mono）/ kotlin |
| 语言白名单 | `JudgeLanguages.java` |
| 已移除（明确不做，勿恢复） | 比赛（表自 V19 删除）；微信 / uni-app / 小程序端 |
| 集训营迁移 | V81 表结构 / V82 AI 归属 / V83 业务场景官方营 / V84 guide_md TEXT / V85 可选物料包 / V86 plan_json |
| 官方营 | ERP / WMS / AI 客服 / 外卖 / CRM（五营均完整）；旧算法营 ARCHIVED；物料预览与 ZIP 同源自 `ProjectCampScaffoldService` |
| LiveKit | 已落地（默认关）；`dev-livekit.ps1` + `CODEPATH_LIVEKIT_*`；未启用回退本机信令 |

---

## 3. 本轮变更

- 提交记录删除：`DELETE /api/v1/submissions/{id}`（`JudgeService.deleteSubmission`）只删本人、判题中（PENDING/QUEUED/RUNNING）拒绝、连带删 `judge_result` 并摘空 `mistake.last_submission_id/last_code_hash`；`packages/api` 增 `deleteSubmission`；题目页历史行改 `button.hist-main` + 行尾垃圾桶（删除当前展开那条时清结果面板与 `?submissionId`），`/submissions` 卡片加「删除」；移动端换行规则从 `.hist li` 移到 `.hist-main` 避免按钮换行；`MvpApiTest.deleteOwnSubmissionRemovesRecord`（直接插 COMPLETED 行，不依赖异步判题）覆盖本人可删 / 他人 404 / 列表消失
- 提交记录批量删除：`POST /api/v1/submissions/batch-delete`（`JudgeService.deleteSubmissions`）body `{ids:[...]}`，去重后最多 100 条；只删本人，判题中（PENDING/QUEUED/RUNNING）跳过并在 `skipped` 回传（单条脏 id 不让整批回滚），同一事务里连带删 `judge_result`、摘空 `mistake` 指针；空 ids / 超上限返回 40000。`packages/api` 增 `deleteSubmissions`。新增共用组件 `components/judge/BatchBar.vue`（全选 + 已选计数 + 退出 + 删除选中），题目页与 `/submissions` 复用，进入批量态才渲染勾选框、判题中的勾选框禁用；`MvpApiTest.batchDeleteSkipsPendingAndForeign` 覆盖「删两条 / 跳过 pending 与他人 / 空 ids 拒绝」。配套改 `../codePath-workbuddy/pgshot.mjs`：`click` 支持选择器数组、新增 `scrollPad`，并把「先点击再滚动」的顺序修正（批量态是点出来的，先滚会滚不到）
- 落地桌面 `11.md`：模型列表与沙箱快切、本地导题、题提示/答案（V87）、社区审核脱敏、问题反馈（用户端+运营后台）、头像默认小人与自适应框
- 续做 `11.md`：V88 灌 6 道已发布演示题（含提示/答案/用例）；运营建题支持 hint/solution；插件「显示空白」「滚轮缩放」；`scripts/verify-sandbox.ps1` + ops-stack 说明
- 社区审核加固：`ContentModeration` 扩词表、去空白绕过、长词优先脱敏；反馈入库同步 mask；`ContentModerationTest`；README 变更记录补 `11.md` 收口
- 违规内容向量相似度拦截：原型库 + `HashTextEmbedding`/`n-gram` 双向量取 max，≥ `BLOCK_SIMILARITY_THRESHOLD`(0.58) 直接拒绝发布；关键词仍作第一道
- 短课扩容：`vue-component-basics` 2 章 2 节 → 8 章 18 节 80 块（`../codePath-workbuddy/data_vue_component.py` → Flyway V89）；复用 `vue-sfc-props` / `vue-reactivity-basics`
- 短课扩容：`typescript-frontend-basics` → 8 章 16 节 62 块（`../codePath-workbuddy/data_typescript_frontend.py` → Flyway V90）；复用 `ts-primitives-union` / `ts-props-typing`
- 短课扩容：AI 三门 `llm-prompt-basics` / `rag-agent-basics` / `llm-eval-safety` → 各 8 章 16 节（V91–V93）；数据源 `data_llm_prompt.py` / `data_rag_agent.py` / `data_llm_eval_safety.py`
- 短课扩容：面试宝典 `campus-interview-flow`（V94，45 块）/ `common-interview-questions`（V95，42 块）各 8 章 16 节；CONTEXT 4.2 短课表已全部 DONE
- 面试课按桌面《Java大厂面试专题_知识库.html》专题目录对齐（V96/V97）：流程课对「面试准备」；题库课按 集合→并发→JVM→Redis→MySQL→Spring/MyBatis→消息→微服务；正文为原创提纲，不搬课件原文
- 面试课加深（V98/V99）：`common-interview-questions` 8 章 24 节 64 块（CHM/volatile·AQS/类加载/持久化·锁/MVCC/MyBatis/死信等）；`campus-interview-flow` 8 章 24 节（自我介绍/项目子弹/谈薪/准备节奏/知识库对照）；数据源仍为 `data_common_interview_qa.py` / `data_campus_interview.py`
- 明确不做微信 / 比赛：从暂缓列表剔除；运行事实改为「已移除、勿恢复」（代码与前后端入口此前已删）
- 集训营实战物料升级：`ProjectCampScaffoldService` 按类别生成多文件工程（ERP 库存 / WMS 移库 / AI 客服 FAQ / 外卖状态机 / CRM 阶段 / 通用）；`GET …/assets/{id}/content` 预览、`GET …/assets/bundle?ids=` 打包 ZIP（自动领取 + docs/materials 原稿）；AI 营默认包改完整实战稿并精确匹配升级旧 TODO 稿；前端预览弹窗（`utils/markdown.ts`）+「打包下载 ZIP」；`CampAssetBundleTest`；无新迁移
- README 新增「项目生成实战交付流程（强制）」：所有项目生成（官方/AI/人工）按 方案→物料落营→预览→勾选→获取/打包→跑通 交付；新类别须先在 `ProjectCampScaffoldService` 注册领域；V85 改 H2 MODE=MySQL 兼容语法（BIGINT AUTO_INCREMENT），运行时幂等改先查后插；`MvpApiTest` 语言断言 3→8
- AI 生成项目优化：方案 `scaffold` 领域定义（白名单校验，非法回落类别模板）；V86 `plan_json` 存确认方案；物料/ZIP 按方案定制（`normalizeScaffold` / `fromPlan` / `scaffoldBrief`）；预览含物料摘要；前端调模型入口弹「token 消耗量大」确认框（AppIcon 新增 warning）；`CampCraftScaffoldTest`
- 简历优化：`utils/resumeCheck.ts` 体检评分（确定性、不调 AI）+ 编辑器「简历体检」面板；草稿 localStorage 自动保存/恢复（`codepath.resumeDraft.v1`）；README 增「简历体检规则」

- V83 项目集训营业务化：官方营改为 ERP / WMS / AI 客服 / 外卖 / CRM；阶段任务串联现有课程 + 演示题；AI 生成 category/focus 同步业务标签
- AI 生成项目：`PREVIEW`/`CREATE`/`REVISE`；缺信息澄清、冲突明示；预览含目录/模块/配置/初始文件/扩展点；确认用 `confirmedPlanJson` 落库
- 简历导入导出：`utils/resumeIo.ts` + `public/templates/resume-blue.html`；ResumeJdView 导入 TXT/MD/HTML、导出 TXT/MD/HTML；README「简历 · JD 模块规范」含目标 JSON / AI 约束 / 后续切片
- 简历按 README 优化：`ResumeCraftService` 回传 `missing`/`changeDetails`；模板降级补全；前端 `detectMissingFields`、`openResumePreview`、待补提示与逐条回退
- 全项目审查修复：简历编辑 `PUT`；集训营 hash 深链；无效 PROBLEM/LESSON 降级 GUIDE+warnings；hours 2–40；V84；题库进度筛选未登录忽略；AI 日志记真实 model；删废弃 `runAsync`/`nextAfterAnswer` 与死导出
- README 剩余首版：JD `GET/PUT` + 载入编辑；LessonView 阅读笔记；ProblemView `JudgeTabs`/MD 描述/失败自动入错题本；web+admin 404
- Kotlin 判题：`JudgeLanguages` / `run.sh` / Dockerfile（kotlinc）/ 前端 runnable；简历结构化抬头编辑 `extractResumeBasics`/`applyResumeBasics`
- 集训营可选物料包：V85 + `ProjectCampAssetService`；`GET/POST /camps/{slug}/assets`、download；官方营五包种子；AI 营 list/创建时补默认包；README「集训营可选物料包规范」
- 按 README 优化项目生成：Craft 硬约束提示词 + 行业/痛点/交付澄清；冲突双路径；预览摘要/假设/痛点/范围外/定级；营列表表单与提问模板
- 合并 `origin/feat/frontend`：课程扩容 / 图示 / IconPark / 判题多语言取并集；删除比赛；Flyway V34–V37 撞车已消解（内容脚本保留原号，集训营改挂 V81/V82，去掉误恢复比赛的脚本）
- 删除比赛：服务端 / 用户端 / 运营后台 / 提交 contestId；README 与 ops-stack 去掉比赛描述；表自 V19 起保持删除
- 判题语言：java / cpp / python / javascript / go / rust / csharp；`JudgeLanguages` 白名单；沙箱配额可配
- 主题弹窗分栏、动效、恢复默认；跟随系统明暗  
- 首页 Hero 浮卡改为「今日一句」  
- 学习站新增内容域 `AI`：提示词 / RAG·Agent / 评测与安全（V22–V23）  
- V23 再补 TypeScript、SQL·JPA、SSE、Git·CI、Mock 等课程，已发布课程约 22 门  
- 课程中心一次拉取全量（避免默认 12 条截断），侧栏计数 + 难度筛选；学习计划补空态/重试  
- 站内检索：课程直达首节、命中知识点；知识点页展示说明
- V24 给「Java 后端入门」的进阶要点章节补 4 节课时（JVM 内存 / GC 选型 / 线程池 / Spring 事务），并把该章 sort_order 由 2 修正为 3
- 课时页：问答/笔记收成标题行两个图标按钮（笔记本 / `two-triangles`）+ 居中弹窗；正文「阅读窗口」；左侧目录菜单面板
- 学习站界面移除等宽字体；README 字体规范 +「按键图标规范（IconPark）」+ `two-triangles` 问答图标
- V25–V33：Java 扩章、下拉框 `AppSelect`、7 门主流技术栈课程
- V34–V42：Python/MySQL/Node/JS/Linux 等课按 7 段式教程结构重写；短课补内容
- V43–V59：Python 8 章重组、FastAPI 新课、MySQL/Node 等大纲补全、FIGURE 图示、表格渲染修复
- V60–V80：Spring/SQL·JPA/Redis、部署运维四门、测试质量三门、接口与前端四门展开为完整课；V79 清空章节
- 现状：短课扩容已收口（Vue/TS/AI/面试 → V89–V99）；V100 清理无课时空章节；微信 / 比赛已移除且明确不做；LiveKit 已收口为可启用能力（默认关）
- LiveKit 语音面试收口：`scripts/dev-livekit.ps1`、ops-stack 专节、`LiveKitTokenServiceTest`、面试页 RTC 通道提示；未启用回退本机信令
- 项目规范：`docs/prompts/project-spec-prompt.md` 摘要写入 `docs/README.md`「项目定义与开发规范」；`docs/prompts/提示词文档.md` 作为提示词索引入口（原名 README.md）；仓库首页 `README.md` 为项目导览（2026-12-07 与主文档互换位置）；与「业务场景项目方案规范」（集训营 11 章）分工写清。`.cursor/` 属个人编辑器配置，已移出版本库（2026-12-06）
- 官方营完整化（按规范逐个）：**五营均已完成**——ERP 进销存；WMS 仓配；AI 客服；外卖完整系统；CRM（线索去重/分配/跟进/推进·丢单/漏斗）
- 明确不做微信 / 比赛：运行事实「已移除、勿恢复」（代码与入口此前已删）
- 合并 `origin/backed`（01ab058）到 `feat/frontend`：9 处冲突。课时页采用上游新版（笔记/问答拆成两个独立浮窗，`two-triangles` 图标，已含本分支的语言白名单与 `fromCamp`）；首页、练习页、图标库、README 与本文取上游；简历页以「AI 工坊浮窗」为准，重新包住上游新增的体检/导入导出/A4 预览内容。**迁移撞号**：上游删掉 V36/V37（恢复比赛 / 再次删比赛），并把集训营脚本编号为 V81~V86，本分支此前重命名出的 V83__restore_contest / V84__drop_contest_again 必须一并删除，否则 V83/V84 重复。
- 坑：`block_type` 勿写成语言名；`Migrate.java` 与 yml 均需 `placeholderReplacement(false)`；代码块 `language` 须在前端白名单内

---

## 4. 待做进度

### 4.1 桌面 `11.md`（已收口）

| # | 项 | 状态 | 说明 |
| --- | --- | --- | --- |
| 1–13 | 模型列表 / 沙箱导题 / 提示答案 / 社区审核 / 加题 / 插件 / Docker / 反馈 / 角色 / 头像等 | DONE | 含向量相似度拦截（关键词 + 原型库） |

### 4.2 学习站剩余短课扩容（已收口）

| 优先级 | 课程 slug | 现状 | 状态 |
| --- | --- | --- | --- |
| 1 | `vue-component-basics` | V89：8 章 18 节 80 块 | DONE |
| 2 | `typescript-frontend-basics` | V90：8 章 16 节 62 块 | DONE |
| 3 | `llm-prompt-basics` / `rag-agent-basics` / `llm-eval-safety` | V91–V93：各 8 章 16 节 | DONE |
| 4 | `campus-interview-flow` / `common-interview-questions` | V94–V97 扩容对齐；V98–V99 按知识库考点加深（各 24 节） | DONE |

### 4.3 收尾卫生（已收口）

| # | 项 | 状态 |
| --- | --- | --- |
| 1 | Flyway V100：删除无课时空章节（改章名遗留） | DONE |

### 4.4 LiveKit 语音面试（已收口）

| # | 项 | 状态 |
| --- | --- | --- |
| 1 | SFU Token / RoomService / 前端入房与降级 | DONE（原有） |
| 2 | `dev-livekit.ps1` + ops-stack 专节 | DONE |
| 3 | Token 单测 + 面试页 RTC 通道提示 | DONE |

### 4.5 官方营完整化（进行中）

| # | 营 | 状态 | 说明 |
| --- | --- | --- | --- |
| 1 | `erp-inventory-camp` | DONE | 商品+客户+流水+鉴权+分页；ZIP/预览同源 |
| 2 | `wms-fulfillment-camp` | DONE | 库位 Cache-Aside、移库流水、Mock 通知、鉴权 |
| 3 | `ai-customer-service-camp` | DONE | FAQ + 会话留痕 + 护栏 + SSE + 鉴权 |
| 4 | `food-delivery-camp` | DONE | 完整外卖：店铺/菜品/地址下单/支付幂等/骑手派单 |
| 5 | `crm-lead-camp` | DONE | 线索去重/分配/跟进/推进·丢单/漏斗/鉴权 |

**明确不做（已删代码，勿恢复）：** 微信 / uni-app / 小程序；比赛（contest）。  
**暂缓：无。**

README 标 **后续** 且未进本表的项（勿当 CONTEXT 待办）：对象存储大包版本化、简历多模板/证件照、语义检索增强、多面试官角色等。

**接续：官方五营完整化已收口；`../README.md`（导览）→ `README.md`（主文档）→ 本文件 → `ops-stack.md`。**
