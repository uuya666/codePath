# CodePath · 码路 · 项目导览

CodePath · 码路 —— 面向求职的编程训练平台：课程 → 练习 → 判题 → 错题复盘 → AI 面试，一条链路走完。

后端是**模块化单体**（Spring Boot 3.3.5 / Java 17，9 个 Maven 模块，唯一启动入口 `codepath-api`），前端是 pnpm workspace 里的 **Vue 3 双应用**（用户端 5173、运营后台 5174），数据落 H2 文件库并用 Flyway 管 104 个迁移。

产品定位、功能边界、迭代路线见 [`docs/README.md`](docs/README.md)（项目主文档）；本文件只解决「怎么跑、东西在哪、改之前该知道什么」。

---

## 一、5 分钟跑起来

前置：**JDK 17+**（`JAVA_HOME` 必须指向 17，不能用 PATH 上的 Java 8）、**Maven 3.9+**、**Node 18+**、**pnpm 9+**。

```powershell
.\scripts\dev-api.ps1     # ① 后端：mvn package + 启动 jar    → http://localhost:8080
.\scripts\dev-web.ps1     # ② 用户端：pnpm install + vite     → http://localhost:5173
.\scripts\dev-admin.ps1   # ③ 运营后台：vite --port 5174       → http://localhost:5174
```

三个终端各自独立，顺序不严格（前端只是代理 `/api` 到 8080）。首次启动会自动建 `./data/codepath.mv.db` 并跑完全部迁移，之后启动只跑增量。

- 演示账号：`admin / admin123`（ADMIN，迁移 `V2` 与 `DemoUserInitializer` 两处种子）。**这是公开的演示口令，上线前必须改。**
- 重置数据：停掉 API，删 `./data/` 目录，重启即回到初始种子。
- 8080 根路径是引导页，一屏列出健康检查、接口文档、两个前端地址。

### 跑起来长这样

| 用户端首页（深色，登录态） | 全部课程（浅色） |
| --- | --- |
| ![用户端首页](docs/images/web-home-dark.jpg) | ![全部课程](docs/images/web-learn-light.png) |

| 运营看板 | 问题反馈处理台 |
| --- | --- |
| ![运营看板](docs/images/admin-dashboard.png) | ![问题反馈](docs/images/admin-feedback.png) |

> 截图取自本机 dev 环境：首页为登录态（1358×869，顶栏带用户区与「退出」），其余三张 1440×900、`dpr=1`。用户端深浅两套主题、后台默认浅色（左下可切深色）；数据是迁移种子 + 3 条演示反馈，与 `docs/images/` 一起入库。

---

## 二、模块分工

| 模块 | 职责 | 主要入口 |
| --- | --- | --- |
| `codepath-api` | 唯一可启动应用：21 个 REST 控制器、安全配置、Flyway 迁移与种子 | `com.codepath.api.controller`、`config/SecurityConfig` |
| `codepath-common` | 统一响应信封、错误码、全局异常、内容审核 | `common/api`、`common/error`、`common/moderation` |
| `codepath-user` | 注册登录、JWT 签发校验、用户资料 | `user/api` |
| `codepath-content` | 课程 / 章节 / 课时 / 内容块、学习路线、项目营 | `content/api`、`ProjectCampScaffoldService` |
| `codepath-judge` | 判题执行、沙箱（docker / local / mock）、提交记录、队列派发 | `judge/api`、`QueuedJudgeDispatcher`、`DockerSandboxProbe` |
| `codepath-judge-worker` | 独立判题 worker 进程（消费队列，可选部署） | `com.codepath.worker` |
| `codepath-ai` | AI 教练、简历 / JD 分析、语音面试（LiveKit）、RAG 问答、向量嵌入 | `ai/application` |
| `codepath-community` | 课程讨论、问题反馈 | `community/application`（`FeedbackService`） |
| `codepath-admin` | 运营后台业务：内容发布、用户管理、审计、系统状态 | `admin/application` |

前端：

| 路径 | 端口 | 说明 |
| --- | --- | --- |
| `apps/web` | 5173 | 用户端。Vue 3 + Pinia + vue-router + Monaco 编辑器 + ECharts + LiveKit client |
| `apps/admin` | 5174 | 运营后台。独立应用，登录态存 `cp_admin_token` / `cp_admin_role`，`beforeEach` 校验角色 |
| `packages/api` | — | 前端 API SDK（`client.ts` / `types.ts`），两端共用 |
| `packages/ui` | — | 跨应用组件，目前只有 `StatusTag`；`AppSelect` / `AppIcon` 这类主站组件仍在 `apps/web/src/components` |

---

## 三、技术栈

- **后端**：Spring Boot 3.3.5、Java 17、MyBatis-Plus 3.5.9、H2（`MODE=MySQL`）+ Flyway、jjwt 0.12.6、springdoc 2.6.0
- **可选中间件**（不装则自动降级）：Redis、Elasticsearch（课程搜索）、RocketMQ 5.1.4（判题队列）、MinIO（素材）、LiveKit（语音面试）
- **前端**：Vue 3.5、TypeScript 5.6、Vite 5、Pinia、vue-router 4；`vue-tsc -b` 参与构建
- **部署**：`deploy/docker/` 下 `docker-compose.yml`（中间件）+ `rocketmq/`、`sandbox/`（判题镜像）

---

## 四、常用开关（环境变量）

| 变量 | 默认 | 作用 |
| --- | --- | --- |
| `CODEPATH_FRONTEND_URL` | `http://localhost:5173` | 邮件 / 回调里的用户端地址 |
| `CODEPATH_ADMIN_URL` | `http://localhost:5174` | 引导页与启动 banner 展示的后台地址 |
| `CODEPATH_JWT_SECRET` | 仓库默认开发密钥 | 登录态签名密钥（≥32 字节）。本地写进仓库根 `.env`，轮换后所有旧 token 立即失效，见 [ops-stack.md「JWT 密钥与轮换」](docs/ops-stack.md#jwt-密钥与轮换) |
| `CODEPATH_JUDGE_QUEUE_MODE` | `in-memory` | 改 `rocketmq` 切换分布式队列派发 |
| `CODEPATH_SANDBOX_IMAGE` | `codepath/sandbox:0.1` | 判题容器镜像 |
| `CODEPATH_OPENAI_BASE_URL` / `_MODEL` | OpenAI / `gpt-4o-mini` | 不配 key 时 AI 功能降级而非报错 |

判题运行时有三档：`docker`（容器隔离）、`local`（本机进程，开发默认）、`mock`（假执行）。探测不到 docker 时自动回落 `local`，状态页的「判题沙箱」卡片会写明回落原因。

---

## 五、脚本速查（`scripts/`）

| 脚本 | 用途 |
| --- | --- |
| `dev-api.ps1` | 打包并启动后端（默认 H2） |
| `dev-web.ps1` / `dev-admin.ps1` | 启动用户端 / 运营后台 |
| `dev-api-mysql.ps1` / `dev-mysql.ps1` | 切 MySQL 跑后端 |
| `dev-api-rocketmq.ps1` / `dev-rocketmq.ps1` | 切 RocketMQ 队列 |
| `dev-api-sandbox.ps1` / `build-sandbox.ps1` / `build-sandbox.sh` / `verify-sandbox.ps1` | 判题沙箱的构建与验证 |
| `dev-judge-stack.ps1` / `dev-judge-worker.ps1` | 判题栈与独立 worker |
| `dev-redis.ps1` / `dev-elasticsearch.ps1` / `dev-minio.ps1` / `dev-livekit.ps1` | 按需起中间件 |
| `smoke-api.ps1` | 接口冒烟 |
| `gen_api_doc.py` | 由控制器注释生成 `openapi/` 快照 |

---

## 六、测试与校验

```powershell
mvn test                                  # 7 个测试类
pnpm -C apps/web build                    # vue-tsc -b + vite build
pnpm -C apps/admin build
```

测试集中在 `codepath-api/src/test`：`MvpApiTest`（主契约全集）、`AnonymousRateLimitTest`、`CampAssetBundleTest`、`CampCraftScaffoldTest`、`CampHardeningTest`、`LiveKitTokenServiceTest`，加上 `codepath-common` 的 `ContentModerationTest`。

---

## 七、数据与迁移

- 迁移目录：`codepath-api/src/main/resources/db/migration`，当前 104 个文件，最新 `V104__camp_hardening.sql`；**新增迁移只能追加，不改旧文件**。
- Flyway 占位符替换在 `application.yml` 与 `Migrate.java` 两侧都关掉了：课程正文里可以直接写真实的 `${...}`、`${{ ... }}`、`${TAG:-latest}`。**改这个开关必须两边一起改**，只改一边会出现「本地跑得过、应用起不来」。
- 课程种子数据由迁移自身灌入，幂等：slug 不变就保留原 id，只更新章节归属与排序。

---

## 八、文档地图

| 文件 | 内容 |
| --- | --- |
| **本文件** | 项目导览：5 分钟启动、模块分工、技术栈、环境变量、脚本、测试、迁移、文档地图、改码约定 |
| [`docs/README.md`](docs/README.md) | 项目主文档：产品概览、MVP 边界、功能设计、技术方案、界面、路线、变更记录 |
| [`docs/CONTEXT.md`](docs/CONTEXT.md) | 实现进度与接续开发事实（最近做了什么、哪些结论已定） |
| [`docs/API.md`](docs/API.md)、[`openapi/`](openapi/) | 接口说明与 OpenAPI 快照 |
| [`docs/ops-stack.md`](docs/ops-stack.md) | 中间件与部署栈 |
| [`docs/mvp-defaults.yaml`](docs/mvp-defaults.yaml) | MVP 默认值与阈值 |
| [`docs/prompts/提示词文档.md`](docs/prompts/提示词文档.md) | 可复用 Agent 提示词索引 |
| [`deploy/docker/`](deploy/docker/) | compose 与判题镜像构建 |

---

## 九、改代码前的约定

1. **中文优先**：注释、提示文案、错误信息都用中文；错误码见 `codepath-common`。
2. **数据幂等**：种子与迁移可重复执行；老内容的 id / slug 一律保留，不做删除重建。
3. **前端视觉**：色值走设计令牌（`--dg-*`，深浅主题各一份），不写死颜色；抽象概念配 SVG 图示，不写长段落。
4. **图标**：只用 `apps/web/src/components/AppIcon.vue` + `IconName` 联合类型，不引第三方图标包；新增图标登记 `PATHS` / `SOLID` / `VIEWBOX` 之一。
5. **两端同源**：后台 `apps/admin/src/styles.css` 的令牌取值与用户端一致（品牌 `#1677ff`、底 `#fbfbfd`、线 `#e8eaf0`），不另起视觉体系。
6. **控件尺寸**：控件高 36px、面板圆角 12px、控件圆角 9px；偏离前先看 [`docs/README.md`](docs/README.md)「界面与体验」。
