# CodePath 开发上下文

> 供后续对话 / Agent 接续使用。产品边界以根目录 `README.md` 为准；本文件只记录**实现进度与运行事实**，不新增产品需求。
>
> 更新日期：2026-12-02（合并 origin/backed：集训营物料与脚手架、简历体检与导入导出、Kotlin 判题）

---

## 1. 当前阶段

**v0.1+ 可演示闭环（跳过微信）。**

---

## 2. 运行事实

| 项 | 值 |
| --- | --- |
| 判题语言 | java / cpp / python / javascript / go / rust / csharp（Mono）/ kotlin |
| 语言白名单 | `JudgeLanguages.java` |
| 已移除 | 比赛（自 V19 起）；微信 / uni-app |
| 集训营迁移 | V81 表结构 / V82 AI 归属 / V83 业务场景官方营 / V84 guide_md TEXT / V85 可选物料包 / V86 plan_json |
| 官方营 | ERP / WMS / AI 客服 / 外卖 / CRM（旧算法营已 ARCHIVED）；营详情物料可在线预览、勾选获取、单包下载或组合打包可运行脚手架 ZIP |
| 暂缓 | LiveKit 语音面试 |

---

## 3. 本轮变更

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
- 现状：约 30 门课 / 199 章 / 623 节 / 2879 块；剩余短课主要是校招/社招面试与 Vue/TS/LLM 三门
- 合并 `origin/backed`（01ab058）到 `feat/frontend`：9 处冲突。课时页采用上游新版（笔记/问答拆成两个独立浮窗，`two-triangles` 图标，已含本分支的语言白名单与 `fromCamp`）；首页、练习页、图标库、README 与本文取上游；简历页以「AI 工坊浮窗」为准，重新包住上游新增的体检/导入导出/A4 预览内容。**迁移撞号**：上游删掉 V36/V37（恢复比赛 / 再次删比赛），并把集训营脚本编号为 V81~V86，本分支此前重命名出的 V83__restore_contest / V84__drop_contest_again 必须一并删除，否则 V83/V84 重复。
- 坑：`block_type` 勿写成语言名；`Migrate.java` 与 yml 均需 `placeholderReplacement(false)`；代码块 `language` 须在前端白名单内

---

## 4. 建议下一步

1. Kotlin 等语言或运营侧配额面板  
2. 勿主动做微信 / LiveKit / 比赛  

**接续：`README.md` → 本文件 → `docs/ops-stack.md`。**
