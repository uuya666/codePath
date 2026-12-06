# CodePath 接口文档

> 由 `scripts/gen_api_doc.py` 从运行中的 `springdoc` 规范生成：路径、参数、请求体、响应结构与约束均来自代码反射结果；文字说明来自 `scripts/api-doc-desc.json`。

- **接口总数**：140 个操作（116 条路径，82 个数据模型）
- **模块数**：21
- **生成命令**：`python scripts/gen_api_doc.py`（需先启动 api 服务）

## 目录
1. [内容浏览：分类 / 课程 / 课时](#mod-1)
2. [课程入口](#mod-2)
3. [认证与账号](#mod-3)
4. [学习路线](#mod-4)
5. [个性化学习计划](#mod-5)
6. [课时笔记与 AI 答疑](#mod-6)
7. [知识点](#mod-7)
8. [元数据](#mod-8)
9. [题库与判题](#mod-9)
10. [全站搜索](#mod-10)
11. [社区](#mod-11)
12. [课程收藏](#mod-12)
13. [成长体系](#mod-13)
14. [训练反馈](#mod-14)
15. [项目训练营](#mod-15)
16. [简历与 JD](#mod-16)
17. [AI 模拟面试](#mod-17)
18. [用户反馈](#mod-18)
19. [用户端设置](#mod-19)
20. [后台运营](#mod-20)
21. [根路径](#mod-21)
22. [通用约定](#mod-22)
23. [附录 A：数据模型](#mod-23)
24. [附录 B：如何更新本文档](#mod-24)

<a id="mod-1"></a>

## 1. 内容浏览：分类 / 课程 / 课时

> 前台学习主链路。分类与课程列表无需登录；课时详情需要登录才能返回完成状态与进度。

`content-controller` · 共 4 个接口

| 方法 | 路径 | 说明 | 鉴权 |
| --- | --- | --- | --- |
| GET | `/api/v1/categories` | 分类列表（前台可见项） | 匿名可访问 |
| GET | `/api/v1/courses` | 课程搜索/列表，支持分类、关键词与分页 | 匿名可访问 |
| GET | `/api/v1/courses/{courseSlug}/lessons/{lessonSlug}` | 课时详情（正文块、章节导航、完成状态） | 匿名可访问 |
| POST | `/api/v1/progress/complete` | 标记课时已完成 | 需登录（Bearer Token） |

### `GET /api/v1/categories`

**分类列表（前台可见项）**

只返回 `visible=true` 的分类，按 `sortOrder` 升序。

- 鉴权：匿名可访问

**响应**

| 状态码 | 数据结构 |
| --- | --- |
| 200 | `ApiResponse<array<CategoryView>>` |
| 400 | `ApiResponse<object>` |
| 500 | `ApiResponse<object>` |

### `GET /api/v1/courses`

**课程搜索/列表，支持分类、关键词与分页**

- 鉴权：匿名可访问

**查询参数**

| 参数 | 类型 | 必填 | 约束 | 说明 |
| --- | --- | --- | --- | --- |
| `category` | string | 否 | — | — |
| `q` | string | 否 | — | — |
| `page` | integer(int32) | 否 | 默认 `1` | 页码，从 1 开始 |
| `size` | integer(int32) | 否 | 默认 `12` | 每页条数 |

**响应**

| 状态码 | 数据结构 |
| --- | --- |
| 200 | `ApiResponse<PageResult<CourseCard>>` |
| 400 | `ApiResponse<object>` |
| 500 | `ApiResponse<object>` |

### `GET /api/v1/courses/{courseSlug}/lessons/{lessonSlug}`

**课时详情（正文块、章节导航、完成状态）**

登录后会附带 `progressPercent` 与 `completed`；匿名访问时这两个字段为空。

- 鉴权：匿名可访问

**路径参数**

| 参数 | 类型 | 必填 | 说明 |
| --- | --- | --- | --- |
| `courseSlug` | string | 是 | 课程 slug |
| `lessonSlug` | string | 是 | 课时 slug |

**响应**

| 状态码 | 数据结构 |
| --- | --- |
| 200 | `ApiResponse<LessonDetail>` |
| 400 | `ApiResponse<object>` |
| 500 | `ApiResponse<object>` |

### `POST /api/v1/progress/complete`

**标记课时已完成**

重复调用是幂等的，不会重复加成长值。

- 鉴权：需登录（Bearer Token）

**请求体**（`application/json`，必填）

| 字段 | 类型 | 必填 | 约束 | 说明 |
| --- | --- | --- | --- | --- |
| `lessonId` | integer(int64) | 否 | — | 课时 ID |

<details><summary>请求示例（按 schema 生成，值需替换）</summary>

```json
{
  "lessonId": 0
}
```

</details>

**响应**

| 状态码 | 数据结构 |
| --- | --- |
| 200 | `ApiResponse<object>` |
| 400 | `ApiResponse<object>` |
| 500 | `ApiResponse<object>` |

<a id="mod-2"></a>

## 2. 课程入口

> 用于「开始学习」跳转：给定课程 slug，返回第一节课的 slug。

`course-entry-controller` · 共 1 个接口

| 方法 | 路径 | 说明 | 鉴权 |
| --- | --- | --- | --- |
| GET | `/api/v1/courses/{courseSlug}/entry` | 课程入口：返回第一节课的 slug，供「开始学习」跳转 | 匿名可访问 |

### `GET /api/v1/courses/{courseSlug}/entry`

**课程入口：返回第一节课的 slug，供「开始学习」跳转**

- 鉴权：匿名可访问

**路径参数**

| 参数 | 类型 | 必填 | 说明 |
| --- | --- | --- | --- |
| `courseSlug` | string | 是 | 课程 slug |

**响应**

| 状态码 | 数据结构 |
| --- | --- |
| 200 | `ApiResponse<object>` |
| 400 | `ApiResponse<object>` |
| 500 | `ApiResponse<object>` |

<a id="mod-3"></a>

## 3. 认证与账号

> 注册、登录、个人资料与密码。注册与登录是整站唯一的两个匿名写接口，其余全部需要 Bearer Token。

`auth-controller` · 共 6 个接口

| 方法 | 路径 | 说明 | 鉴权 |
| --- | --- | --- | --- |
| POST | `/api/v1/auth/learning-path` | 选择或切换学习路线 | 需登录（Bearer Token） |
| POST | `/api/v1/auth/login` | 账号密码登录，返回 JWT 与用户信息 | 匿名可访问 |
| GET | `/api/v1/auth/me` | 当前登录用户资料 | 需登录（Bearer Token） |
| PUT | `/api/v1/auth/password` | 修改密码 | 需登录（Bearer Token） |
| PUT | `/api/v1/auth/profile` | 更新个人资料（昵称/头像/目标岗位等） | 需登录（Bearer Token） |
| POST | `/api/v1/auth/register` | 注册，可同时选择学习路线 | 匿名可访问 |

### `POST /api/v1/auth/learning-path`

**选择或切换学习路线**

- 鉴权：需登录（Bearer Token）

**请求体**（`application/json`，必填）

| 字段 | 类型 | 必填 | 约束 | 说明 |
| --- | --- | --- | --- | --- |
| `targetRole` | string | 是 | — | 目标岗位 / 方向 |
| `prepareWeeks` | integer(int32) | 否 | — | 计划准备周数 |
| `learningPathId` | integer(int64) | 否 | — | 学习路线 ID |

<details><summary>请求示例（按 schema 生成，值需替换）</summary>

```json
{
  "targetRole": "string",
  "prepareWeeks": 0,
  "learningPathId": 0
}
```

</details>

**响应**

| 状态码 | 数据结构 |
| --- | --- |
| 200 | `ApiResponse<AuthResponse>` |
| 400 | `ApiResponse<object>` |
| 500 | `ApiResponse<object>` |

### `POST /api/v1/auth/login`

**账号密码登录，返回 JWT 与用户信息**

- 鉴权：匿名可访问

**请求体**（`application/json`，必填）

| 字段 | 类型 | 必填 | 约束 | 说明 |
| --- | --- | --- | --- | --- |
| `username` | string | 是 | — | 登录用户名，3–32 位 |
| `password` | string | 是 | — | 密码，6–64 位 |

<details><summary>请求示例（按 schema 生成，值需替换）</summary>

```json
{
  "username": "string",
  "password": "string"
}
```

</details>

**响应**

| 状态码 | 数据结构 |
| --- | --- |
| 200 | `ApiResponse<AuthResponse>` |
| 400 | `ApiResponse<object>` |
| 500 | `ApiResponse<object>` |

### `GET /api/v1/auth/me`

**当前登录用户资料**

- 鉴权：需登录（Bearer Token）

**响应**

| 状态码 | 数据结构 |
| --- | --- |
| 200 | `ApiResponse<ProfileView>` |
| 400 | `ApiResponse<object>` |
| 500 | `ApiResponse<object>` |

### `PUT /api/v1/auth/password`

**修改密码**

需要同时提供 `currentPassword` 与 `newPassword`；原密码错误返回 `40000`。

- 鉴权：需登录（Bearer Token）

**请求体**（`application/json`，必填）

| 字段 | 类型 | 必填 | 约束 | 说明 |
| --- | --- | --- | --- | --- |
| `currentPassword` | string | 是 | — | 当前密码 |
| `newPassword` | string | 是 | 长度 6–64 | 新密码 |

<details><summary>请求示例（按 schema 生成，值需替换）</summary>

```json
{
  "currentPassword": "string",
  "newPassword": "string"
}
```

</details>

**响应**

| 状态码 | 数据结构 |
| --- | --- |
| 200 | `ApiResponse<object>` |
| 400 | `ApiResponse<object>` |
| 500 | `ApiResponse<object>` |

### `PUT /api/v1/auth/profile`

**更新个人资料（昵称/头像/目标岗位等）**

- 鉴权：需登录（Bearer Token）

**请求体**（`application/json`，必填）

| 字段 | 类型 | 必填 | 约束 | 说明 |
| --- | --- | --- | --- | --- |
| `displayName` | string | 否 | 长度 1–64 | 展示昵称 |
| `targetRole` | string | 否 | — | 目标岗位 / 方向 |
| `prepareWeeks` | integer(int32) | 否 | — | 计划准备周数 |
| `avatarUrl` | string | 否 | — | 头像地址 |

<details><summary>请求示例（按 schema 生成，值需替换）</summary>

```json
{
  "displayName": "string",
  "targetRole": "string",
  "prepareWeeks": 0,
  "avatarUrl": "string"
}
```

</details>

**响应**

| 状态码 | 数据结构 |
| --- | --- |
| 200 | `ApiResponse<AuthResponse>` |
| 400 | `ApiResponse<object>` |
| 500 | `ApiResponse<object>` |

### `POST /api/v1/auth/register`

**注册，可同时选择学习路线**

`username` 3–32 位、`password` 6–64 位；用户名已存在返回 `40900`。

- 鉴权：匿名可访问

**请求体**（`application/json`，必填）

| 字段 | 类型 | 必填 | 约束 | 说明 |
| --- | --- | --- | --- | --- |
| `username` | string | 是 | 长度 3–32 | 登录用户名，3–32 位 |
| `password` | string | 是 | 长度 6–64 | 密码，6–64 位 |
| `displayName` | string | 是 | — | 展示昵称 |
| `targetRole` | string | 否 | — | 目标岗位 / 方向 |
| `prepareWeeks` | integer(int32) | 否 | — | 计划准备周数 |
| `learningPathId` | integer(int64) | 否 | — | 学习路线 ID |

<details><summary>请求示例（按 schema 生成，值需替换）</summary>

```json
{
  "username": "string",
  "password": "string",
  "displayName": "string",
  "targetRole": "string",
  "prepareWeeks": 0,
  "learningPathId": 0
}
```

</details>

**响应**

| 状态码 | 数据结构 |
| --- | --- |
| 200 | `ApiResponse<AuthResponse>` |
| 400 | `ApiResponse<object>` |
| 500 | `ApiResponse<object>` |

<a id="mod-4"></a>

## 4. 学习路线

> 站点内置的学习路线清单，注册时用于选择目标方向。

`learning-path-controller` · 共 1 个接口

| 方法 | 路径 | 说明 | 鉴权 |
| --- | --- | --- | --- |
| GET | `/api/v1/learning-paths` | 学习路线列表 | 匿名可访问 |

### `GET /api/v1/learning-paths`

**学习路线列表**

- 鉴权：匿名可访问

**响应**

| 状态码 | 数据结构 |
| --- | --- |
| 200 | `ApiResponse<array<PathView>>` |
| 400 | `ApiResponse<object>` |
| 500 | `ApiResponse<object>` |

<a id="mod-5"></a>

## 5. 个性化学习计划

> 按用户的薄弱点与进度生成/刷新周计划，属于 AI 能力，依赖模型配置可用。

`learning-plan-controller` · 共 2 个接口

| 方法 | 路径 | 说明 | 鉴权 |
| --- | --- | --- | --- |
| GET | `/api/v1/learning-plan/me` | 我的学习计划（不存在时自动创建） | 需登录（Bearer Token） |
| POST | `/api/v1/learning-plan/refresh` | 按最新进度重新生成学习计划 | 需登录（Bearer Token） |

### `GET /api/v1/learning-plan/me`

**我的学习计划（不存在时自动创建）**

- 鉴权：需登录（Bearer Token）

**响应**

| 状态码 | 数据结构 |
| --- | --- |
| 200 | `ApiResponse<object>` |
| 400 | `ApiResponse<object>` |
| 500 | `ApiResponse<object>` |

### `POST /api/v1/learning-plan/refresh`

**按最新进度重新生成学习计划**

AI 不可用时返回 `50310`。

- 鉴权：需登录（Bearer Token）

**响应**

| 状态码 | 数据结构 |
| --- | --- |
| 200 | `ApiResponse<object>` |
| 400 | `ApiResponse<object>` |
| 500 | `ApiResponse<object>` |

<a id="mod-6"></a>

## 6. 课时笔记与 AI 答疑

> 围绕单个课时的辅助能力：笔记 CRUD 与基于课时上下文的提问。

`lesson-assist-controller` · 共 5 个接口

| 方法 | 路径 | 说明 | 鉴权 |
| --- | --- | --- | --- |
| POST | `/api/v1/lessons/{lessonId}/ask` | 就当前课时向 AI 提问 | 需登录（Bearer Token） |
| GET | `/api/v1/lessons/{lessonId}/notes` | 课时笔记列表 | 需登录（Bearer Token） |
| POST | `/api/v1/lessons/{lessonId}/notes` | 新建笔记 | 需登录（Bearer Token） |
| DELETE | `/api/v1/notes/{noteId}` | 删除笔记 | 需登录（Bearer Token） |
| PUT | `/api/v1/notes/{noteId}` | 更新笔记内容 | 需登录（Bearer Token） |

### `POST /api/v1/lessons/{lessonId}/ask`

**就当前课时向 AI 提问**

`question` 为空返回 `40000`；AI 不可用返回 `50310`。

- 鉴权：需登录（Bearer Token）

**路径参数**

| 参数 | 类型 | 必填 | 说明 |
| --- | --- | --- | --- |
| `lessonId` | integer(int64) | 是 | 课时 ID |

**请求体**（`application/json`，必填）

（无结构化字段，类型：object）

<details><summary>请求示例（按 schema 生成，值需替换）</summary>

```json
{}
```

</details>

**响应**

| 状态码 | 数据结构 |
| --- | --- |
| 200 | `ApiResponse<object>` |
| 400 | `ApiResponse<object>` |
| 500 | `ApiResponse<object>` |

### `GET /api/v1/lessons/{lessonId}/notes`

**课时笔记列表**

- 鉴权：需登录（Bearer Token）

**路径参数**

| 参数 | 类型 | 必填 | 说明 |
| --- | --- | --- | --- |
| `lessonId` | integer(int64) | 是 | 课时 ID |

**响应**

| 状态码 | 数据结构 |
| --- | --- |
| 200 | `ApiResponse<object>` |
| 400 | `ApiResponse<object>` |
| 500 | `ApiResponse<object>` |

### `POST /api/v1/lessons/{lessonId}/notes`

**新建笔记**

`bodyMd` 为 Markdown 正文。

- 鉴权：需登录（Bearer Token）

**路径参数**

| 参数 | 类型 | 必填 | 说明 |
| --- | --- | --- | --- |
| `lessonId` | integer(int64) | 是 | 课时 ID |

**请求体**（`application/json`，必填）

（无结构化字段，类型：object）

<details><summary>请求示例（按 schema 生成，值需替换）</summary>

```json
{}
```

</details>

**响应**

| 状态码 | 数据结构 |
| --- | --- |
| 200 | `ApiResponse<object>` |
| 400 | `ApiResponse<object>` |
| 500 | `ApiResponse<object>` |

### `DELETE /api/v1/notes/{noteId}`

**删除笔记**

- 鉴权：需登录（Bearer Token）

**路径参数**

| 参数 | 类型 | 必填 | 说明 |
| --- | --- | --- | --- |
| `noteId` | integer(int64) | 是 | — |

**响应**

| 状态码 | 数据结构 |
| --- | --- |
| 200 | `ApiResponse<object>` |
| 400 | `ApiResponse<object>` |
| 500 | `ApiResponse<object>` |

### `PUT /api/v1/notes/{noteId}`

**更新笔记内容**

只能改自己的笔记，否则 `40300`。

- 鉴权：需登录（Bearer Token）

**路径参数**

| 参数 | 类型 | 必填 | 说明 |
| --- | --- | --- | --- |
| `noteId` | integer(int64) | 是 | — |

**请求体**（`application/json`，必填）

（无结构化字段，类型：object）

<details><summary>请求示例（按 schema 生成，值需替换）</summary>

```json
{}
```

</details>

**响应**

| 状态码 | 数据结构 |
| --- | --- |
| 200 | `ApiResponse<object>` |
| 400 | `ApiResponse<object>` |
| 500 | `ApiResponse<object>` |

<a id="mod-7"></a>

## 7. 知识点

> 知识图谱查询，用于「这个知识点还出现在哪些内容里」类需求。

`knowledge-controller` · 共 1 个接口

| 方法 | 路径 | 说明 | 鉴权 |
| --- | --- | --- | --- |
| GET | `/api/v1/knowledge-points/{code}/related` | 知识点关联内容（关联课时与题目） | 匿名可访问 |

### `GET /api/v1/knowledge-points/{code}/related`

**知识点关联内容（关联课时与题目）**

- 鉴权：匿名可访问

**路径参数**

| 参数 | 类型 | 必填 | 说明 |
| --- | --- | --- | --- |
| `code` | string | 是 | 业务状态码，0 为成功 |

**响应**

| 状态码 | 数据结构 |
| --- | --- |
| 200 | `ApiResponse<object>` |
| 400 | `ApiResponse<object>` |
| 500 | `ApiResponse<object>` |

<a id="mod-8"></a>

## 8. 元数据

> 只读配置，与 docs/mvp-defaults.yaml 对齐，前端用于渲染下拉与标签。

`meta-controller` · 共 1 个接口

| 方法 | 路径 | 说明 | 鉴权 |
| --- | --- | --- | --- |
| GET | `/api/v1/meta/languages` | 支持的判题语言元数据 | 匿名可访问 |

### `GET /api/v1/meta/languages`

**支持的判题语言元数据**

- 鉴权：匿名可访问

**响应**

| 状态码 | 数据结构 |
| --- | --- |
| 200 | `ApiResponse<object>` |
| 400 | `ApiResponse<object>` |
| 500 | `ApiResponse<object>` |

<a id="mod-9"></a>

## 9. 题库与判题

> 代码题主链路：题目浏览、提交、异步判题结果推送、错题本，以及不落库的练习沙箱。

`judge-controller` · 共 13 个接口

| 方法 | 路径 | 说明 | 鉴权 |
| --- | --- | --- | --- |
| GET | `/api/v1/mistakes` | 我的错题本 | 需登录（Bearer Token） |
| POST | `/api/v1/mistakes` | 加入错题本 | 需登录（Bearer Token） |
| DELETE | `/api/v1/mistakes/{id}` | 移出错题本 | 需登录（Bearer Token） |
| POST | `/api/v1/practice/assist` | 练习沙箱 AI 答疑 | 需登录（Bearer Token） |
| POST | `/api/v1/practice/run` | 练习沙箱：同步运行代码 | 匿名可访问 |
| GET | `/api/v1/problems` | 已发布题目列表，可按难度筛选 | 匿名可访问 |
| GET | `/api/v1/problems/daily` | 每日一题 | 匿名可访问 |
| GET | `/api/v1/problems/progress` | 我的题目尝试进度（做过/通过） | 匿名可访问 |
| GET | `/api/v1/problems/{slug}` | 题目详情（题面、代码模板、样例） | 匿名可访问 |
| GET | `/api/v1/submissions` | 我的提交记录，可按题目过滤 | 需登录（Bearer Token） |
| POST | `/api/v1/submissions` | 提交代码并触发异步判题 | 需登录（Bearer Token） |
| GET | `/api/v1/submissions/{id}` | 查询单次判题状态与结果 | 需登录（Bearer Token） |
| GET | `/api/v1/submissions/{id}/events` | SSE 推送判题状态 | 需登录（Bearer Token） |

### `GET /api/v1/mistakes`

**我的错题本**

- 鉴权：需登录（Bearer Token）

**响应**

| 状态码 | 数据结构 |
| --- | --- |
| 200 | `ApiResponse<object>` |
| 400 | `ApiResponse<object>` |
| 500 | `ApiResponse<object>` |

### `POST /api/v1/mistakes`

**加入错题本**

同一题目重复加入会更新而非新增。

- 鉴权：需登录（Bearer Token）

**请求体**（`application/json`，必填）

| 字段 | 类型 | 必填 | 约束 | 说明 |
| --- | --- | --- | --- | --- |
| `problemId` | integer(int64) | 否 | — | 题目 ID |
| `submissionId` | integer(int64) | 否 | — | 提交记录 ID |
| `codeHash` | string | 否 | — | 代码内容哈希，用于错题去重 |

<details><summary>请求示例（按 schema 生成，值需替换）</summary>

```json
{
  "problemId": 0,
  "submissionId": 0,
  "codeHash": "string"
}
```

</details>

**响应**

| 状态码 | 数据结构 |
| --- | --- |
| 200 | `ApiResponse<object>` |
| 400 | `ApiResponse<object>` |
| 500 | `ApiResponse<object>` |

### `DELETE /api/v1/mistakes/{id}`

**移出错题本**

- 鉴权：需登录（Bearer Token）

**路径参数**

| 参数 | 类型 | 必填 | 说明 |
| --- | --- | --- | --- |
| `id` | integer(int64) | 是 | 主键 ID |

**响应**

| 状态码 | 数据结构 |
| --- | --- |
| 200 | `ApiResponse<object>` |
| 400 | `ApiResponse<object>` |
| 500 | `ApiResponse<object>` |

### `POST /api/v1/practice/assist`

**练习沙箱 AI 答疑**

会把当前代码与运行输出一起带给模型。

- 鉴权：需登录（Bearer Token）

**请求体**（`application/json`，必填）

| 字段 | 类型 | 必填 | 约束 | 说明 |
| --- | --- | --- | --- | --- |
| `language` | string | 否 | — | 编程语言标识 |
| `code` | string | 否 | — | 业务状态码，0 为成功 |
| `question` | string | 否 | — | 问题内容 |
| `stdin` | string | 否 | — | 标准输入 |
| `stdout` | string | 否 | — | 标准输出 |

<details><summary>请求示例（按 schema 生成，值需替换）</summary>

```json
{
  "language": "string",
  "code": "string",
  "question": "string",
  "stdin": "string",
  "stdout": "string"
}
```

</details>

**响应**

| 状态码 | 数据结构 |
| --- | --- |
| 200 | `ApiResponse<AssistResult>` |
| 400 | `ApiResponse<object>` |
| 500 | `ApiResponse<object>` |

### `POST /api/v1/practice/run`

**练习沙箱：同步运行代码**

不落库、不比对题库答案，仅返回运行输出，是整站唯一匿名可调的 POST 接口（有匿名限流）。

- 鉴权：匿名可访问

**请求体**（`application/json`，必填）

| 字段 | 类型 | 必填 | 约束 | 说明 |
| --- | --- | --- | --- | --- |
| `language` | string | 是 | — | 编程语言标识 |
| `code` | string | 是 | — | 业务状态码，0 为成功 |
| `stdin` | string | 否 | — | 标准输入 |

<details><summary>请求示例（按 schema 生成，值需替换）</summary>

```json
{
  "language": "string",
  "code": "string",
  "stdin": "string"
}
```

</details>

**响应**

| 状态码 | 数据结构 |
| --- | --- |
| 200 | `ApiResponse<PracticeRunResponse>` |
| 400 | `ApiResponse<object>` |
| 500 | `ApiResponse<object>` |

### `GET /api/v1/problems`

**已发布题目列表，可按难度筛选**

- 鉴权：匿名可访问

**查询参数**

| 参数 | 类型 | 必填 | 约束 | 说明 |
| --- | --- | --- | --- | --- |
| `difficulty` | string | 否 | — | 难度（EASY / MEDIUM / HARD） |

**响应**

| 状态码 | 数据结构 |
| --- | --- |
| 200 | `ApiResponse<array<ProblemSummary>>` |
| 400 | `ApiResponse<object>` |
| 500 | `ApiResponse<object>` |

### `GET /api/v1/problems/daily`

**每日一题**

- 鉴权：匿名可访问

**响应**

| 状态码 | 数据结构 |
| --- | --- |
| 200 | `ApiResponse<DailyProblem>` |
| 400 | `ApiResponse<object>` |
| 500 | `ApiResponse<object>` |

### `GET /api/v1/problems/progress`

**我的题目尝试进度（做过/通过）**

- 鉴权：匿名可访问

**响应**

| 状态码 | 数据结构 |
| --- | --- |
| 200 | `ApiResponse<array<ProblemAttempt>>` |
| 400 | `ApiResponse<object>` |
| 500 | `ApiResponse<object>` |

### `GET /api/v1/problems/{slug}`

**题目详情（题面、代码模板、样例）**

- 鉴权：匿名可访问

**路径参数**

| 参数 | 类型 | 必填 | 说明 |
| --- | --- | --- | --- |
| `slug` | string | 是 | URL 友好标识，全局唯一 |

**响应**

| 状态码 | 数据结构 |
| --- | --- |
| 200 | `ApiResponse<ProblemView>` |
| 400 | `ApiResponse<object>` |
| 500 | `ApiResponse<object>` |

### `GET /api/v1/submissions`

**我的提交记录，可按题目过滤**

`limit` 默认 20，仅返回当前用户的记录。

- 鉴权：需登录（Bearer Token）

**查询参数**

| 参数 | 类型 | 必填 | 约束 | 说明 |
| --- | --- | --- | --- | --- |
| `problemId` | integer(int64) | 否 | — | 题目 ID |
| `limit` | integer(int32) | 否 | 默认 `20` | — |

**响应**

| 状态码 | 数据结构 |
| --- | --- |
| 200 | `ApiResponse<array<SubmissionSummary>>` |
| 400 | `ApiResponse<object>` |
| 500 | `ApiResponse<object>` |

### `POST /api/v1/submissions`

**提交代码并触发异步判题**

返回 `submissionId` 后状态由判题队列异步更新，建议用 SSE 或轮询获取结果。

- 鉴权：需登录（Bearer Token）

**请求体**（`application/json`，必填）

| 字段 | 类型 | 必填 | 约束 | 说明 |
| --- | --- | --- | --- | --- |
| `problemId` | integer(int64) | 是 | — | 题目 ID |
| `language` | string | 是 | — | 编程语言标识 |
| `code` | string | 是 | — | 业务状态码，0 为成功 |

<details><summary>请求示例（按 schema 生成，值需替换）</summary>

```json
{
  "problemId": 0,
  "language": "string",
  "code": "string"
}
```

</details>

**响应**

| 状态码 | 数据结构 |
| --- | --- |
| 200 | `ApiResponse<SubmitResponse>` |
| 400 | `ApiResponse<object>` |
| 500 | `ApiResponse<object>` |

### `GET /api/v1/submissions/{id}`

**查询单次判题状态与结果**

- 鉴权：需登录（Bearer Token）

**路径参数**

| 参数 | 类型 | 必填 | 说明 |
| --- | --- | --- | --- |
| `id` | integer(int64) | 是 | 主键 ID |

**响应**

| 状态码 | 数据结构 |
| --- | --- |
| 200 | `ApiResponse<SubmissionStatus>` |
| 400 | `ApiResponse<object>` |
| 500 | `ApiResponse<object>` |

### `GET /api/v1/submissions/{id}/events`

**SSE 推送判题状态**

`text/event-stream`。断线后可用 `GET /submissions/{id}` 轮询补查；SSE 场景用 `?access_token=` 传令牌。

- 鉴权：需登录（Bearer Token）

**路径参数**

| 参数 | 类型 | 必填 | 说明 |
| --- | --- | --- | --- |
| `id` | integer(int64) | 是 | 主键 ID |

**响应**

| 状态码 | 数据结构 |
| --- | --- |
| 200 | `SseEmitter` |
| 400 | `ApiResponse<object>` |
| 500 | `ApiResponse<object>` |

<a id="mod-10"></a>

## 10. 全站搜索

> 课程、课时、题目的统一检索入口，后端优先走 Elasticsearch，不可用时降级数据库。

`search-controller` · 共 1 个接口

| 方法 | 路径 | 说明 | 鉴权 |
| --- | --- | --- | --- |
| GET | `/api/v1/search` | 全站搜索（课程 / 课时 / 题目） | 匿名可访问 |

### `GET /api/v1/search`

**全站搜索（课程 / 课时 / 题目）**

`q` 为关键词，`type` 可限定检索范围；ES 不可用时自动降级到数据库模糊查询。

- 鉴权：匿名可访问

**查询参数**

| 参数 | 类型 | 必填 | 约束 | 说明 |
| --- | --- | --- | --- | --- |
| `q` | string | 否 | — | — |
| `limit` | integer(int32) | 否 | 默认 `10` | — |

**响应**

| 状态码 | 数据结构 |
| --- | --- |
| 200 | `ApiResponse<object>` |
| 400 | `ApiResponse<object>` |
| 500 | `ApiResponse<object>` |

<a id="mod-11"></a>

## 11. 社区

> 帖子与评论。列表与详情匿名可读；发帖、评论、删除需要登录。

`community-controller` · 共 5 个接口

| 方法 | 路径 | 说明 | 鉴权 |
| --- | --- | --- | --- |
| GET | `/api/v1/community/posts` | 帖子列表，可按分类筛选 | 匿名可访问 |
| POST | `/api/v1/community/posts` | 发帖 | 需登录（Bearer Token） |
| DELETE | `/api/v1/community/posts/{id}` | 删除自己的帖子 | 需登录（Bearer Token） |
| GET | `/api/v1/community/posts/{id}` | 帖子详情 | 匿名可访问 |
| POST | `/api/v1/community/posts/{id}/comments` | 评论帖子 | 需登录（Bearer Token） |

### `GET /api/v1/community/posts`

**帖子列表，可按分类筛选**

`limit` 默认 20。

- 鉴权：匿名可访问

**查询参数**

| 参数 | 类型 | 必填 | 约束 | 说明 |
| --- | --- | --- | --- | --- |
| `category` | string | 否 | — | — |
| `limit` | integer(int32) | 否 | 默认 `20` | — |

**响应**

| 状态码 | 数据结构 |
| --- | --- |
| 200 | `ApiResponse<object>` |
| 400 | `ApiResponse<object>` |
| 500 | `ApiResponse<object>` |

### `POST /api/v1/community/posts`

**发帖**

正文可传 `body` 或 `bodyMd`，二者取其一。

- 鉴权：需登录（Bearer Token）

**请求体**（`application/json`，必填）

（无结构化字段，类型：object）

<details><summary>请求示例（按 schema 生成，值需替换）</summary>

```json
{}
```

</details>

**响应**

| 状态码 | 数据结构 |
| --- | --- |
| 200 | `ApiResponse<object>` |
| 400 | `ApiResponse<object>` |
| 500 | `ApiResponse<object>` |

### `DELETE /api/v1/community/posts/{id}`

**删除自己的帖子**

非本人发帖返回 `40300`。

- 鉴权：需登录（Bearer Token）

**路径参数**

| 参数 | 类型 | 必填 | 说明 |
| --- | --- | --- | --- |
| `id` | integer(int64) | 是 | 主键 ID |

**响应**

| 状态码 | 数据结构 |
| --- | --- |
| 200 | `ApiResponse<object>` |
| 400 | `ApiResponse<object>` |
| 500 | `ApiResponse<object>` |

### `GET /api/v1/community/posts/{id}`

**帖子详情**

- 鉴权：匿名可访问

**路径参数**

| 参数 | 类型 | 必填 | 说明 |
| --- | --- | --- | --- |
| `id` | integer(int64) | 是 | 主键 ID |

**响应**

| 状态码 | 数据结构 |
| --- | --- |
| 200 | `ApiResponse<object>` |
| 400 | `ApiResponse<object>` |
| 500 | `ApiResponse<object>` |

### `POST /api/v1/community/posts/{id}/comments`

**评论帖子**

- 鉴权：需登录（Bearer Token）

**路径参数**

| 参数 | 类型 | 必填 | 说明 |
| --- | --- | --- | --- |
| `id` | integer(int64) | 是 | 主键 ID |

**请求体**（`application/json`，必填）

（无结构化字段，类型：object）

<details><summary>请求示例（按 schema 生成，值需替换）</summary>

```json
{}
```

</details>

**响应**

| 状态码 | 数据结构 |
| --- | --- |
| 200 | `ApiResponse<object>` |
| 400 | `ApiResponse<object>` |
| 500 | `ApiResponse<object>` |

<a id="mod-12"></a>

## 12. 课程收藏

> 收藏关系以课程 slug 为键，支持单条增删与全量覆盖（便于多端同步）。

`favorite-controller` · 共 4 个接口

| 方法 | 路径 | 说明 | 鉴权 |
| --- | --- | --- | --- |
| GET | `/api/v1/favorites/courses` | 我收藏的课程 slug 列表 | 需登录（Bearer Token） |
| PUT | `/api/v1/favorites/courses` | 全量覆盖收藏列表 | 需登录（Bearer Token） |
| DELETE | `/api/v1/favorites/courses/{slug}` | 取消收藏 | 需登录（Bearer Token） |
| POST | `/api/v1/favorites/courses/{slug}` | 收藏课程 | 需登录（Bearer Token） |

### `GET /api/v1/favorites/courses`

**我收藏的课程 slug 列表**

- 鉴权：需登录（Bearer Token）

**响应**

| 状态码 | 数据结构 |
| --- | --- |
| 200 | `ApiResponse<array<string>>` |
| 400 | `ApiResponse<object>` |
| 500 | `ApiResponse<object>` |

### `PUT /api/v1/favorites/courses`

**全量覆盖收藏列表**

body 形如 `{"slugs":["a","b"]}`，多端同步时用这个接口。

- 鉴权：需登录（Bearer Token）

**请求体**（`application/json`，必填）

（无结构化字段，类型：object）

<details><summary>请求示例（按 schema 生成，值需替换）</summary>

```json
{}
```

</details>

**响应**

| 状态码 | 数据结构 |
| --- | --- |
| 200 | `ApiResponse<array<string>>` |
| 400 | `ApiResponse<object>` |
| 500 | `ApiResponse<object>` |

### `DELETE /api/v1/favorites/courses/{slug}`

**取消收藏**

- 鉴权：需登录（Bearer Token）

**路径参数**

| 参数 | 类型 | 必填 | 说明 |
| --- | --- | --- | --- |
| `slug` | string | 是 | URL 友好标识，全局唯一 |

**响应**

| 状态码 | 数据结构 |
| --- | --- |
| 200 | `ApiResponse<object>` |
| 400 | `ApiResponse<object>` |
| 500 | `ApiResponse<object>` |

### `POST /api/v1/favorites/courses/{slug}`

**收藏课程**

重复收藏幂等。

- 鉴权：需登录（Bearer Token）

**路径参数**

| 参数 | 类型 | 必填 | 说明 |
| --- | --- | --- | --- |
| `slug` | string | 是 | URL 友好标识，全局唯一 |

**响应**

| 状态码 | 数据结构 |
| --- | --- |
| 200 | `ApiResponse<object>` |
| 400 | `ApiResponse<object>` |
| 500 | `ApiResponse<object>` |

<a id="mod-13"></a>

## 13. 成长体系

> 成长值、连续签到与排行榜。排行榜匿名可读。

`growth-controller` · 共 3 个接口

| 方法 | 路径 | 说明 | 鉴权 |
| --- | --- | --- | --- |
| POST | `/api/v1/growth/checkin` | 每日签到 | 需登录（Bearer Token） |
| GET | `/api/v1/growth/leaderboard` | 排行榜 | 匿名可访问 |
| GET | `/api/v1/growth/me` | 我的成长值画像（等级、积分、连续打卡） | 需登录（Bearer Token） |

### `POST /api/v1/growth/checkin`

**每日签到**

当天重复签到返回已签到状态，不重复加分。

- 鉴权：需登录（Bearer Token）

**响应**

| 状态码 | 数据结构 |
| --- | --- |
| 200 | `ApiResponse<object>` |
| 400 | `ApiResponse<object>` |
| 500 | `ApiResponse<object>` |

### `GET /api/v1/growth/leaderboard`

**排行榜**

`type` 默认 `points`，`limit` 默认 20；匿名可读。

- 鉴权：匿名可访问

**查询参数**

| 参数 | 类型 | 必填 | 约束 | 说明 |
| --- | --- | --- | --- | --- |
| `type` | string | 否 | 默认 `points` | 类型 |
| `limit` | integer(int32) | 否 | 默认 `20` | — |

**响应**

| 状态码 | 数据结构 |
| --- | --- |
| 200 | `ApiResponse<object>` |
| 400 | `ApiResponse<object>` |
| 500 | `ApiResponse<object>` |

### `GET /api/v1/growth/me`

**我的成长值画像（等级、积分、连续打卡）**

- 鉴权：需登录（Bearer Token）

**响应**

| 状态码 | 数据结构 |
| --- | --- |
| 200 | `ApiResponse<object>` |
| 400 | `ApiResponse<object>` |
| 500 | `ApiResponse<object>` |

<a id="mod-14"></a>

## 14. 训练反馈

> 基于做题与面试记录聚合的训练看板与薄弱点清单。

`training-controller` · 共 2 个接口

| 方法 | 路径 | 说明 | 鉴权 |
| --- | --- | --- | --- |
| GET | `/api/v1/training/dashboard` | 训练看板（近期表现与建议） | 需登录（Bearer Token） |
| GET | `/api/v1/training/weaknesses` | 薄弱点清单 | 需登录（Bearer Token） |

### `GET /api/v1/training/dashboard`

**训练看板（近期表现与建议）**

- 鉴权：需登录（Bearer Token）

**响应**

| 状态码 | 数据结构 |
| --- | --- |
| 200 | `ApiResponse<Dashboard>` |
| 400 | `ApiResponse<object>` |
| 500 | `ApiResponse<object>` |

### `GET /api/v1/training/weaknesses`

**薄弱点清单**

- 鉴权：需登录（Bearer Token）

**响应**

| 状态码 | 数据结构 |
| --- | --- |
| 200 | `ApiResponse<object>` |
| 400 | `ApiResponse<object>` |
| 500 | `ApiResponse<object>` |

<a id="mod-15"></a>

## 15. 项目训练营

> AI 生成的项目实战营：任务打卡 + 资产（代码/资料）领取与打包下载。自有营可改可删，他人营只读。

`project-camp-controller` · 共 16 个接口

| 方法 | 路径 | 说明 | 鉴权 |
| --- | --- | --- | --- |
| GET | `/api/v1/camps` | 项目训练营列表（支持 category / source / page / size 过滤分页） | 匿名可访问 |
| POST | `/api/v1/camps/generate` | AI 生成项目训练营 | 需登录（Bearer Token） |
| DELETE | `/api/v1/camps/{slug}` | 删除自有训练营 | 需登录（Bearer Token） |
| GET | `/api/v1/camps/{slug}` | 训练营详情（任务清单与资产） | 匿名可访问 |
| PUT | `/api/v1/camps/{slug}` | 更新自有训练营标题/简介 | 需登录（Bearer Token） |
| GET | `/api/v1/camps/{slug}/assets` | 训练营资产（代码 / 资料）列表 | 匿名可访问 |
| GET | `/api/v1/camps/{slug}/assets/bundle` | 打包下载资产 | 需登录（Bearer Token） |
| POST | `/api/v1/camps/{slug}/assets/claim` | 领取资产 | 需登录（Bearer Token） |
| GET | `/api/v1/camps/{slug}/assets/{assetId}/content` | 预览资产内容 | 匿名可访问 |
| GET | `/api/v1/camps/{slug}/assets/{assetId}/download` | 单文件下载（附件形式返回） | 需登录（Bearer Token） |
| POST | `/api/v1/camps/{slug}/assets/refresh` | 刷新自有营物料正文到当前生成器版本（跳过人工锁） | 需登录（Bearer Token） |
| PUT | `/api/v1/camps/{slug}/assets/{assetId}/lock` | 标记/取消物料人工锁（锁定后刷新不覆盖） | 需登录（Bearer Token） |
| POST | `/api/v1/camps/{slug}/start` | 开始训练营 | 需登录（Bearer Token） |
| POST | `/api/v1/camps/{slug}/tasks/complete` | 按 body.taskId 勾选任务完成 | 需登录（Bearer Token） |
| POST | `/api/v1/camps/{slug}/tasks/{taskId}/complete` | 勾选任务完成，返回最新详情 | 需登录（Bearer Token） |
| POST | `/api/v1/camps/{slug}/tasks/{taskId}/uncomplete` | 取消任务完成 | 需登录（Bearer Token） |

> **错误约定**：业务异常统一返回 HTTP 200 + 业务码（`40000` 参数无效 / `40100` 未登录 /
> `40300` 无权 / `40400` 不存在）；仅参数校验失败、请求体无法反序列化、鉴权失败使用对应 HTTP 状态码。
>
> **读接口无副作用**：物料列表 / 预览 / 打包均为纯读，不再改写物料正文。
> 正文升级由启动期一次性回填与 `POST .../assets/refresh` 承担，`manual_locked` 的人工内容始终被跳过。

### `GET /api/v1/camps`

**项目训练营列表**

- 鉴权：匿名可访问

**响应**

| 状态码 | 数据结构 |
| --- | --- |
| 200 | `ApiResponse<object>` |
| 400 | `ApiResponse<object>` |
| 500 | `ApiResponse<object>` |

### `POST /api/v1/camps/generate`

**AI 生成项目训练营**

生成结果为草稿并归属当前用户，耗时较长；AI 不可用返回 `50310`。

- 鉴权：需登录（Bearer Token）

**请求体**（`application/json`，必填）

| 字段 | 类型 | 必填 | 约束 | 说明 |
| --- | --- | --- | --- | --- |
| `targetRole` | string | 否 | — | 目标岗位 / 方向 |
| `years` | string | 否 | — | 工作年限 |
| `skills` | array<string> | 否 | — | 技能标签 |
| `highlights` | string | 否 | — | 亮点描述 |
| `education` | string | 否 | — | 教育背景 |
| `tone` | string | 否 | — | 语气 |
| `jdId` | integer(int64) | 否 | — | JD ID |
| `jdText` | string | 否 | — | JD 原文 |

<details><summary>请求示例（按 schema 生成，值需替换）</summary>

```json
{
  "targetRole": "string",
  "years": "string",
  "skills": [
    "string"
  ],
  "highlights": "string",
  "education": "string",
  "tone": "string",
  "jdId": 0,
  "jdText": "string"
}
```

</details>

**响应**

| 状态码 | 数据结构 |
| --- | --- |
| 200 | `ApiResponse<object>` |
| 400 | `ApiResponse<object>` |
| 500 | `ApiResponse<object>` |

### `DELETE /api/v1/camps/{slug}`

**删除自有训练营**

- 鉴权：需登录（Bearer Token）

**路径参数**

| 参数 | 类型 | 必填 | 说明 |
| --- | --- | --- | --- |
| `slug` | string | 是 | URL 友好标识，全局唯一 |

**响应**

| 状态码 | 数据结构 |
| --- | --- |
| 200 | `ApiResponse<object>` |
| 400 | `ApiResponse<object>` |
| 500 | `ApiResponse<object>` |

### `GET /api/v1/camps/{slug}`

**训练营详情（任务清单与资产）**

- 鉴权：匿名可访问

**路径参数**

| 参数 | 类型 | 必填 | 说明 |
| --- | --- | --- | --- |
| `slug` | string | 是 | URL 友好标识，全局唯一 |

**响应**

| 状态码 | 数据结构 |
| --- | --- |
| 200 | `ApiResponse<object>` |
| 400 | `ApiResponse<object>` |
| 500 | `ApiResponse<object>` |

### `PUT /api/v1/camps/{slug}`

**更新自有训练营标题/简介**

- 鉴权：需登录（Bearer Token）

**路径参数**

| 参数 | 类型 | 必填 | 说明 |
| --- | --- | --- | --- |
| `slug` | string | 是 | URL 友好标识，全局唯一 |

**请求体**（`application/json`，必填）

（无结构化字段，类型：object）

<details><summary>请求示例（按 schema 生成，值需替换）</summary>

```json
{}
```

</details>

**响应**

| 状态码 | 数据结构 |
| --- | --- |
| 200 | `ApiResponse<object>` |
| 400 | `ApiResponse<object>` |
| 500 | `ApiResponse<object>` |

### `GET /api/v1/camps/{slug}/assets`

**训练营资产（代码 / 资料）列表**

- 鉴权：匿名可访问

**路径参数**

| 参数 | 类型 | 必填 | 说明 |
| --- | --- | --- | --- |
| `slug` | string | 是 | URL 友好标识，全局唯一 |

**响应**

| 状态码 | 数据结构 |
| --- | --- |
| 200 | `ApiResponse<object>` |
| 400 | `ApiResponse<object>` |
| 500 | `ApiResponse<object>` |

### `GET /api/v1/camps/{slug}/assets/bundle`

**打包下载资产**

返回二进制附件，`Content-Disposition: attachment`；可用 `ids` 指定要打包的资产。

- 鉴权：需登录（Bearer Token）

**路径参数**

| 参数 | 类型 | 必填 | 说明 |
| --- | --- | --- | --- |
| `slug` | string | 是 | URL 友好标识，全局唯一 |

**查询参数**

| 参数 | 类型 | 必填 | 约束 | 说明 |
| --- | --- | --- | --- | --- |
| `ids` | array<integer(int64)> | 否 | — | — |

**响应**

| 状态码 | 数据结构 |
| --- | --- |
| 200 | string(byte) |
| 400 | `ApiResponse<object>` |
| 500 | `ApiResponse<object>` |

### `POST /api/v1/camps/{slug}/assets/claim`

**领取资产**

body 形如 `{"assetIds":[1,2]}`。

- 鉴权：需登录（Bearer Token）

**路径参数**

| 参数 | 类型 | 必填 | 说明 |
| --- | --- | --- | --- |
| `slug` | string | 是 | URL 友好标识，全局唯一 |

**请求体**（`application/json`，必填）

（无结构化字段，类型：object）

<details><summary>请求示例（按 schema 生成，值需替换）</summary>

```json
{}
```

</details>

**响应**

| 状态码 | 数据结构 |
| --- | --- |
| 200 | `ApiResponse<object>` |
| 400 | `ApiResponse<object>` |
| 500 | `ApiResponse<object>` |

### `GET /api/v1/camps/{slug}/assets/{assetId}/content`

**预览资产内容**

- 鉴权：匿名可访问

**路径参数**

| 参数 | 类型 | 必填 | 说明 |
| --- | --- | --- | --- |
| `slug` | string | 是 | URL 友好标识，全局唯一 |
| `assetId` | integer(int64) | 是 | — |

**响应**

| 状态码 | 数据结构 |
| --- | --- |
| 200 | `ApiResponse<object>` |
| 400 | `ApiResponse<object>` |
| 500 | `ApiResponse<object>` |

### `GET /api/v1/camps/{slug}/assets/{assetId}/download`

**单文件下载（附件形式返回）**

- 鉴权：需登录（Bearer Token）

**路径参数**

| 参数 | 类型 | 必填 | 说明 |
| --- | --- | --- | --- |
| `slug` | string | 是 | URL 友好标识，全局唯一 |
| `assetId` | integer(int64) | 是 | — |

**响应**

| 状态码 | 数据结构 |
| --- | --- |
| 200 | string(byte) |
| 400 | `ApiResponse<object>` |
| 500 | `ApiResponse<object>` |

### `POST /api/v1/camps/{slug}/start`

**开始训练营**

- 鉴权：需登录（Bearer Token）

**路径参数**

| 参数 | 类型 | 必填 | 说明 |
| --- | --- | --- | --- |
| `slug` | string | 是 | URL 友好标识，全局唯一 |

**响应**

| 状态码 | 数据结构 |
| --- | --- |
| 200 | `ApiResponse<object>` |
| 400 | `ApiResponse<object>` |
| 500 | `ApiResponse<object>` |

### `POST /api/v1/camps/{slug}/tasks/complete`

**按 body.taskId 勾选任务完成**

兼容旧前端的写法，新代码请用路径参数版本。

- 鉴权：需登录（Bearer Token）

**路径参数**

| 参数 | 类型 | 必填 | 说明 |
| --- | --- | --- | --- |
| `slug` | string | 是 | URL 友好标识，全局唯一 |

**请求体**（`application/json`，必填）

（无结构化字段，类型：object）

<details><summary>请求示例（按 schema 生成，值需替换）</summary>

```json
{}
```

</details>

**响应**

| 状态码 | 数据结构 |
| --- | --- |
| 200 | `ApiResponse<object>` |
| 400 | `ApiResponse<object>` |
| 500 | `ApiResponse<object>` |

### `POST /api/v1/camps/{slug}/tasks/{taskId}/complete`

**勾选任务完成，返回最新详情**

返回体直接是更新后的训练营详情，前端可整体替换。

- 鉴权：需登录（Bearer Token）

**路径参数**

| 参数 | 类型 | 必填 | 说明 |
| --- | --- | --- | --- |
| `slug` | string | 是 | URL 友好标识，全局唯一 |
| `taskId` | integer(int64) | 是 | — |

**响应**

| 状态码 | 数据结构 |
| --- | --- |
| 200 | `ApiResponse<object>` |
| 400 | `ApiResponse<object>` |
| 500 | `ApiResponse<object>` |

### `POST /api/v1/camps/{slug}/tasks/{taskId}/uncomplete`

**取消任务完成**

- 鉴权：需登录（Bearer Token）

**路径参数**

| 参数 | 类型 | 必填 | 说明 |
| --- | --- | --- | --- |
| `slug` | string | 是 | URL 友好标识，全局唯一 |
| `taskId` | integer(int64) | 是 | — |

**响应**

| 状态码 | 数据结构 |
| --- | --- |
| 200 | `ApiResponse<object>` |
| 400 | `ApiResponse<object>` |
| 500 | `ApiResponse<object>` |

<a id="mod-16"></a>

## 16. 简历与 JD

> 简历、岗位 JD 的增删改查，以及 AI 解析、生成、优化、润色与匹配度分析。

`resume-jd-controller` · 共 17 个接口

| 方法 | 路径 | 说明 | 鉴权 |
| --- | --- | --- | --- |
| GET | `/api/v1/jds` | 我的岗位 JD 列表 | 需登录（Bearer Token） |
| POST | `/api/v1/jds` | 新建 JD | 需登录（Bearer Token） |
| DELETE | `/api/v1/jds/{id}` | 删除 JD | 需登录（Bearer Token） |
| GET | `/api/v1/jds/{id}` | JD 详情 | 需登录（Bearer Token） |
| PUT | `/api/v1/jds/{id}` | 更新 JD 标题与正文 | 需登录（Bearer Token） |
| POST | `/api/v1/resume-jd-match` | 简历与 JD 匹配度分析 | 需登录（Bearer Token） |
| GET | `/api/v1/resumes` | 我的简历列表 | 需登录（Bearer Token） |
| POST | `/api/v1/resumes` | 新建简历 | 需登录（Bearer Token） |
| POST | `/api/v1/resumes/generate` | AI 生成简历 | 需登录（Bearer Token） |
| POST | `/api/v1/resumes/optimize` | AI 简历优化（按 body 指定的简历） | 需登录（Bearer Token） |
| POST | `/api/v1/resumes/polish` | AI 简历润色 | 需登录（Bearer Token） |
| DELETE | `/api/v1/resumes/{id}` | 删除简历 | 需登录（Bearer Token） |
| GET | `/api/v1/resumes/{id}` | 简历详情 | 需登录（Bearer Token） |
| PUT | `/api/v1/resumes/{id}` | 更新简历标题与正文 | 需登录（Bearer Token） |
| POST | `/api/v1/resumes/{id}/optimize` | 针对指定简历做 AI 优化 | 需登录（Bearer Token） |
| POST | `/api/v1/resumes/{id}/parse` | 解析简历文本为结构化信息（AI） | 需登录（Bearer Token） |
| POST | `/api/v1/resumes/{id}/polish` | 针对指定简历做 AI 润色 | 需登录（Bearer Token） |

### `GET /api/v1/jds`

**我的岗位 JD 列表**

- 鉴权：需登录（Bearer Token）

**响应**

| 状态码 | 数据结构 |
| --- | --- |
| 200 | `ApiResponse<object>` |
| 400 | `ApiResponse<object>` |
| 500 | `ApiResponse<object>` |

### `POST /api/v1/jds`

**新建 JD**

body：`title`、`content`。

- 鉴权：需登录（Bearer Token）

**请求体**（`application/json`，必填）

（无结构化字段，类型：object）

<details><summary>请求示例（按 schema 生成，值需替换）</summary>

```json
{}
```

</details>

**响应**

| 状态码 | 数据结构 |
| --- | --- |
| 200 | `ApiResponse<object>` |
| 400 | `ApiResponse<object>` |
| 500 | `ApiResponse<object>` |

### `DELETE /api/v1/jds/{id}`

**删除 JD**

- 鉴权：需登录（Bearer Token）

**路径参数**

| 参数 | 类型 | 必填 | 说明 |
| --- | --- | --- | --- |
| `id` | integer(int64) | 是 | 主键 ID |

**响应**

| 状态码 | 数据结构 |
| --- | --- |
| 200 | `ApiResponse<object>` |
| 400 | `ApiResponse<object>` |
| 500 | `ApiResponse<object>` |

### `GET /api/v1/jds/{id}`

**JD 详情**

- 鉴权：需登录（Bearer Token）

**路径参数**

| 参数 | 类型 | 必填 | 说明 |
| --- | --- | --- | --- |
| `id` | integer(int64) | 是 | 主键 ID |

**响应**

| 状态码 | 数据结构 |
| --- | --- |
| 200 | `ApiResponse<object>` |
| 400 | `ApiResponse<object>` |
| 500 | `ApiResponse<object>` |

### `PUT /api/v1/jds/{id}`

**更新 JD 标题与正文**

- 鉴权：需登录（Bearer Token）

**路径参数**

| 参数 | 类型 | 必填 | 说明 |
| --- | --- | --- | --- |
| `id` | integer(int64) | 是 | 主键 ID |

**请求体**（`application/json`，必填）

（无结构化字段，类型：object）

<details><summary>请求示例（按 schema 生成，值需替换）</summary>

```json
{}
```

</details>

**响应**

| 状态码 | 数据结构 |
| --- | --- |
| 200 | `ApiResponse<object>` |
| 400 | `ApiResponse<object>` |
| 500 | `ApiResponse<object>` |

### `POST /api/v1/resume-jd-match`

**简历与 JD 匹配度分析**

body：`resumeId`、`jdId`；`deep=true` 时走深度匹配（更慢、更细）。

- 鉴权：需登录（Bearer Token）

**查询参数**

| 参数 | 类型 | 必填 | 约束 | 说明 |
| --- | --- | --- | --- | --- |
| `deep` | boolean | 否 | 默认 `False` | — |

**请求体**（`application/json`，必填）

（无结构化字段，类型：object）

<details><summary>请求示例（按 schema 生成，值需替换）</summary>

```json
{}
```

</details>

**响应**

| 状态码 | 数据结构 |
| --- | --- |
| 200 | `ApiResponse<object>` |
| 400 | `ApiResponse<object>` |
| 500 | `ApiResponse<object>` |

### `GET /api/v1/resumes`

**我的简历列表**

- 鉴权：需登录（Bearer Token）

**响应**

| 状态码 | 数据结构 |
| --- | --- |
| 200 | `ApiResponse<object>` |
| 400 | `ApiResponse<object>` |
| 500 | `ApiResponse<object>` |

### `POST /api/v1/resumes`

**新建简历**

body：`title`、`content`（纯文本或 Markdown）。

- 鉴权：需登录（Bearer Token）

**请求体**（`application/json`，必填）

（无结构化字段，类型：object）

<details><summary>请求示例（按 schema 生成，值需替换）</summary>

```json
{}
```

</details>

**响应**

| 状态码 | 数据结构 |
| --- | --- |
| 200 | `ApiResponse<object>` |
| 400 | `ApiResponse<object>` |
| 500 | `ApiResponse<object>` |

### `POST /api/v1/resumes/generate`

**AI 生成简历**

需提供目标岗位、年限、技能、亮点等生成参数。

- 鉴权：需登录（Bearer Token）

**请求体**（`application/json`，必填）

| 字段 | 类型 | 必填 | 约束 | 说明 |
| --- | --- | --- | --- | --- |
| `targetRole` | string | 否 | — | 目标岗位 / 方向 |
| `years` | string | 否 | — | 工作年限 |
| `skills` | array<string> | 否 | — | 技能标签 |
| `highlights` | string | 否 | — | 亮点描述 |
| `education` | string | 否 | — | 教育背景 |
| `tone` | string | 否 | — | 语气 |
| `jdId` | integer(int64) | 否 | — | JD ID |
| `jdText` | string | 否 | — | JD 原文 |

<details><summary>请求示例（按 schema 生成，值需替换）</summary>

```json
{
  "targetRole": "string",
  "years": "string",
  "skills": [
    "string"
  ],
  "highlights": "string",
  "education": "string",
  "tone": "string",
  "jdId": 0,
  "jdText": "string"
}
```

</details>

**响应**

| 状态码 | 数据结构 |
| --- | --- |
| 200 | `ApiResponse<object>` |
| 400 | `ApiResponse<object>` |
| 500 | `ApiResponse<object>` |

### `POST /api/v1/resumes/optimize`

**AI 简历优化（按 body 指定的简历）**

- 鉴权：需登录（Bearer Token）

**请求体**（`application/json`，必填）

| 字段 | 类型 | 必填 | 约束 | 说明 |
| --- | --- | --- | --- | --- |
| `resumeId` | integer(int64) | 否 | — | 简历 ID |
| `title` | string | 否 | — | 标题 |
| `content` | string | 否 | — | 正文内容 |
| `jdId` | integer(int64) | 否 | — | JD ID |
| `jdText` | string | 否 | — | JD 原文 |
| `focus` | string | 否 | — | 重点方向 |

<details><summary>请求示例（按 schema 生成，值需替换）</summary>

```json
{
  "resumeId": 0,
  "title": "string",
  "content": "string",
  "jdId": 0,
  "jdText": "string",
  "focus": "string"
}
```

</details>

**响应**

| 状态码 | 数据结构 |
| --- | --- |
| 200 | `ApiResponse<object>` |
| 400 | `ApiResponse<object>` |
| 500 | `ApiResponse<object>` |

### `POST /api/v1/resumes/polish`

**AI 简历润色**

- 鉴权：需登录（Bearer Token）

**请求体**（`application/json`，必填）

| 字段 | 类型 | 必填 | 约束 | 说明 |
| --- | --- | --- | --- | --- |
| `resumeId` | integer(int64) | 否 | — | 简历 ID |
| `title` | string | 否 | — | 标题 |
| `content` | string | 否 | — | 正文内容 |
| `style` | string | 否 | — | 风格偏好 |
| `length` | string | 否 | — | 篇幅要求 |

<details><summary>请求示例（按 schema 生成，值需替换）</summary>

```json
{
  "resumeId": 0,
  "title": "string",
  "content": "string",
  "style": "string",
  "length": "string"
}
```

</details>

**响应**

| 状态码 | 数据结构 |
| --- | --- |
| 200 | `ApiResponse<object>` |
| 400 | `ApiResponse<object>` |
| 500 | `ApiResponse<object>` |

### `DELETE /api/v1/resumes/{id}`

**删除简历**

- 鉴权：需登录（Bearer Token）

**路径参数**

| 参数 | 类型 | 必填 | 说明 |
| --- | --- | --- | --- |
| `id` | integer(int64) | 是 | 主键 ID |

**响应**

| 状态码 | 数据结构 |
| --- | --- |
| 200 | `ApiResponse<object>` |
| 400 | `ApiResponse<object>` |
| 500 | `ApiResponse<object>` |

### `GET /api/v1/resumes/{id}`

**简历详情**

- 鉴权：需登录（Bearer Token）

**路径参数**

| 参数 | 类型 | 必填 | 说明 |
| --- | --- | --- | --- |
| `id` | integer(int64) | 是 | 主键 ID |

**响应**

| 状态码 | 数据结构 |
| --- | --- |
| 200 | `ApiResponse<object>` |
| 400 | `ApiResponse<object>` |
| 500 | `ApiResponse<object>` |

### `PUT /api/v1/resumes/{id}`

**更新简历标题与正文**

- 鉴权：需登录（Bearer Token）

**路径参数**

| 参数 | 类型 | 必填 | 说明 |
| --- | --- | --- | --- |
| `id` | integer(int64) | 是 | 主键 ID |

**请求体**（`application/json`，必填）

（无结构化字段，类型：object）

<details><summary>请求示例（按 schema 生成，值需替换）</summary>

```json
{}
```

</details>

**响应**

| 状态码 | 数据结构 |
| --- | --- |
| 200 | `ApiResponse<object>` |
| 400 | `ApiResponse<object>` |
| 500 | `ApiResponse<object>` |

### `POST /api/v1/resumes/{id}/optimize`

**针对指定简历做 AI 优化**

路径 id 会覆盖 body 中的 `resumeId`。

- 鉴权：需登录（Bearer Token）

**路径参数**

| 参数 | 类型 | 必填 | 说明 |
| --- | --- | --- | --- |
| `id` | integer(int64) | 是 | 主键 ID |

**请求体**（`application/json`，可选）

| 字段 | 类型 | 必填 | 约束 | 说明 |
| --- | --- | --- | --- | --- |
| `resumeId` | integer(int64) | 否 | — | 简历 ID |
| `title` | string | 否 | — | 标题 |
| `content` | string | 否 | — | 正文内容 |
| `jdId` | integer(int64) | 否 | — | JD ID |
| `jdText` | string | 否 | — | JD 原文 |
| `focus` | string | 否 | — | 重点方向 |

<details><summary>请求示例（按 schema 生成，值需替换）</summary>

```json
{
  "resumeId": 0,
  "title": "string",
  "content": "string",
  "jdId": 0,
  "jdText": "string",
  "focus": "string"
}
```

</details>

**响应**

| 状态码 | 数据结构 |
| --- | --- |
| 200 | `ApiResponse<object>` |
| 400 | `ApiResponse<object>` |
| 500 | `ApiResponse<object>` |

### `POST /api/v1/resumes/{id}/parse`

**解析简历文本为结构化信息（AI）**

- 鉴权：需登录（Bearer Token）

**路径参数**

| 参数 | 类型 | 必填 | 说明 |
| --- | --- | --- | --- |
| `id` | integer(int64) | 是 | 主键 ID |

**响应**

| 状态码 | 数据结构 |
| --- | --- |
| 200 | `ApiResponse<object>` |
| 400 | `ApiResponse<object>` |
| 500 | `ApiResponse<object>` |

### `POST /api/v1/resumes/{id}/polish`

**针对指定简历做 AI 润色**

路径 id 会覆盖 body 中的 `resumeId`。

- 鉴权：需登录（Bearer Token）

**路径参数**

| 参数 | 类型 | 必填 | 说明 |
| --- | --- | --- | --- |
| `id` | integer(int64) | 是 | 主键 ID |

**请求体**（`application/json`，可选）

| 字段 | 类型 | 必填 | 约束 | 说明 |
| --- | --- | --- | --- | --- |
| `resumeId` | integer(int64) | 否 | — | 简历 ID |
| `title` | string | 否 | — | 标题 |
| `content` | string | 否 | — | 正文内容 |
| `style` | string | 否 | — | 风格偏好 |
| `length` | string | 否 | — | 篇幅要求 |

<details><summary>请求示例（按 schema 生成，值需替换）</summary>

```json
{
  "resumeId": 0,
  "title": "string",
  "content": "string",
  "style": "string",
  "length": "string"
}
```

</details>

**响应**

| 状态码 | 数据结构 |
| --- | --- |
| 200 | `ApiResponse<object>` |
| 400 | `ApiResponse<object>` |
| 500 | `ApiResponse<object>` |

<a id="mod-17"></a>

## 17. AI 模拟面试

> 多轮语音/文本面试：会话生命周期、SSE 事件流、报告导出，以及可选的 WebRTC 实时链路。

`interview-controller` · 共 14 个接口

| 方法 | 路径 | 说明 | 鉴权 |
| --- | --- | --- | --- |
| GET | `/api/v1/interviews` | 我的模拟面试会话列表 | 需登录（Bearer Token） |
| POST | `/api/v1/interviews` | 发起模拟面试 | 需登录（Bearer Token） |
| DELETE | `/api/v1/interviews/{id}` | 删除自有会话 | 需登录（Bearer Token） |
| GET | `/api/v1/interviews/{id}` | 打开会话详情（当前题目与进度） | 需登录（Bearer Token） |
| POST | `/api/v1/interviews/{id}/answer` | 提交回答 | 需登录（Bearer Token） |
| GET | `/api/v1/interviews/{id}/events` | SSE 订阅会话事件流 | 需登录（Bearer Token） |
| POST | `/api/v1/interviews/{id}/export` | 导出面试报告 | 需登录（Bearer Token） |
| POST | `/api/v1/interviews/{id}/finish` | 结束面试并结算评分 | 需登录（Bearer Token） |
| GET | `/api/v1/interviews/{id}/question-audio` | 获取当前问题语音（audio/mpeg） | 需登录（Bearer Token） |
| GET | `/api/v1/interviews/{id}/report` | 面试报告（总分与各维度得分） | 需登录（Bearer Token） |
| GET | `/api/v1/interviews/{id}/rtc` | WebRTC / SFU 连接状态 | 需登录（Bearer Token） |
| POST | `/api/v1/interviews/{id}/rtc/sfu-token` | 签发 LiveKit 入房 Token | 需登录（Bearer Token） |
| POST | `/api/v1/interviews/{id}/rtc/signal` | 上报 WebRTC 信令（offer/answer/ice/join/leave） | 需登录（Bearer Token） |
| POST | `/api/v1/interviews/{id}/voice` | 上传语音并转写（multipart） | 需登录（Bearer Token） |

### `GET /api/v1/interviews`

**我的模拟面试会话列表**

- 鉴权：需登录（Bearer Token）

**查询参数**

| 参数 | 类型 | 必填 | 约束 | 说明 |
| --- | --- | --- | --- | --- |
| `limit` | integer(int32) | 否 | 默认 `20` | — |

**响应**

| 状态码 | 数据结构 |
| --- | --- |
| 200 | `ApiResponse<object>` |
| 400 | `ApiResponse<object>` |
| 500 | `ApiResponse<object>` |

### `POST /api/v1/interviews`

**发起模拟面试**

需指定岗位/方向、时长等参数，创建后进入第一题。

- 鉴权：需登录（Bearer Token）

**请求体**（`application/json`，必填）

| 字段 | 类型 | 必填 | 约束 | 说明 |
| --- | --- | --- | --- | --- |
| `targetRole` | string | 否 | — | 目标岗位 / 方向 |
| `difficulty` | string | 否 | — | 难度（EASY / MEDIUM / HARD） |
| `topic` | string | 否 | — | 话题 / 题目主题 |
| `persona` | string | 否 | — | 面试官人设 |

<details><summary>请求示例（按 schema 生成，值需替换）</summary>

```json
{
  "targetRole": "string",
  "difficulty": "string",
  "topic": "string",
  "persona": "string"
}
```

</details>

**响应**

| 状态码 | 数据结构 |
| --- | --- |
| 200 | `ApiResponse<SessionView>` |
| 400 | `ApiResponse<object>` |
| 500 | `ApiResponse<object>` |

### `DELETE /api/v1/interviews/{id}`

**删除自有会话**

- 鉴权：需登录（Bearer Token）

**路径参数**

| 参数 | 类型 | 必填 | 说明 |
| --- | --- | --- | --- |
| `id` | integer(int64) | 是 | 主键 ID |

**响应**

| 状态码 | 数据结构 |
| --- | --- |
| 200 | `ApiResponse<object>` |
| 400 | `ApiResponse<object>` |
| 500 | `ApiResponse<object>` |

### `GET /api/v1/interviews/{id}`

**打开会话详情（当前题目与进度）**

- 鉴权：需登录（Bearer Token）

**路径参数**

| 参数 | 类型 | 必填 | 说明 |
| --- | --- | --- | --- |
| `id` | integer(int64) | 是 | 主键 ID |

**响应**

| 状态码 | 数据结构 |
| --- | --- |
| 200 | `ApiResponse<SessionView>` |
| 400 | `ApiResponse<object>` |
| 500 | `ApiResponse<object>` |

### `POST /api/v1/interviews/{id}/answer`

**提交回答**

文本回答传 `answer`；已上传语音时传 `audioUri`。

- 鉴权：需登录（Bearer Token）

**路径参数**

| 参数 | 类型 | 必填 | 说明 |
| --- | --- | --- | --- |
| `id` | integer(int64) | 是 | 主键 ID |

**请求体**（`application/json`，必填）

（无结构化字段，类型：object）

<details><summary>请求示例（按 schema 生成，值需替换）</summary>

```json
{}
```

</details>

**响应**

| 状态码 | 数据结构 |
| --- | --- |
| 200 | `ApiResponse<SessionView>` |
| 400 | `ApiResponse<object>` |
| 500 | `ApiResponse<object>` |

### `GET /api/v1/interviews/{id}/events`

**SSE 订阅会话事件流**

`text/event-stream`，前端优先用 SSE，失败时回退同步接口。

- 鉴权：需登录（Bearer Token）

**路径参数**

| 参数 | 类型 | 必填 | 说明 |
| --- | --- | --- | --- |
| `id` | integer(int64) | 是 | 主键 ID |

**响应**

| 状态码 | 数据结构 |
| --- | --- |
| 200 | `SseEmitter` |
| 400 | `ApiResponse<object>` |
| 500 | `ApiResponse<object>` |

### `POST /api/v1/interviews/{id}/export`

**导出面试报告**

- 鉴权：需登录（Bearer Token）

**路径参数**

| 参数 | 类型 | 必填 | 说明 |
| --- | --- | --- | --- |
| `id` | integer(int64) | 是 | 主键 ID |

**响应**

| 状态码 | 数据结构 |
| --- | --- |
| 200 | `ApiResponse<ExportResult>` |
| 400 | `ApiResponse<object>` |
| 500 | `ApiResponse<object>` |

### `POST /api/v1/interviews/{id}/finish`

**结束面试并结算评分**

- 鉴权：需登录（Bearer Token）

**路径参数**

| 参数 | 类型 | 必填 | 说明 |
| --- | --- | --- | --- |
| `id` | integer(int64) | 是 | 主键 ID |

**响应**

| 状态码 | 数据结构 |
| --- | --- |
| 200 | `ApiResponse<SessionView>` |
| 400 | `ApiResponse<object>` |
| 500 | `ApiResponse<object>` |

### `GET /api/v1/interviews/{id}/question-audio`

**获取当前问题语音（audio/mpeg）**

返回音频流，`Cache-Control: private, max-age=300`；无可合成文本时降级。

- 鉴权：需登录（Bearer Token）

**路径参数**

| 参数 | 类型 | 必填 | 说明 |
| --- | --- | --- | --- |
| `id` | integer(int64) | 是 | 主键 ID |

**查询参数**

| 参数 | 类型 | 必填 | 约束 | 说明 |
| --- | --- | --- | --- | --- |
| `text` | string | 否 | — | — |

**响应**

| 状态码 | 数据结构 |
| --- | --- |
| 200 | string(byte) |
| 400 | `ApiResponse<object>` |
| 500 | `ApiResponse<object>` |

### `GET /api/v1/interviews/{id}/report`

**面试报告（总分与各维度得分）**

- 鉴权：需登录（Bearer Token）

**路径参数**

| 参数 | 类型 | 必填 | 说明 |
| --- | --- | --- | --- |
| `id` | integer(int64) | 是 | 主键 ID |

**响应**

| 状态码 | 数据结构 |
| --- | --- |
| 200 | `ApiResponse<ReportView>` |
| 400 | `ApiResponse<object>` |
| 500 | `ApiResponse<object>` |

### `GET /api/v1/interviews/{id}/rtc`

**WebRTC / SFU 连接状态**

- 鉴权：需登录（Bearer Token）

**路径参数**

| 参数 | 类型 | 必填 | 说明 |
| --- | --- | --- | --- |
| `id` | integer(int64) | 是 | 主键 ID |

**响应**

| 状态码 | 数据结构 |
| --- | --- |
| 200 | `ApiResponse<object>` |
| 400 | `ApiResponse<object>` |
| 500 | `ApiResponse<object>` |

### `POST /api/v1/interviews/{id}/rtc/sfu-token`

**签发 LiveKit 入房 Token**

未配置 SFU 时返回 4xx。

- 鉴权：需登录（Bearer Token）

**路径参数**

| 参数 | 类型 | 必填 | 说明 |
| --- | --- | --- | --- |
| `id` | integer(int64) | 是 | 主键 ID |

**响应**

| 状态码 | 数据结构 |
| --- | --- |
| 200 | `ApiResponse<object>` |
| 400 | `ApiResponse<object>` |
| 500 | `ApiResponse<object>` |

### `POST /api/v1/interviews/{id}/rtc/signal`

**上报 WebRTC 信令（offer/answer/ice/join/leave）**

经 SSE 事件 `rtc` 广播，无 SFU 时使用。

- 鉴权：需登录（Bearer Token）

**路径参数**

| 参数 | 类型 | 必填 | 说明 |
| --- | --- | --- | --- |
| `id` | integer(int64) | 是 | 主键 ID |

**请求体**（`application/json`，必填）

| 字段 | 类型 | 必填 | 约束 | 说明 |
| --- | --- | --- | --- | --- |
| `type` | string | 否 | — | 类型 |
| `role` | string | 否 | — | 角色（USER / ADMIN / CONTENT_OPS） |
| `sdp` | string | 否 | — | WebRTC SDP 描述 |
| `sdpType` | string | 否 | — | SDP 类型（offer / answer） |
| `candidate` | object | 否 | — | ICE candidate |

<details><summary>请求示例（按 schema 生成，值需替换）</summary>

```json
{
  "type": "string",
  "role": "string",
  "sdp": "string",
  "sdpType": "string",
  "candidate": {}
}
```

</details>

**响应**

| 状态码 | 数据结构 |
| --- | --- |
| 200 | `ApiResponse<object>` |
| 400 | `ApiResponse<object>` |
| 500 | `ApiResponse<object>` |

### `POST /api/v1/interviews/{id}/voice`

**上传语音并转写（multipart）**

`multipart/form-data`，表单字段名 `file`，返回转写文本与存储结果。

- 鉴权：需登录（Bearer Token）

**路径参数**

| 参数 | 类型 | 必填 | 说明 |
| --- | --- | --- | --- |
| `id` | integer(int64) | 是 | 主键 ID |

**请求体**（`multipart/form-data`，可选）

| 字段 | 类型 | 必填 | 约束 | 说明 |
| --- | --- | --- | --- | --- |
| `file` | string(binary) | 是 | — | — |

**响应**

| 状态码 | 数据结构 |
| --- | --- |
| 200 | `ApiResponse<VoiceUploadResult>` |
| 400 | `ApiResponse<object>` |
| 500 | `ApiResponse<object>` |

<a id="mod-18"></a>

## 18. 用户反馈

> 用户提交反馈与查询自己的反馈；处理状态由后台接口流转。

`feedback-controller` · 共 2 个接口

| 方法 | 路径 | 说明 | 鉴权 |
| --- | --- | --- | --- |
| POST | `/api/v1/feedback` | 提交用户反馈 | 需登录（Bearer Token） |
| GET | `/api/v1/feedback/mine` | 我的反馈列表（含处理状态） | 需登录（Bearer Token） |

### `POST /api/v1/feedback`

**提交用户反馈**

- 鉴权：需登录（Bearer Token）

**请求体**（`application/json`，必填）

（无结构化字段，类型：object）

<details><summary>请求示例（按 schema 生成，值需替换）</summary>

```json
{}
```

</details>

**响应**

| 状态码 | 数据结构 |
| --- | --- |
| 200 | `ApiResponse<object>` |
| 400 | `ApiResponse<object>` |
| 500 | `ApiResponse<object>` |

### `GET /api/v1/feedback/mine`

**我的反馈列表（含处理状态）**

- 鉴权：需登录（Bearer Token）

**响应**

| 状态码 | 数据结构 |
| --- | --- |
| 200 | `ApiResponse<object>` |
| 400 | `ApiResponse<object>` |
| 500 | `ApiResponse<object>` |

<a id="mod-19"></a>

## 19. 用户端设置

> 目前仅 AI 模型自定义（OpenAI 兼容接口）。配置按用户生效，`apiKey` 只写不读。

`settings-controller` · 共 4 个接口

| 方法 | 路径 | 说明 | 鉴权 |
| --- | --- | --- | --- |
| GET | `/api/v1/settings/ai-model` | 读取当前 AI 模型配置 | 需登录（Bearer Token） |
| PUT | `/api/v1/settings/ai-model` | 保存 AI 模型配置（OpenAI 兼容） | 需登录（Bearer Token） |
| POST | `/api/v1/settings/ai-model/reset` | 清除自定义配置，回到服务端默认 | 需登录（Bearer Token） |
| POST | `/api/v1/settings/ai-model/test` | 用当前配置发一次极短补全，验证连通性 | 需登录（Bearer Token） |

### `GET /api/v1/settings/ai-model`

**读取当前 AI 模型配置**

`apiKey` 只返回是否已设置，不回显明文。

- 鉴权：需登录（Bearer Token）

**响应**

| 状态码 | 数据结构 |
| --- | --- |
| 200 | `ApiResponse<object>` |
| 400 | `ApiResponse<object>` |
| 500 | `ApiResponse<object>` |

### `PUT /api/v1/settings/ai-model`

**保存 AI 模型配置（OpenAI 兼容）**

`baseUrl` 必须 http(s) 开头，`model` 不超过 128 字符。

- 鉴权：需登录（Bearer Token）

**请求体**（`application/json`，必填）

| 字段 | 类型 | 必填 | 约束 | 说明 |
| --- | --- | --- | --- | --- |
| `enabled` | boolean | 否 | — | 是否启用 |
| `baseUrl` | string | 否 | — | OpenAI 兼容接口基址 |
| `model` | string | 否 | — | 模型名称 |
| `apiKey` | string | 否 | — | API 密钥（只写不读） |

<details><summary>请求示例（按 schema 生成，值需替换）</summary>

```json
{
  "enabled": true,
  "baseUrl": "string",
  "model": "string",
  "apiKey": "string"
}
```

</details>

**响应**

| 状态码 | 数据结构 |
| --- | --- |
| 200 | `ApiResponse<object>` |
| 400 | `ApiResponse<object>` |
| 500 | `ApiResponse<object>` |

### `POST /api/v1/settings/ai-model/reset`

**清除自定义配置，回到服务端默认**

- 鉴权：需登录（Bearer Token）

**响应**

| 状态码 | 数据结构 |
| --- | --- |
| 200 | `ApiResponse<object>` |
| 400 | `ApiResponse<object>` |
| 500 | `ApiResponse<object>` |

### `POST /api/v1/settings/ai-model/test`

**用当前配置发一次极短补全，验证连通性**

不可用时返回 `{ok:false, message}` 而不是报错，便于前端就地提示。

- 鉴权：需登录（Bearer Token）

**响应**

| 状态码 | 数据结构 |
| --- | --- |
| 200 | `ApiResponse<object>` |
| 400 | `ApiResponse<object>` |
| 500 | `ApiResponse<object>` |

<a id="mod-20"></a>

## 20. 后台运营

> 内容生产与运营支撑：分类/课时/题目的审核发布流、检索重建、审计与系统状态。全部接口要求 ADMIN 或 CONTENT_OPS 角色。

`admin-controller` · 共 39 个接口

| 方法 | 路径 | 说明 | 鉴权 |
| --- | --- | --- | --- |
| GET | `/api/v1/admin/ai-call-logs` | 最近 AI 调用日志 | 需登录（ADMIN / CONTENT_OPS） |
| GET | `/api/v1/admin/ai-status` | 各 LLM Provider 可用性状态 | 需登录（ADMIN / CONTENT_OPS） |
| GET | `/api/v1/admin/audit-logs` | 最近审计日志 | 需登录（ADMIN / CONTENT_OPS） |
| GET | `/api/v1/admin/categories` | 后台分类列表（含隐藏项） | 需登录（ADMIN / CONTENT_OPS） |
| POST | `/api/v1/admin/categories` | 新建内容分类 | 需登录（ADMIN / CONTENT_OPS） |
| PUT | `/api/v1/admin/categories/{id}` | 更新分类信息与排序 | 需登录（ADMIN / CONTENT_OPS） |
| POST | `/api/v1/admin/categories/{id}/move` | 分类排序上移/下移 | 需登录（ADMIN / CONTENT_OPS） |
| POST | `/api/v1/admin/categories/{id}/visibility` | 设置分类是否对前台可见 | 需登录（ADMIN / CONTENT_OPS） |
| GET | `/api/v1/admin/content/link-check` | 最近一次链接巡检结果 | 需登录（ADMIN / CONTENT_OPS） |
| POST | `/api/v1/admin/content/link-check` | 触发内容外链有效性巡检 | 需登录（ADMIN / CONTENT_OPS） |
| GET | `/api/v1/admin/dashboard` | 运营看板汇总（内容 / 用户 / 判题核心指标） | 需登录（ADMIN / CONTENT_OPS） |
| GET | `/api/v1/admin/feedback` | 全部用户反馈列表 | 需登录（ADMIN / CONTENT_OPS） |
| POST | `/api/v1/admin/feedback/{id}/status` | 更新反馈处理状态 | 需登录（ADMIN / CONTENT_OPS） |
| GET | `/api/v1/admin/growth/actions` | 成长值行为配置列表 | 需登录（ADMIN / CONTENT_OPS） |
| PUT | `/api/v1/admin/growth/actions/{actionCode}` | 修改成长值行为配置 | 需登录（ADMIN / CONTENT_OPS） |
| GET | `/api/v1/admin/lessons` | 课时列表，可按审核状态筛选 | 需登录（ADMIN / CONTENT_OPS） |
| POST | `/api/v1/admin/lessons` | 新建课时草稿 | 需登录（ADMIN / CONTENT_OPS） |
| GET | `/api/v1/admin/lessons/{id}` | 课时详情（正文块 + 审核信息） | 需登录（ADMIN / CONTENT_OPS） |
| PUT | `/api/v1/admin/lessons/{id}` | 覆盖更新课时正文与元信息 | 需登录（ADMIN / CONTENT_OPS） |
| POST | `/api/v1/admin/lessons/{id}/publish` | 审核通过并发布 | 需登录（ADMIN / CONTENT_OPS） |
| POST | `/api/v1/admin/lessons/{id}/reject` | 审核驳回 | 需登录（ADMIN / CONTENT_OPS） |
| POST | `/api/v1/admin/lessons/{id}/submit-review` | 提交课时进入审核 | 需登录（ADMIN / CONTENT_OPS） |
| POST | `/api/v1/admin/lessons/{id}/unpublish` | 下线已发布课时 | 需登录（ADMIN / CONTENT_OPS） |
| GET | `/api/v1/admin/problems` | 题目列表，可按状态筛选 | 需登录（ADMIN / CONTENT_OPS） |
| POST | `/api/v1/admin/problems` | 新建题目草稿 | 需登录（ADMIN / CONTENT_OPS） |
| POST | `/api/v1/admin/problems/import` | 题库 JSON 批量导入为草稿 | 需登录（ADMIN / CONTENT_OPS） |
| PUT | `/api/v1/admin/problems/{id}` | 更新题目（含测试用例） | 需登录（ADMIN / CONTENT_OPS） |
| POST | `/api/v1/admin/problems/{id}/publish` | 题目发布 | 需登录（ADMIN / CONTENT_OPS） |
| POST | `/api/v1/admin/problems/{id}/reject` | 题目驳回 | 需登录（ADMIN / CONTENT_OPS） |
| POST | `/api/v1/admin/problems/{id}/submit-review` | 题目提交审核 | 需登录（ADMIN / CONTENT_OPS） |
| GET | `/api/v1/admin/problems/{id}/test-cases` | 查看题目全部测试用例 | 需登录（ADMIN / CONTENT_OPS） |
| POST | `/api/v1/admin/retention/cleanup` | 立即执行一次数据清理 | 需登录（ADMIN / CONTENT_OPS） |
| GET | `/api/v1/admin/retention/status` | 数据保留策略与最近清理状态 | 需登录（ADMIN / CONTENT_OPS） |
| POST | `/api/v1/admin/search/embeddings/reindex` | 全量重建内容向量索引 | 需登录（ADMIN / CONTENT_OPS） |
| GET | `/api/v1/admin/search/embeddings/status` | 内容向量索引状态 | 需登录（ADMIN / CONTENT_OPS） |
| POST | `/api/v1/admin/search/reindex` | 全量重建搜索索引 | 需登录（ADMIN / CONTENT_OPS） |
| GET | `/api/v1/admin/search/status` | 搜索后端（Elasticsearch）状态 | 需登录（ADMIN / CONTENT_OPS） |
| GET | `/api/v1/admin/system-status` | 依赖组件运行状态（数据库 / 消息队列 / 搜索等） | 需登录（ADMIN / CONTENT_OPS） |
| GET | `/api/v1/admin/users` | 用户列表（运营视角） | 需登录（ADMIN / CONTENT_OPS） |

### `GET /api/v1/admin/ai-call-logs`

**最近 AI 调用日志**

`limit` 默认 50。

- 鉴权：需登录（ADMIN / CONTENT_OPS）

**查询参数**

| 参数 | 类型 | 必填 | 约束 | 说明 |
| --- | --- | --- | --- | --- |
| `limit` | integer(int32) | 否 | 默认 `50` | — |

**响应**

| 状态码 | 数据结构 |
| --- | --- |
| 200 | `ApiResponse<object>` |
| 400 | `ApiResponse<object>` |
| 500 | `ApiResponse<object>` |

### `GET /api/v1/admin/ai-status`

**各 LLM Provider 可用性状态**

- 鉴权：需登录（ADMIN / CONTENT_OPS）

**响应**

| 状态码 | 数据结构 |
| --- | --- |
| 200 | `ApiResponse<object>` |
| 400 | `ApiResponse<object>` |
| 500 | `ApiResponse<object>` |

### `GET /api/v1/admin/audit-logs`

**最近审计日志**

`limit` 默认 50。

- 鉴权：需登录（ADMIN / CONTENT_OPS）

**查询参数**

| 参数 | 类型 | 必填 | 约束 | 说明 |
| --- | --- | --- | --- | --- |
| `limit` | integer(int32) | 否 | 默认 `50` | — |

**响应**

| 状态码 | 数据结构 |
| --- | --- |
| 200 | `ApiResponse<object>` |
| 400 | `ApiResponse<object>` |
| 500 | `ApiResponse<object>` |

### `GET /api/v1/admin/categories`

**后台分类列表（含隐藏项）**

- 鉴权：需登录（ADMIN / CONTENT_OPS）

**响应**

| 状态码 | 数据结构 |
| --- | --- |
| 200 | `ApiResponse<object>` |
| 400 | `ApiResponse<object>` |
| 500 | `ApiResponse<object>` |

### `POST /api/v1/admin/categories`

**新建内容分类**

返回 `{id}`。

- 鉴权：需登录（ADMIN / CONTENT_OPS）

**请求体**（`application/json`，必填）

| 字段 | 类型 | 必填 | 约束 | 说明 |
| --- | --- | --- | --- | --- |
| `code` | string | 否 | — | 业务状态码，0 为成功 |
| `name` | string | 否 | — | 名称 |
| `description` | string | 否 | — | 描述 |
| `sortOrder` | integer(int32) | 否 | — | 排序序号，升序排列 |
| `visible` | boolean | 否 | — | 是否对前台可见 |

<details><summary>请求示例（按 schema 生成，值需替换）</summary>

```json
{
  "code": "string",
  "name": "string",
  "description": "string",
  "sortOrder": 0,
  "visible": true
}
```

</details>

**响应**

| 状态码 | 数据结构 |
| --- | --- |
| 200 | `ApiResponse<object>` |
| 400 | `ApiResponse<object>` |
| 500 | `ApiResponse<object>` |

### `PUT /api/v1/admin/categories/{id}`

**更新分类信息与排序**

- 鉴权：需登录（ADMIN / CONTENT_OPS）

**路径参数**

| 参数 | 类型 | 必填 | 说明 |
| --- | --- | --- | --- |
| `id` | integer(int64) | 是 | 主键 ID |

**请求体**（`application/json`，必填）

| 字段 | 类型 | 必填 | 约束 | 说明 |
| --- | --- | --- | --- | --- |
| `code` | string | 否 | — | 业务状态码，0 为成功 |
| `name` | string | 否 | — | 名称 |
| `description` | string | 否 | — | 描述 |
| `sortOrder` | integer(int32) | 否 | — | 排序序号，升序排列 |
| `visible` | boolean | 否 | — | 是否对前台可见 |

<details><summary>请求示例（按 schema 生成，值需替换）</summary>

```json
{
  "code": "string",
  "name": "string",
  "description": "string",
  "sortOrder": 0,
  "visible": true
}
```

</details>

**响应**

| 状态码 | 数据结构 |
| --- | --- |
| 200 | `ApiResponse<object>` |
| 400 | `ApiResponse<object>` |
| 500 | `ApiResponse<object>` |

### `POST /api/v1/admin/categories/{id}/move`

**分类排序上移/下移**

body：`direction` 取 `up` / `down`，缺省 `down`。

- 鉴权：需登录（ADMIN / CONTENT_OPS）

**路径参数**

| 参数 | 类型 | 必填 | 说明 |
| --- | --- | --- | --- |
| `id` | integer(int64) | 是 | 主键 ID |

**请求体**（`application/json`，必填）

（无结构化字段，类型：object）

<details><summary>请求示例（按 schema 生成，值需替换）</summary>

```json
{}
```

</details>

**响应**

| 状态码 | 数据结构 |
| --- | --- |
| 200 | `ApiResponse<object>` |
| 400 | `ApiResponse<object>` |
| 500 | `ApiResponse<object>` |

### `POST /api/v1/admin/categories/{id}/visibility`

**设置分类是否对前台可见**

body：`{"visible": true}`。

- 鉴权：需登录（ADMIN / CONTENT_OPS）

**路径参数**

| 参数 | 类型 | 必填 | 说明 |
| --- | --- | --- | --- |
| `id` | integer(int64) | 是 | 主键 ID |

**请求体**（`application/json`，必填）

（无结构化字段，类型：object）

<details><summary>请求示例（按 schema 生成，值需替换）</summary>

```json
{}
```

</details>

**响应**

| 状态码 | 数据结构 |
| --- | --- |
| 200 | `ApiResponse<object>` |
| 400 | `ApiResponse<object>` |
| 500 | `ApiResponse<object>` |

### `GET /api/v1/admin/content/link-check`

**最近一次链接巡检结果**

`limit` 默认 50。

- 鉴权：需登录（ADMIN / CONTENT_OPS）

**查询参数**

| 参数 | 类型 | 必填 | 约束 | 说明 |
| --- | --- | --- | --- | --- |
| `limit` | integer(int32) | 否 | 默认 `50` | — |

**响应**

| 状态码 | 数据结构 |
| --- | --- |
| 200 | `ApiResponse<object>` |
| 400 | `ApiResponse<object>` |
| 500 | `ApiResponse<object>` |

### `POST /api/v1/admin/content/link-check`

**触发内容外链有效性巡检**

`limit` 默认 80，控制单次巡检条数。

- 鉴权：需登录（ADMIN / CONTENT_OPS）

**查询参数**

| 参数 | 类型 | 必填 | 约束 | 说明 |
| --- | --- | --- | --- | --- |
| `limit` | integer(int32) | 否 | 默认 `80` | — |

**响应**

| 状态码 | 数据结构 |
| --- | --- |
| 200 | `ApiResponse<object>` |
| 400 | `ApiResponse<object>` |
| 500 | `ApiResponse<object>` |

### `GET /api/v1/admin/dashboard`

**运营看板汇总（内容 / 用户 / 判题核心指标）**

- 鉴权：需登录（ADMIN / CONTENT_OPS）

**响应**

| 状态码 | 数据结构 |
| --- | --- |
| 200 | `ApiResponse<object>` |
| 400 | `ApiResponse<object>` |
| 500 | `ApiResponse<object>` |

### `GET /api/v1/admin/feedback`

**全部用户反馈列表（带状态筛选与统计）**

`limit` 默认 100，上限 200；`status` / `category` / `q` 均可选，非法枚举值返回 `40000`（不静默当成不筛选）。`q` 同时匹配标题、正文与提交人用户名（忽略大小写）。

- 鉴权：需登录（ADMIN / CONTENT_OPS）

**查询参数**

| 参数 | 类型 | 必填 | 约束 | 说明 |
| --- | --- | --- | --- | --- |
| `limit` | integer(int32) | 否 | 默认 `100`，上限 `200` | 返回条数 |
| `status` | string | 否 | `OPEN` / `DONE` / `IGNORED` | 按处理状态筛选 |
| `category` | string | 否 | `BUG` / `FEATURE` / `CONTENT` / `ACCOUNT` / `OTHER` | 按分类筛选 |
| `q` | string | 否 | — | 关键词，匹配标题 / 正文 / 用户名 |

**响应** `data`：

| 字段 | 类型 | 说明 |
| --- | --- | --- |
| `items` | array | 反馈数组（`id` / `userId` / `username` / `displayName` / `category` / `title` / `bodyMd` / `contact` / `status` / `createdAt`），按 `id` 倒序 |
| `counts.all` | integer | 反馈总数（始终是全库口径，不随筛选变化） |
| `counts.open` / `counts.done` / `counts.ignored` | integer | 各状态条数 |

**响应**

| 状态码 | 数据结构 |
| --- | --- |
| 200 | `ApiResponse<object>` |
| 400 | `ApiResponse<object>` |
| 500 | `ApiResponse<object>` |

### `POST /api/v1/admin/feedback/{id}/status`

**更新反馈处理状态**

body.status 缺省 `DONE`，同时写审计日志。

- 鉴权：需登录（ADMIN / CONTENT_OPS）

**路径参数**

| 参数 | 类型 | 必填 | 说明 |
| --- | --- | --- | --- |
| `id` | integer(int64) | 是 | 主键 ID |

**请求体**（`application/json`，必填）

（无结构化字段，类型：object）

<details><summary>请求示例（按 schema 生成，值需替换）</summary>

```json
{}
```

</details>

**响应**

| 状态码 | 数据结构 |
| --- | --- |
| 200 | `ApiResponse<object>` |
| 400 | `ApiResponse<object>` |
| 500 | `ApiResponse<object>` |

### `GET /api/v1/admin/growth/actions`

**成长值行为配置列表**

- 鉴权：需登录（ADMIN / CONTENT_OPS）

**响应**

| 状态码 | 数据结构 |
| --- | --- |
| 200 | `ApiResponse<object>` |
| 400 | `ApiResponse<object>` |
| 500 | `ApiResponse<object>` |

### `PUT /api/v1/admin/growth/actions/{actionCode}`

**修改成长值行为配置**

可选字段：`points`、`enabled`、`label`。

- 鉴权：需登录（ADMIN / CONTENT_OPS）

**路径参数**

| 参数 | 类型 | 必填 | 说明 |
| --- | --- | --- | --- |
| `actionCode` | string | 是 | — |

**请求体**（`application/json`，必填）

（无结构化字段，类型：object）

<details><summary>请求示例（按 schema 生成，值需替换）</summary>

```json
{}
```

</details>

**响应**

| 状态码 | 数据结构 |
| --- | --- |
| 200 | `ApiResponse<object>` |
| 400 | `ApiResponse<object>` |
| 500 | `ApiResponse<object>` |

### `GET /api/v1/admin/lessons`

**课时列表，可按审核状态筛选**

- 鉴权：需登录（ADMIN / CONTENT_OPS）

**查询参数**

| 参数 | 类型 | 必填 | 约束 | 说明 |
| --- | --- | --- | --- | --- |
| `status` | string | 否 | — | 状态（取值见各接口说明） |

**响应**

| 状态码 | 数据结构 |
| --- | --- |
| 200 | `ApiResponse<object>` |
| 400 | `ApiResponse<object>` |
| 500 | `ApiResponse<object>` |

### `POST /api/v1/admin/lessons`

**新建课时草稿**

返回 `{lessonId}`。

- 鉴权：需登录（ADMIN / CONTENT_OPS）

**请求体**（`application/json`，必填）

| 字段 | 类型 | 必填 | 约束 | 说明 |
| --- | --- | --- | --- | --- |
| `courseId` | integer(int64) | 否 | — | 课程 ID |
| `slug` | string | 否 | — | URL 友好标识，全局唯一 |
| `title` | string | 否 | — | 标题 |
| `sourceUrl` | string | 否 | — | 内容来源链接 |
| `licenseInfo` | string | 否 | — | 版权 / 授权信息 |
| `contentVersion` | string | 否 | — | 内容版本号，用于乐观锁 |
| `bodyMd` | string | 否 | — | Markdown 正文 |

<details><summary>请求示例（按 schema 生成，值需替换）</summary>

```json
{
  "courseId": 0,
  "slug": "string",
  "title": "string",
  "sourceUrl": "string",
  "licenseInfo": "string",
  "contentVersion": "string",
  "bodyMd": "string"
}
```

</details>

**响应**

| 状态码 | 数据结构 |
| --- | --- |
| 200 | `ApiResponse<object>` |
| 400 | `ApiResponse<object>` |
| 500 | `ApiResponse<object>` |

### `GET /api/v1/admin/lessons/{id}`

**课时详情（正文块 + 审核信息）**

- 鉴权：需登录（ADMIN / CONTENT_OPS）

**路径参数**

| 参数 | 类型 | 必填 | 说明 |
| --- | --- | --- | --- |
| `id` | integer(int64) | 是 | 主键 ID |

**响应**

| 状态码 | 数据结构 |
| --- | --- |
| 200 | `ApiResponse<object>` |
| 400 | `ApiResponse<object>` |
| 500 | `ApiResponse<object>` |

### `PUT /api/v1/admin/lessons/{id}`

**覆盖更新课时正文与元信息**

- 鉴权：需登录（ADMIN / CONTENT_OPS）

**路径参数**

| 参数 | 类型 | 必填 | 说明 |
| --- | --- | --- | --- |
| `id` | integer(int64) | 是 | 主键 ID |

**请求体**（`application/json`，必填）

| 字段 | 类型 | 必填 | 约束 | 说明 |
| --- | --- | --- | --- | --- |
| `title` | string | 否 | — | 标题 |
| `sourceUrl` | string | 否 | — | 内容来源链接 |
| `licenseInfo` | string | 否 | — | 版权 / 授权信息 |
| `contentVersion` | string | 否 | — | 内容版本号，用于乐观锁 |
| `bodyMd` | string | 否 | — | Markdown 正文 |
| `blocks` | array<`BlockInput`> | 否 | — | 内容块列表 |

<details><summary>请求示例（按 schema 生成，值需替换）</summary>

```json
{
  "title": "string",
  "sourceUrl": "string",
  "licenseInfo": "string",
  "contentVersion": "string",
  "bodyMd": "string",
  "blocks": [
    {}
  ]
}
```

</details>

**响应**

| 状态码 | 数据结构 |
| --- | --- |
| 200 | `ApiResponse<object>` |
| 400 | `ApiResponse<object>` |
| 500 | `ApiResponse<object>` |

### `POST /api/v1/admin/lessons/{id}/publish`

**审核通过并发布**

body.reviewer 为审核人，缺省 `admin`。

- 鉴权：需登录（ADMIN / CONTENT_OPS）

**路径参数**

| 参数 | 类型 | 必填 | 说明 |
| --- | --- | --- | --- |
| `id` | integer(int64) | 是 | 主键 ID |

**请求体**（`application/json`，必填）

（无结构化字段，类型：object）

<details><summary>请求示例（按 schema 生成，值需替换）</summary>

```json
{}
```

</details>

**响应**

| 状态码 | 数据结构 |
| --- | --- |
| 200 | `ApiResponse<object>` |
| 400 | `ApiResponse<object>` |
| 500 | `ApiResponse<object>` |

### `POST /api/v1/admin/lessons/{id}/reject`

**审核驳回**

body.reason 为驳回原因，可空。

- 鉴权：需登录（ADMIN / CONTENT_OPS）

**路径参数**

| 参数 | 类型 | 必填 | 说明 |
| --- | --- | --- | --- |
| `id` | integer(int64) | 是 | 主键 ID |

**响应**

| 状态码 | 数据结构 |
| --- | --- |
| 200 | `ApiResponse<object>` |
| 400 | `ApiResponse<object>` |
| 500 | `ApiResponse<object>` |

### `POST /api/v1/admin/lessons/{id}/submit-review`

**提交课时进入审核**

- 鉴权：需登录（ADMIN / CONTENT_OPS）

**路径参数**

| 参数 | 类型 | 必填 | 说明 |
| --- | --- | --- | --- |
| `id` | integer(int64) | 是 | 主键 ID |

**响应**

| 状态码 | 数据结构 |
| --- | --- |
| 200 | `ApiResponse<object>` |
| 400 | `ApiResponse<object>` |
| 500 | `ApiResponse<object>` |

### `POST /api/v1/admin/lessons/{id}/unpublish`

**下线已发布课时**

- 鉴权：需登录（ADMIN / CONTENT_OPS）

**路径参数**

| 参数 | 类型 | 必填 | 说明 |
| --- | --- | --- | --- |
| `id` | integer(int64) | 是 | 主键 ID |

**响应**

| 状态码 | 数据结构 |
| --- | --- |
| 200 | `ApiResponse<object>` |
| 400 | `ApiResponse<object>` |
| 500 | `ApiResponse<object>` |

### `GET /api/v1/admin/problems`

**题目列表，可按状态筛选**

- 鉴权：需登录（ADMIN / CONTENT_OPS）

**查询参数**

| 参数 | 类型 | 必填 | 约束 | 说明 |
| --- | --- | --- | --- | --- |
| `status` | string | 否 | — | 状态（取值见各接口说明） |

**响应**

| 状态码 | 数据结构 |
| --- | --- |
| 200 | `ApiResponse<object>` |
| 400 | `ApiResponse<object>` |
| 500 | `ApiResponse<object>` |

### `POST /api/v1/admin/problems`

**新建题目草稿**

返回 `{problemId}`。

- 鉴权：需登录（ADMIN / CONTENT_OPS）

**请求体**（`application/json`，必填）

| 字段 | 类型 | 必填 | 约束 | 说明 |
| --- | --- | --- | --- | --- |
| `slug` | string | 否 | — | URL 友好标识，全局唯一 |
| `title` | string | 否 | — | 标题 |
| `difficulty` | string | 否 | — | 难度（EASY / MEDIUM / HARD） |
| `descriptionMd` | string | 否 | — | Markdown 格式描述 |
| `hintMd` | string | 否 | — | 提示（Markdown） |
| `solutionMd` | string | 否 | — | 题解（Markdown） |
| `timeLimitMs` | integer(int32) | 否 | — | 时间限制（毫秒） |
| `memoryLimitMb` | integer(int32) | 否 | — | 内存限制（MB） |
| `sourceUrl` | string | 否 | — | 内容来源链接 |
| `licenseInfo` | string | 否 | — | 版权 / 授权信息 |
| `contentVersion` | string | 否 | — | 内容版本号，用于乐观锁 |
| `testCases` | array<`TestCaseInput`> | 否 | — | 测试用例列表 |

<details><summary>请求示例（按 schema 生成，值需替换）</summary>

```json
{
  "slug": "string",
  "title": "string",
  "difficulty": "string",
  "descriptionMd": "string",
  "hintMd": "string",
  "solutionMd": "string",
  "timeLimitMs": 0,
  "memoryLimitMb": 0,
  "sourceUrl": "string",
  "licenseInfo": "string",
  "contentVersion": "string",
  "testCases": [
    {}
  ]
}
```

</details>

**响应**

| 状态码 | 数据结构 |
| --- | --- |
| 200 | `ApiResponse<object>` |
| 400 | `ApiResponse<object>` |
| 500 | `ApiResponse<object>` |

### `POST /api/v1/admin/problems/import`

**题库 JSON 批量导入为草稿**

body：`{mode, problems:[...]}`；只建草稿，不直接发布。

- 鉴权：需登录（ADMIN / CONTENT_OPS）

**请求体**（`application/json`，必填）

| 字段 | 类型 | 必填 | 约束 | 说明 |
| --- | --- | --- | --- | --- |
| `mode` | string | 否 | — | 模式标识 |
| `problems` | array<`UpsertProblemRequest`> | 否 | — | 题目列表 |

<details><summary>请求示例（按 schema 生成，值需替换）</summary>

```json
{
  "mode": "string",
  "problems": [
    {}
  ]
}
```

</details>

**响应**

| 状态码 | 数据结构 |
| --- | --- |
| 200 | `ApiResponse<object>` |
| 400 | `ApiResponse<object>` |
| 500 | `ApiResponse<object>` |

### `PUT /api/v1/admin/problems/{id}`

**更新题目（含测试用例）**

- 鉴权：需登录（ADMIN / CONTENT_OPS）

**路径参数**

| 参数 | 类型 | 必填 | 说明 |
| --- | --- | --- | --- |
| `id` | integer(int64) | 是 | 主键 ID |

**请求体**（`application/json`，必填）

| 字段 | 类型 | 必填 | 约束 | 说明 |
| --- | --- | --- | --- | --- |
| `slug` | string | 否 | — | URL 友好标识，全局唯一 |
| `title` | string | 否 | — | 标题 |
| `difficulty` | string | 否 | — | 难度（EASY / MEDIUM / HARD） |
| `descriptionMd` | string | 否 | — | Markdown 格式描述 |
| `hintMd` | string | 否 | — | 提示（Markdown） |
| `solutionMd` | string | 否 | — | 题解（Markdown） |
| `timeLimitMs` | integer(int32) | 否 | — | 时间限制（毫秒） |
| `memoryLimitMb` | integer(int32) | 否 | — | 内存限制（MB） |
| `sourceUrl` | string | 否 | — | 内容来源链接 |
| `licenseInfo` | string | 否 | — | 版权 / 授权信息 |
| `contentVersion` | string | 否 | — | 内容版本号，用于乐观锁 |
| `testCases` | array<`TestCaseInput`> | 否 | — | 测试用例列表 |

<details><summary>请求示例（按 schema 生成，值需替换）</summary>

```json
{
  "slug": "string",
  "title": "string",
  "difficulty": "string",
  "descriptionMd": "string",
  "hintMd": "string",
  "solutionMd": "string",
  "timeLimitMs": 0,
  "memoryLimitMb": 0,
  "sourceUrl": "string",
  "licenseInfo": "string",
  "contentVersion": "string",
  "testCases": [
    {}
  ]
}
```

</details>

**响应**

| 状态码 | 数据结构 |
| --- | --- |
| 200 | `ApiResponse<object>` |
| 400 | `ApiResponse<object>` |
| 500 | `ApiResponse<object>` |

### `POST /api/v1/admin/problems/{id}/publish`

**题目发布**

body.reviewer 为审核人，缺省 `admin`。

- 鉴权：需登录（ADMIN / CONTENT_OPS）

**路径参数**

| 参数 | 类型 | 必填 | 说明 |
| --- | --- | --- | --- |
| `id` | integer(int64) | 是 | 主键 ID |

**请求体**（`application/json`，必填）

（无结构化字段，类型：object）

<details><summary>请求示例（按 schema 生成，值需替换）</summary>

```json
{}
```

</details>

**响应**

| 状态码 | 数据结构 |
| --- | --- |
| 200 | `ApiResponse<object>` |
| 400 | `ApiResponse<object>` |
| 500 | `ApiResponse<object>` |

### `POST /api/v1/admin/problems/{id}/reject`

**题目驳回**

body.reason 为驳回原因。

- 鉴权：需登录（ADMIN / CONTENT_OPS）

**路径参数**

| 参数 | 类型 | 必填 | 说明 |
| --- | --- | --- | --- |
| `id` | integer(int64) | 是 | 主键 ID |

**响应**

| 状态码 | 数据结构 |
| --- | --- |
| 200 | `ApiResponse<object>` |
| 400 | `ApiResponse<object>` |
| 500 | `ApiResponse<object>` |

### `POST /api/v1/admin/problems/{id}/submit-review`

**题目提交审核**

- 鉴权：需登录（ADMIN / CONTENT_OPS）

**路径参数**

| 参数 | 类型 | 必填 | 说明 |
| --- | --- | --- | --- |
| `id` | integer(int64) | 是 | 主键 ID |

**响应**

| 状态码 | 数据结构 |
| --- | --- |
| 200 | `ApiResponse<object>` |
| 400 | `ApiResponse<object>` |
| 500 | `ApiResponse<object>` |

### `GET /api/v1/admin/problems/{id}/test-cases`

**查看题目全部测试用例**

- 鉴权：需登录（ADMIN / CONTENT_OPS）

**路径参数**

| 参数 | 类型 | 必填 | 说明 |
| --- | --- | --- | --- |
| `id` | integer(int64) | 是 | 主键 ID |

**响应**

| 状态码 | 数据结构 |
| --- | --- |
| 200 | `ApiResponse<object>` |
| 400 | `ApiResponse<object>` |
| 500 | `ApiResponse<object>` |

### `POST /api/v1/admin/retention/cleanup`

**立即执行一次数据清理**

- 鉴权：需登录（ADMIN / CONTENT_OPS）

**响应**

| 状态码 | 数据结构 |
| --- | --- |
| 200 | `ApiResponse<object>` |
| 400 | `ApiResponse<object>` |
| 500 | `ApiResponse<object>` |

### `GET /api/v1/admin/retention/status`

**数据保留策略与最近清理状态**

- 鉴权：需登录（ADMIN / CONTENT_OPS）

**响应**

| 状态码 | 数据结构 |
| --- | --- |
| 200 | `ApiResponse<object>` |
| 400 | `ApiResponse<object>` |
| 500 | `ApiResponse<object>` |

### `POST /api/v1/admin/search/embeddings/reindex`

**全量重建内容向量索引**

执行会写审计日志，依赖 Embedding 服务可用。

- 鉴权：需登录（ADMIN / CONTENT_OPS）

**响应**

| 状态码 | 数据结构 |
| --- | --- |
| 200 | `ApiResponse<object>` |
| 400 | `ApiResponse<object>` |
| 500 | `ApiResponse<object>` |

### `GET /api/v1/admin/search/embeddings/status`

**内容向量索引状态**

- 鉴权：需登录（ADMIN / CONTENT_OPS）

**响应**

| 状态码 | 数据结构 |
| --- | --- |
| 200 | `ApiResponse<object>` |
| 400 | `ApiResponse<object>` |
| 500 | `ApiResponse<object>` |

### `POST /api/v1/admin/search/reindex`

**全量重建搜索索引**

执行会写审计日志，耗时随内容量增长。

- 鉴权：需登录（ADMIN / CONTENT_OPS）

**响应**

| 状态码 | 数据结构 |
| --- | --- |
| 200 | `ApiResponse<object>` |
| 400 | `ApiResponse<object>` |
| 500 | `ApiResponse<object>` |

### `GET /api/v1/admin/search/status`

**搜索后端（Elasticsearch）状态**

- 鉴权：需登录（ADMIN / CONTENT_OPS）

**响应**

| 状态码 | 数据结构 |
| --- | --- |
| 200 | `ApiResponse<object>` |
| 400 | `ApiResponse<object>` |
| 500 | `ApiResponse<object>` |

### `GET /api/v1/admin/system-status`

**依赖组件运行状态（数据库 / 消息队列 / 搜索等）**

- 鉴权：需登录（ADMIN / CONTENT_OPS）

**响应**

| 状态码 | 数据结构 |
| --- | --- |
| 200 | `ApiResponse<object>` |
| 400 | `ApiResponse<object>` |
| 500 | `ApiResponse<object>` |

### `GET /api/v1/admin/users`

**用户列表（运营视角）**

- 鉴权：需登录（ADMIN / CONTENT_OPS）

**响应**

| 状态码 | 数据结构 |
| --- | --- |
| 200 | `ApiResponse<object>` |
| 400 | `ApiResponse<object>` |
| 500 | `ApiResponse<object>` |

<a id="mod-21"></a>

## 21. 根路径

> 浏览器直接访问服务端口时的引导页，避免 403 造成误解。

`root-controller` · 共 1 个接口

| 方法 | 路径 | 说明 | 鉴权 |
| --- | --- | --- | --- |
| GET | `/` | 根路径引导页（浏览器直接访问服务端口时） | 匿名可访问 |

### `GET /`

**根路径引导页（浏览器直接访问服务端口时）**

内容协商：浏览器得到 HTML 引导页，其他客户端得到 JSON 服务信息。

- 鉴权：匿名可访问

**响应**

| 状态码 | 数据结构 |
| --- | --- |
| 200 | object |
| 400 | `ApiResponse<object>` |
| 500 | `ApiResponse<object>` |

<a id="mod-22"></a>

## 22. 通用约定

### 基础信息

- 服务地址：`http://localhost:8080`
- 数据格式：`application/json`（文件下载/上传接口单独标注）
- 字符编码：UTF-8
- CORS：允许任意 Origin、方法 `GET/POST/PUT/PATCH/DELETE/OPTIONS`、任意 Header，`allowCredentials=true`

### 统一响应

所有 JSON 接口统一返回以下信封，`data` 为各接口的具体载荷：

| 字段 | 类型 | 说明 |
| --- | --- | --- |
| `code` | integer | `0` 表示成功，非 0 为业务错误码，取值见下方错误码表 |
| `message` | string | 成功时为 `ok`，失败时为可直接展示的中文提示 |
| `data` | any | 业务数据；无返回值的接口为 `null` |
| `traceId` | string | 链路追踪标识，排查线上问题时可提供给后端 |

```json
{ "code": 0, "message": "ok", "data": { }, "traceId": null }
```

### 鉴权

- 采用 JWT 无状态认证：请求头 `Authorization: Bearer <token>`。
- SSE 接口（`text/event-stream`）无法自定义请求头，可用查询参数 `?access_token=<token>` 传递。
- 角色：`ADMIN`、`CONTENT_OPS` 可访问 `/api/v1/admin/**`；其余接口只需登录。
- 未登录/令牌失效返回 `40100`，权限不足返回 `40300`。

### 分页

列表类接口统一使用 `page`（从 1 开始）与 `size` 作为查询参数，返回 `PageResult`：`{ items, total, page, size }`。

### 错误码

| 错误码 | 含义 | 枚举名 |
| --- | --- | --- |
| `40000` | 请求参数无效 | `BAD_REQUEST` |
| `40100` | 未登录或令牌无效 | `UNAUTHORIZED` |
| `40300` | 无权访问该资源 | `FORBIDDEN` |
| `40400` | 资源不存在 | `NOT_FOUND` |
| `40900` | 资源冲突 | `CONFLICT` |
| `42900` | 请求过于频繁，请稍后再试 | `TOO_MANY_REQUESTS` |
| `42210` | 内容缺少来源、授权或审核信息，无法发布 | `CONTENT_UNPUBLISHABLE` |
| `50010` | 判题系统错误 | `JUDGE_SYSTEM_ERROR` |
| `50310` | AI 服务暂不可用，请稍后重试 | `AI_UNAVAILABLE` |
| `50311` | AI 输出结构校验失败 | `AI_SCHEMA_INVALID` |
| `50000` | 服务器内部错误 | `INTERNAL` |

> 表结构取自 `codepath-common` 的 `ErrorCode` 枚举，`code` 直接透传在响应的 `code` 字段。

<a id="mod-23"></a>

## 23. 附录 A：数据模型

以下为 spec 中出现的全部请求/响应模型。`ApiResponse*` 系列是统一信封的包装，字段含义见「通用约定 › 统一响应」。

### `AddMistakeRequest`

| 字段 | 类型 | 必填 | 约束 | 说明 |
| --- | --- | --- | --- | --- |
| `problemId` | integer(int64) | 否 | — | 题目 ID |
| `submissionId` | integer(int64) | 否 | — | 提交记录 ID |
| `codeHash` | string | 否 | — | 代码内容哈希，用于错题去重 |

### `ApiResponseAssistResult`

| 字段 | 类型 | 必填 | 约束 | 说明 |
| --- | --- | --- | --- | --- |
| `code` | integer(int32) | 否 | — | 业务状态码，0 为成功 |
| `message` | string | 否 | — | 提示信息，失败时可直接展示给用户 |
| `data` | `AssistResult` | 否 | — | 业务数据载荷 |
| `traceId` | string | 否 | — | 链路追踪 ID |

### `ApiResponseAuthResponse`

| 字段 | 类型 | 必填 | 约束 | 说明 |
| --- | --- | --- | --- | --- |
| `code` | integer(int32) | 否 | — | 业务状态码，0 为成功 |
| `message` | string | 否 | — | 提示信息，失败时可直接展示给用户 |
| `data` | `AuthResponse` | 否 | — | 业务数据载荷 |
| `traceId` | string | 否 | — | 链路追踪 ID |

### `ApiResponseDailyProblem`

| 字段 | 类型 | 必填 | 约束 | 说明 |
| --- | --- | --- | --- | --- |
| `code` | integer(int32) | 否 | — | 业务状态码，0 为成功 |
| `message` | string | 否 | — | 提示信息，失败时可直接展示给用户 |
| `data` | `DailyProblem` | 否 | — | 业务数据载荷 |
| `traceId` | string | 否 | — | 链路追踪 ID |

### `ApiResponseDashboard`

| 字段 | 类型 | 必填 | 约束 | 说明 |
| --- | --- | --- | --- | --- |
| `code` | integer(int32) | 否 | — | 业务状态码，0 为成功 |
| `message` | string | 否 | — | 提示信息，失败时可直接展示给用户 |
| `data` | `Dashboard` | 否 | — | 业务数据载荷 |
| `traceId` | string | 否 | — | 链路追踪 ID |

### `ApiResponseExportResult`

| 字段 | 类型 | 必填 | 约束 | 说明 |
| --- | --- | --- | --- | --- |
| `code` | integer(int32) | 否 | — | 业务状态码，0 为成功 |
| `message` | string | 否 | — | 提示信息，失败时可直接展示给用户 |
| `data` | `ExportResult` | 否 | — | 业务数据载荷 |
| `traceId` | string | 否 | — | 链路追踪 ID |

### `ApiResponseLessonDetail`

| 字段 | 类型 | 必填 | 约束 | 说明 |
| --- | --- | --- | --- | --- |
| `code` | integer(int32) | 否 | — | 业务状态码，0 为成功 |
| `message` | string | 否 | — | 提示信息，失败时可直接展示给用户 |
| `data` | `LessonDetail` | 否 | — | 业务数据载荷 |
| `traceId` | string | 否 | — | 链路追踪 ID |

### `ApiResponseListCategoryView`

| 字段 | 类型 | 必填 | 约束 | 说明 |
| --- | --- | --- | --- | --- |
| `code` | integer(int32) | 否 | — | 业务状态码，0 为成功 |
| `message` | string | 否 | — | 提示信息，失败时可直接展示给用户 |
| `data` | array<`CategoryView`> | 否 | — | 业务数据载荷 |
| `traceId` | string | 否 | — | 链路追踪 ID |

### `ApiResponseListPathView`

| 字段 | 类型 | 必填 | 约束 | 说明 |
| --- | --- | --- | --- | --- |
| `code` | integer(int32) | 否 | — | 业务状态码，0 为成功 |
| `message` | string | 否 | — | 提示信息，失败时可直接展示给用户 |
| `data` | array<`PathView`> | 否 | — | 业务数据载荷 |
| `traceId` | string | 否 | — | 链路追踪 ID |

### `ApiResponseListProblemAttempt`

| 字段 | 类型 | 必填 | 约束 | 说明 |
| --- | --- | --- | --- | --- |
| `code` | integer(int32) | 否 | — | 业务状态码，0 为成功 |
| `message` | string | 否 | — | 提示信息，失败时可直接展示给用户 |
| `data` | array<`ProblemAttempt`> | 否 | — | 业务数据载荷 |
| `traceId` | string | 否 | — | 链路追踪 ID |

### `ApiResponseListProblemSummary`

| 字段 | 类型 | 必填 | 约束 | 说明 |
| --- | --- | --- | --- | --- |
| `code` | integer(int32) | 否 | — | 业务状态码，0 为成功 |
| `message` | string | 否 | — | 提示信息，失败时可直接展示给用户 |
| `data` | array<`ProblemSummary`> | 否 | — | 业务数据载荷 |
| `traceId` | string | 否 | — | 链路追踪 ID |

### `ApiResponseListString`

| 字段 | 类型 | 必填 | 约束 | 说明 |
| --- | --- | --- | --- | --- |
| `code` | integer(int32) | 否 | — | 业务状态码，0 为成功 |
| `message` | string | 否 | — | 提示信息，失败时可直接展示给用户 |
| `data` | array<string> | 否 | — | 业务数据载荷 |
| `traceId` | string | 否 | — | 链路追踪 ID |

### `ApiResponseListSubmissionSummary`

| 字段 | 类型 | 必填 | 约束 | 说明 |
| --- | --- | --- | --- | --- |
| `code` | integer(int32) | 否 | — | 业务状态码，0 为成功 |
| `message` | string | 否 | — | 提示信息，失败时可直接展示给用户 |
| `data` | array<`SubmissionSummary`> | 否 | — | 业务数据载荷 |
| `traceId` | string | 否 | — | 链路追踪 ID |

### `ApiResponseMapStringLong`

| 字段 | 类型 | 必填 | 约束 | 说明 |
| --- | --- | --- | --- | --- |
| `code` | integer(int32) | 否 | — | 业务状态码，0 为成功 |
| `message` | string | 否 | — | 提示信息，失败时可直接展示给用户 |
| `data` | object | 否 | — | 业务数据载荷 |
| `traceId` | string | 否 | — | 链路追踪 ID |

### `ApiResponseMapStringObject`

| 字段 | 类型 | 必填 | 约束 | 说明 |
| --- | --- | --- | --- | --- |
| `code` | integer(int32) | 否 | — | 业务状态码，0 为成功 |
| `message` | string | 否 | — | 提示信息，失败时可直接展示给用户 |
| `data` | object | 否 | — | 业务数据载荷 |
| `traceId` | string | 否 | — | 链路追踪 ID |

### `ApiResponseObject`

| 字段 | 类型 | 必填 | 约束 | 说明 |
| --- | --- | --- | --- | --- |
| `code` | integer(int32) | 否 | — | 业务状态码，0 为成功 |
| `message` | string | 否 | — | 提示信息，失败时可直接展示给用户 |
| `data` | object | 否 | — | 业务数据载荷 |
| `traceId` | string | 否 | — | 链路追踪 ID |

### `ApiResponsePageResultCourseCard`

| 字段 | 类型 | 必填 | 约束 | 说明 |
| --- | --- | --- | --- | --- |
| `code` | integer(int32) | 否 | — | 业务状态码，0 为成功 |
| `message` | string | 否 | — | 提示信息，失败时可直接展示给用户 |
| `data` | `PageResult<CourseCard>` | 否 | — | 业务数据载荷 |
| `traceId` | string | 否 | — | 链路追踪 ID |

### `ApiResponsePracticeRunResponse`

| 字段 | 类型 | 必填 | 约束 | 说明 |
| --- | --- | --- | --- | --- |
| `code` | integer(int32) | 否 | — | 业务状态码，0 为成功 |
| `message` | string | 否 | — | 提示信息，失败时可直接展示给用户 |
| `data` | `PracticeRunResponse` | 否 | — | 业务数据载荷 |
| `traceId` | string | 否 | — | 链路追踪 ID |

### `ApiResponseProblemView`

| 字段 | 类型 | 必填 | 约束 | 说明 |
| --- | --- | --- | --- | --- |
| `code` | integer(int32) | 否 | — | 业务状态码，0 为成功 |
| `message` | string | 否 | — | 提示信息，失败时可直接展示给用户 |
| `data` | `ProblemView` | 否 | — | 业务数据载荷 |
| `traceId` | string | 否 | — | 链路追踪 ID |

### `ApiResponseProfileView`

| 字段 | 类型 | 必填 | 约束 | 说明 |
| --- | --- | --- | --- | --- |
| `code` | integer(int32) | 否 | — | 业务状态码，0 为成功 |
| `message` | string | 否 | — | 提示信息，失败时可直接展示给用户 |
| `data` | `ProfileView` | 否 | — | 业务数据载荷 |
| `traceId` | string | 否 | — | 链路追踪 ID |

### `ApiResponseReportView`

| 字段 | 类型 | 必填 | 约束 | 说明 |
| --- | --- | --- | --- | --- |
| `code` | integer(int32) | 否 | — | 业务状态码，0 为成功 |
| `message` | string | 否 | — | 提示信息，失败时可直接展示给用户 |
| `data` | `ReportView` | 否 | — | 业务数据载荷 |
| `traceId` | string | 否 | — | 链路追踪 ID |

### `ApiResponseSessionView`

| 字段 | 类型 | 必填 | 约束 | 说明 |
| --- | --- | --- | --- | --- |
| `code` | integer(int32) | 否 | — | 业务状态码，0 为成功 |
| `message` | string | 否 | — | 提示信息，失败时可直接展示给用户 |
| `data` | `SessionView` | 否 | — | 业务数据载荷 |
| `traceId` | string | 否 | — | 链路追踪 ID |

### `ApiResponseSubmissionStatus`

| 字段 | 类型 | 必填 | 约束 | 说明 |
| --- | --- | --- | --- | --- |
| `code` | integer(int32) | 否 | — | 业务状态码，0 为成功 |
| `message` | string | 否 | — | 提示信息，失败时可直接展示给用户 |
| `data` | `SubmissionStatus` | 否 | — | 业务数据载荷 |
| `traceId` | string | 否 | — | 链路追踪 ID |

### `ApiResponseSubmitResponse`

| 字段 | 类型 | 必填 | 约束 | 说明 |
| --- | --- | --- | --- | --- |
| `code` | integer(int32) | 否 | — | 业务状态码，0 为成功 |
| `message` | string | 否 | — | 提示信息，失败时可直接展示给用户 |
| `data` | `SubmitResponse` | 否 | — | 业务数据载荷 |
| `traceId` | string | 否 | — | 链路追踪 ID |

### `ApiResponseVoiceUploadResult`

| 字段 | 类型 | 必填 | 约束 | 说明 |
| --- | --- | --- | --- | --- |
| `code` | integer(int32) | 否 | — | 业务状态码，0 为成功 |
| `message` | string | 否 | — | 提示信息，失败时可直接展示给用户 |
| `data` | `VoiceUploadResult` | 否 | — | 业务数据载荷 |
| `traceId` | string | 否 | — | 链路追踪 ID |

### `ApiResponseVoid`

| 字段 | 类型 | 必填 | 约束 | 说明 |
| --- | --- | --- | --- | --- |
| `code` | integer(int32) | 否 | — | 业务状态码，0 为成功 |
| `message` | string | 否 | — | 提示信息，失败时可直接展示给用户 |
| `data` | object | 否 | — | 业务数据载荷 |
| `traceId` | string | 否 | — | 链路追踪 ID |

### `AssistRequest`

| 字段 | 类型 | 必填 | 约束 | 说明 |
| --- | --- | --- | --- | --- |
| `language` | string | 否 | — | 编程语言标识 |
| `code` | string | 否 | — | 业务状态码，0 为成功 |
| `question` | string | 否 | — | 问题内容 |
| `stdin` | string | 否 | — | 标准输入 |
| `stdout` | string | 否 | — | 标准输出 |

### `AssistResult`

| 字段 | 类型 | 必填 | 约束 | 说明 |
| --- | --- | --- | --- | --- |
| `answer` | string | 否 | — | 回答内容 |
| `templateResult` | boolean | 否 | — | 代码模板 |
| `traceId` | string | 否 | — | 链路追踪 ID |

### `AuthResponse`

| 字段 | 类型 | 必填 | 约束 | 说明 |
| --- | --- | --- | --- | --- |
| `token` | string | 否 | — | JWT 访问令牌 |
| `userId` | integer(int64) | 否 | — | 用户 ID |
| `username` | string | 否 | — | 登录用户名，3–32 位 |
| `displayName` | string | 否 | — | 展示昵称 |
| `avatarUrl` | string | 否 | — | 头像地址 |
| `role` | string | 否 | — | 角色（USER / ADMIN / CONTENT_OPS） |
| `targetRole` | string | 否 | — | 目标岗位 / 方向 |
| `learningPathId` | integer(int64) | 否 | — | 学习路线 ID |

### `BlockInput`

| 字段 | 类型 | 必填 | 约束 | 说明 |
| --- | --- | --- | --- | --- |
| `blockType` | string | 否 | — | 内容块类型（文本 / 代码 / 视频等） |
| `language` | string | 否 | — | 编程语言标识 |
| `title` | string | 否 | — | 标题 |
| `bodyMd` | string | 否 | — | Markdown 正文 |
| `externalUrl` | string | 否 | — | 外部链接 |

### `CaseResult`

| 字段 | 类型 | 必填 | 约束 | 说明 |
| --- | --- | --- | --- | --- |
| `index` | integer(int32) | 否 | — | 序号 |
| `verdict` | string | 否 | — | 判题结果（AC / WA / TLE / MLE / RE / CE 等） |
| `timeMs` | integer(int32) | 否 | — | 耗时（毫秒） |
| `memoryKb` | integer(int32) | 否 | — | 内存占用（KB） |
| `sample` | boolean | 否 | — | 样例 |
| `message` | string | 否 | — | 提示信息，失败时可直接展示给用户 |
| `stdout` | string | 否 | — | 标准输出 |

### `CategoryUpsertRequest`

| 字段 | 类型 | 必填 | 约束 | 说明 |
| --- | --- | --- | --- | --- |
| `code` | string | 否 | — | 业务状态码，0 为成功 |
| `name` | string | 否 | — | 名称 |
| `description` | string | 否 | — | 描述 |
| `sortOrder` | integer(int32) | 否 | — | 排序序号，升序排列 |
| `visible` | boolean | 否 | — | 是否对前台可见 |

### `CategoryView`

| 字段 | 类型 | 必填 | 约束 | 说明 |
| --- | --- | --- | --- | --- |
| `id` | integer(int64) | 否 | — | 主键 ID |
| `code` | string | 否 | — | 业务状态码，0 为成功 |
| `name` | string | 否 | — | 名称 |
| `sortOrder` | integer(int32) | 否 | — | 排序序号，升序排列 |
| `visible` | boolean | 否 | — | 是否对前台可见 |
| `description` | string | 否 | — | 描述 |

### `ChangePasswordRequest`

| 字段 | 类型 | 必填 | 约束 | 说明 |
| --- | --- | --- | --- | --- |
| `currentPassword` | string | 是 | — | 当前密码 |
| `newPassword` | string | 是 | 长度 6–64 | 新密码 |

### `ChapterNav`

| 字段 | 类型 | 必填 | 约束 | 说明 |
| --- | --- | --- | --- | --- |
| `id` | integer(int64) | 否 | — | 主键 ID |
| `title` | string | 否 | — | 标题 |
| `lessons` | array<`LessonNavItem`> | 否 | — | 课时列表 |

### `CompleteLessonRequest`

| 字段 | 类型 | 必填 | 约束 | 说明 |
| --- | --- | --- | --- | --- |
| `lessonId` | integer(int64) | 否 | — | 课时 ID |

### `ContentBlockView`

| 字段 | 类型 | 必填 | 约束 | 说明 |
| --- | --- | --- | --- | --- |
| `id` | integer(int64) | 否 | — | 主键 ID |
| `blockType` | string | 否 | — | 内容块类型（文本 / 代码 / 视频等） |
| `language` | string | 否 | — | 编程语言标识 |
| `title` | string | 否 | — | 标题 |
| `bodyMd` | string | 否 | — | Markdown 正文 |
| `externalUrl` | string | 否 | — | 外部链接 |

### `CourseCard`

| 字段 | 类型 | 必填 | 约束 | 说明 |
| --- | --- | --- | --- | --- |
| `id` | integer(int64) | 否 | — | 主键 ID |
| `slug` | string | 否 | — | URL 友好标识，全局唯一 |
| `title` | string | 否 | — | 标题 |
| `summary` | string | 否 | — | 简介 / 摘要 |
| `difficulty` | string | 否 | — | 难度（EASY / MEDIUM / HARD） |
| `categoryCode` | string | 否 | — | 分类编码 |
| `categoryName` | string | 否 | — | 分类名称 |
| `updatedAt` | string(date-time) | 否 | — | 更新时间 |
| `progressPercent` | integer(int32) | 否 | — | 学习进度百分比 |

### `CreateDraftRequest`

| 字段 | 类型 | 必填 | 约束 | 说明 |
| --- | --- | --- | --- | --- |
| `courseId` | integer(int64) | 否 | — | 课程 ID |
| `slug` | string | 否 | — | URL 友好标识，全局唯一 |
| `title` | string | 否 | — | 标题 |
| `sourceUrl` | string | 否 | — | 内容来源链接 |
| `licenseInfo` | string | 否 | — | 版权 / 授权信息 |
| `contentVersion` | string | 否 | — | 内容版本号，用于乐观锁 |
| `bodyMd` | string | 否 | — | Markdown 正文 |

### `DailyProblem`

| 字段 | 类型 | 必填 | 约束 | 说明 |
| --- | --- | --- | --- | --- |
| `date` | string | 否 | — | 日期 |
| `id` | integer(int64) | 否 | — | 主键 ID |
| `slug` | string | 否 | — | URL 友好标识，全局唯一 |
| `title` | string | 否 | — | 标题 |
| `difficulty` | string | 否 | — | 难度（EASY / MEDIUM / HARD） |

### `Dashboard`

| 字段 | 类型 | 必填 | 约束 | 说明 |
| --- | --- | --- | --- | --- |
| `completedLessons` | integer(int32) | 否 | — | 已完成课时数 |
| `mistakeCount` | integer(int32) | 否 | — | 错题数 |
| `completedInterviews` | integer(int32) | 否 | — | 已完成面试数 |
| `submissionCount` | integer(int32) | 否 | — | 提交次数 |
| `weaknesses` | array<`WeaknessItem`> | 否 | — | 薄弱点列表 |
| `recommendedProblems` | array<`RecommendedProblem`> | 否 | — | 推荐题目 |

### `ExportResult`

| 字段 | 类型 | 必填 | 约束 | 说明 |
| --- | --- | --- | --- | --- |
| `sessionId` | integer(int64) | 否 | — | 会话 ID |
| `objectKey` | string | 否 | — | 对象存储键 |
| `storageEnabled` | boolean | 否 | — | 是否持久化存储 |
| `json` | string | 否 | — | 原始 JSON 数据 |

### `GenerateRequest`

| 字段 | 类型 | 必填 | 约束 | 说明 |
| --- | --- | --- | --- | --- |
| `targetRole` | string | 否 | — | 目标岗位 / 方向 |
| `years` | string | 否 | — | 工作年限 |
| `skills` | array<string> | 否 | — | 技能标签 |
| `highlights` | string | 否 | — | 亮点描述 |
| `education` | string | 否 | — | 教育背景 |
| `tone` | string | 否 | — | 语气 |
| `jdId` | integer(int64) | 否 | — | JD ID |
| `jdText` | string | 否 | — | JD 原文 |

### `ImportProblemsRequest`

| 字段 | 类型 | 必填 | 约束 | 说明 |
| --- | --- | --- | --- | --- |
| `mode` | string | 否 | — | 模式标识 |
| `problems` | array<`UpsertProblemRequest`> | 否 | — | 题目列表 |

### `LessonDetail`

| 字段 | 类型 | 必填 | 约束 | 说明 |
| --- | --- | --- | --- | --- |
| `id` | integer(int64) | 否 | — | 主键 ID |
| `slug` | string | 否 | — | URL 友好标识，全局唯一 |
| `title` | string | 否 | — | 标题 |
| `courseId` | integer(int64) | 否 | — | 课程 ID |
| `courseSlug` | string | 否 | — | 课程 slug |
| `courseTitle` | string | 否 | — | 课程标题 |
| `courseSummary` | string | 否 | — | 课程简介 |
| `contentVersion` | string | 否 | — | 内容版本号，用于乐观锁 |
| `sourceUrl` | string | 否 | — | 内容来源链接 |
| `licenseInfo` | string | 否 | — | 版权 / 授权信息 |
| `blocks` | array<`ContentBlockView`> | 否 | — | 内容块列表 |
| `catalog` | array<`ChapterNav`> | 否 | — | 目录结构 |
| `prevLessonId` | integer(int64) | 否 | — | 上一课时 ID |
| `prevLessonSlug` | string | 否 | — | 上一课时 slug |
| `nextLessonId` | integer(int64) | 否 | — | 下一课时 ID |
| `nextLessonSlug` | string | 否 | — | 下一课时 slug |
| `relatedProblems` | array<`RelatedProblem`> | 否 | — | 关联题目 |
| `completed` | boolean | 否 | — | 是否已完成 |

### `LessonNavItem`

| 字段 | 类型 | 必填 | 约束 | 说明 |
| --- | --- | --- | --- | --- |
| `id` | integer(int64) | 否 | — | 主键 ID |
| `slug` | string | 否 | — | URL 友好标识，全局唯一 |
| `title` | string | 否 | — | 标题 |
| `sortOrder` | integer(int32) | 否 | — | 排序序号，升序排列 |
| `current` | boolean | 否 | — | 是否为当前项 |
| `completed` | boolean | 否 | — | 是否已完成 |

### `LoginRequest`

| 字段 | 类型 | 必填 | 约束 | 说明 |
| --- | --- | --- | --- | --- |
| `username` | string | 是 | — | 登录用户名，3–32 位 |
| `password` | string | 是 | — | 密码，6–64 位 |

### `OptimizeRequest`

| 字段 | 类型 | 必填 | 约束 | 说明 |
| --- | --- | --- | --- | --- |
| `resumeId` | integer(int64) | 否 | — | 简历 ID |
| `title` | string | 否 | — | 标题 |
| `content` | string | 否 | — | 正文内容 |
| `jdId` | integer(int64) | 否 | — | JD ID |
| `jdText` | string | 否 | — | JD 原文 |
| `focus` | string | 否 | — | 重点方向 |

### `PageResultCourseCard`

| 字段 | 类型 | 必填 | 约束 | 说明 |
| --- | --- | --- | --- | --- |
| `total` | integer(int64) | 否 | — | 总条数 |
| `page` | integer(int32) | 否 | — | 页码，从 1 开始 |
| `size` | integer(int32) | 否 | — | 每页条数 |
| `items` | array<`CourseCard`> | 否 | — | 列表数据 |

### `PathView`

| 字段 | 类型 | 必填 | 约束 | 说明 |
| --- | --- | --- | --- | --- |
| `id` | integer(int64) | 否 | — | 主键 ID |
| `name` | string | 否 | — | 名称 |
| `targetRole` | string | 否 | — | 目标岗位 / 方向 |
| `prepareWeeks` | integer(int32) | 否 | — | 计划准备周数 |
| `description` | string | 否 | — | 描述 |

### `PolishRequest`

| 字段 | 类型 | 必填 | 约束 | 说明 |
| --- | --- | --- | --- | --- |
| `resumeId` | integer(int64) | 否 | — | 简历 ID |
| `title` | string | 否 | — | 标题 |
| `content` | string | 否 | — | 正文内容 |
| `style` | string | 否 | — | 风格偏好 |
| `length` | string | 否 | — | 篇幅要求 |

### `PracticeRunRequest`

| 字段 | 类型 | 必填 | 约束 | 说明 |
| --- | --- | --- | --- | --- |
| `language` | string | 是 | — | 编程语言标识 |
| `code` | string | 是 | — | 业务状态码，0 为成功 |
| `stdin` | string | 否 | — | 标准输入 |

### `PracticeRunResponse`

| 字段 | 类型 | 必填 | 约束 | 说明 |
| --- | --- | --- | --- | --- |
| `verdict` | string | 否 | — | 判题结果（AC / WA / TLE / MLE / RE / CE 等） |
| `stdout` | string | 否 | — | 标准输出 |
| `message` | string | 否 | — | 提示信息，失败时可直接展示给用户 |
| `timeMs` | integer(int32) | 否 | — | 耗时（毫秒） |
| `sandbox` | string | 否 | — | 沙箱类型标识 |

### `ProblemAttempt`

| 字段 | 类型 | 必填 | 约束 | 说明 |
| --- | --- | --- | --- | --- |
| `problemId` | integer(int64) | 否 | — | 题目 ID |
| `slug` | string | 否 | — | URL 友好标识，全局唯一 |
| `attempts` | integer(int32) | 否 | — | 尝试次数 |
| `solved` | boolean | 否 | — | 是否已通过 |
| `verdictSummary` | string | 否 | — | 判题结果摘要 |

### `ProblemSummary`

| 字段 | 类型 | 必填 | 约束 | 说明 |
| --- | --- | --- | --- | --- |
| `id` | integer(int64) | 否 | — | 主键 ID |
| `slug` | string | 否 | — | URL 友好标识，全局唯一 |
| `title` | string | 否 | — | 标题 |
| `difficulty` | string | 否 | — | 难度（EASY / MEDIUM / HARD） |

### `ProblemView`

| 字段 | 类型 | 必填 | 约束 | 说明 |
| --- | --- | --- | --- | --- |
| `id` | integer(int64) | 否 | — | 主键 ID |
| `slug` | string | 否 | — | URL 友好标识，全局唯一 |
| `title` | string | 否 | — | 标题 |
| `difficulty` | string | 否 | — | 难度（EASY / MEDIUM / HARD） |
| `descriptionMd` | string | 否 | — | Markdown 格式描述 |
| `hintMd` | string | 否 | — | 提示（Markdown） |
| `solutionMd` | string | 否 | — | 题解（Markdown） |
| `timeLimitMs` | integer(int32) | 否 | — | 时间限制（毫秒） |
| `memoryLimitMb` | integer(int32) | 否 | — | 内存限制（MB） |
| `samples` | array<`SampleCase`> | 否 | — | 对外展示的样例 |

### `ProfileView`

| 字段 | 类型 | 必填 | 约束 | 说明 |
| --- | --- | --- | --- | --- |
| `userId` | integer(int64) | 否 | — | 用户 ID |
| `username` | string | 否 | — | 登录用户名，3–32 位 |
| `displayName` | string | 否 | — | 展示昵称 |
| `avatarUrl` | string | 否 | — | 头像地址 |
| `role` | string | 否 | — | 角色（USER / ADMIN / CONTENT_OPS） |
| `targetRole` | string | 否 | — | 目标岗位 / 方向 |
| `prepareWeeks` | integer(int32) | 否 | — | 计划准备周数 |
| `learningPathId` | integer(int64) | 否 | — | 学习路线 ID |

### `RecommendedProblem`

| 字段 | 类型 | 必填 | 约束 | 说明 |
| --- | --- | --- | --- | --- |
| `id` | integer(int64) | 否 | — | 主键 ID |
| `slug` | string | 否 | — | URL 友好标识，全局唯一 |
| `title` | string | 否 | — | 标题 |
| `difficulty` | string | 否 | — | 难度（EASY / MEDIUM / HARD） |
| `reason` | string | 否 | — | 原因说明 |

### `RegisterRequest`

| 字段 | 类型 | 必填 | 约束 | 说明 |
| --- | --- | --- | --- | --- |
| `username` | string | 是 | 长度 3–32 | 登录用户名，3–32 位 |
| `password` | string | 是 | 长度 6–64 | 密码，6–64 位 |
| `displayName` | string | 是 | — | 展示昵称 |
| `targetRole` | string | 否 | — | 目标岗位 / 方向 |
| `prepareWeeks` | integer(int32) | 否 | — | 计划准备周数 |
| `learningPathId` | integer(int64) | 否 | — | 学习路线 ID |

### `RelatedLesson`

| 字段 | 类型 | 必填 | 约束 | 说明 |
| --- | --- | --- | --- | --- |
| `courseSlug` | string | 否 | — | 课程 slug |
| `lessonSlug` | string | 否 | — | 课时 slug |
| `lessonTitle` | string | 否 | — | 课时标题 |

### `RelatedLessonRef`

| 字段 | 类型 | 必填 | 约束 | 说明 |
| --- | --- | --- | --- | --- |
| `courseSlug` | string | 否 | — | 课程 slug |
| `lessonSlug` | string | 否 | — | 课时 slug |
| `lessonTitle` | string | 否 | — | 课时标题 |

### `RelatedProblem`

| 字段 | 类型 | 必填 | 约束 | 说明 |
| --- | --- | --- | --- | --- |
| `id` | integer(int64) | 否 | — | 主键 ID |
| `slug` | string | 否 | — | URL 友好标识，全局唯一 |
| `title` | string | 否 | — | 标题 |
| `difficulty` | string | 否 | — | 难度（EASY / MEDIUM / HARD） |

### `RelatedProblemRef`

| 字段 | 类型 | 必填 | 约束 | 说明 |
| --- | --- | --- | --- | --- |
| `id` | integer(int64) | 否 | — | 主键 ID |
| `slug` | string | 否 | — | URL 友好标识，全局唯一 |
| `title` | string | 否 | — | 标题 |
| `difficulty` | string | 否 | — | 难度（EASY / MEDIUM / HARD） |

### `ReportView`

| 字段 | 类型 | 必填 | 约束 | 说明 |
| --- | --- | --- | --- | --- |
| `sessionId` | integer(int64) | 否 | — | 会话 ID |
| `totalScore` | number | 否 | — | 总分 |
| `techScore` | number | 否 | — | 技术深度得分 |
| `depthScore` | number | 否 | — | 深度得分 |
| `followupScore` | number | 否 | — | 追问应对得分 |
| `structureScore` | number | 否 | — | 表达结构得分 |
| `evidenceJson` | string | 否 | — | 评分依据（JSON） |
| `suggestionsJson` | string | 否 | — | 建议列表（JSON） |
| `templateResult` | boolean | 否 | — | 代码模板 |
| `weaknesses` | array<`WeaknessLink`> | 否 | — | 薄弱点列表 |

### `SampleCase`

| 字段 | 类型 | 必填 | 约束 | 说明 |
| --- | --- | --- | --- | --- |
| `input` | string | 否 | — | 输入数据 |
| `output` | string | 否 | — | 输出数据 |

### `SelectPathRequest`

| 字段 | 类型 | 必填 | 约束 | 说明 |
| --- | --- | --- | --- | --- |
| `targetRole` | string | 是 | — | 目标岗位 / 方向 |
| `prepareWeeks` | integer(int32) | 否 | — | 计划准备周数 |
| `learningPathId` | integer(int64) | 否 | — | 学习路线 ID |

### `SessionView`

| 字段 | 类型 | 必填 | 约束 | 说明 |
| --- | --- | --- | --- | --- |
| `sessionId` | integer(int64) | 否 | — | 会话 ID |
| `status` | string | 否 | — | 状态（取值见各接口说明） |
| `currentQuestion` | string | 否 | — | 当前题目 |
| `remainingQuestions` | integer(int32) | 否 | — | 剩余题目数 |
| `tokenUsed` | integer(int32) | 否 | — | 本次消耗 token 数 |
| `tokenBudget` | integer(int32) | 否 | — | token 预算上限 |
| `persona` | string | 否 | — | 面试官人设 |
| `report` | `ReportView` | 否 | — | 报告内容 |

### `SignalRequest`

| 字段 | 类型 | 必填 | 约束 | 说明 |
| --- | --- | --- | --- | --- |
| `type` | string | 否 | — | 类型 |
| `role` | string | 否 | — | 角色（USER / ADMIN / CONTENT_OPS） |
| `sdp` | string | 否 | — | WebRTC SDP 描述 |
| `sdpType` | string | 否 | — | SDP 类型（offer / answer） |
| `candidate` | object | 否 | — | ICE candidate |

### `SseEmitter`

| 字段 | 类型 | 必填 | 约束 | 说明 |
| --- | --- | --- | --- | --- |
| `timeout` | integer(int64) | 否 | — | 是否超时 |

### `StartRequest`

| 字段 | 类型 | 必填 | 约束 | 说明 |
| --- | --- | --- | --- | --- |
| `targetRole` | string | 否 | — | 目标岗位 / 方向 |
| `difficulty` | string | 否 | — | 难度（EASY / MEDIUM / HARD） |
| `topic` | string | 否 | — | 话题 / 题目主题 |
| `persona` | string | 否 | — | 面试官人设 |

### `SubmissionStatus`

| 字段 | 类型 | 必填 | 约束 | 说明 |
| --- | --- | --- | --- | --- |
| `submissionId` | integer(int64) | 否 | — | 提交记录 ID |
| `status` | string | 否 | — | 状态（取值见各接口说明） |
| `verdictSummary` | string | 否 | — | 判题结果摘要 |
| `passedCount` | integer(int32) | 否 | — | 通过用例数 |
| `totalCount` | integer(int32) | 否 | — | 用例总数 |
| `maxTimeMs` | integer(int32) | 否 | — | 最慢用例耗时（毫秒） |
| `maxMemoryKb` | integer(int32) | 否 | — | 最大内存占用（KB） |
| `systemError` | string | 否 | — | 是否为系统错误（非用户代码问题） |
| `cases` | array<`CaseResult`> | 否 | — | 用例执行明细 |

### `SubmissionSummary`

| 字段 | 类型 | 必填 | 约束 | 说明 |
| --- | --- | --- | --- | --- |
| `submissionId` | integer(int64) | 否 | — | 提交记录 ID |
| `problemId` | integer(int64) | 否 | — | 题目 ID |
| `problemSlug` | string | 否 | — | 题目 slug |
| `problemTitle` | string | 否 | — | 题目标题 |
| `language` | string | 否 | — | 编程语言标识 |
| `status` | string | 否 | — | 状态（取值见各接口说明） |
| `verdictSummary` | string | 否 | — | 判题结果摘要 |
| `createdAt` | string | 否 | — | 创建时间 |

### `SubmitRequest`

| 字段 | 类型 | 必填 | 约束 | 说明 |
| --- | --- | --- | --- | --- |
| `problemId` | integer(int64) | 是 | — | 题目 ID |
| `language` | string | 是 | — | 编程语言标识 |
| `code` | string | 是 | — | 业务状态码，0 为成功 |

### `SubmitResponse`

| 字段 | 类型 | 必填 | 约束 | 说明 |
| --- | --- | --- | --- | --- |
| `submissionId` | integer(int64) | 否 | — | 提交记录 ID |
| `status` | string | 否 | — | 状态（取值见各接口说明） |

### `TestCaseInput`

| 字段 | 类型 | 必填 | 约束 | 说明 |
| --- | --- | --- | --- | --- |
| `inputData` | string | 否 | — | 用例输入 |
| `expectedOutput` | string | 否 | — | 用例期望输出 |
| `sample` | boolean | 否 | — | 样例 |
| `scoreWeight` | integer(int32) | 否 | — | 用例分值权重 |
| `version` | string | 否 | — | — |

### `UpdateBody`

| 字段 | 类型 | 必填 | 约束 | 说明 |
| --- | --- | --- | --- | --- |
| `enabled` | boolean | 否 | — | 是否启用 |
| `baseUrl` | string | 否 | — | OpenAI 兼容接口基址 |
| `model` | string | 否 | — | 模型名称 |
| `apiKey` | string | 否 | — | API 密钥（只写不读） |

### `UpdateLessonRequest`

| 字段 | 类型 | 必填 | 约束 | 说明 |
| --- | --- | --- | --- | --- |
| `title` | string | 否 | — | 标题 |
| `sourceUrl` | string | 否 | — | 内容来源链接 |
| `licenseInfo` | string | 否 | — | 版权 / 授权信息 |
| `contentVersion` | string | 否 | — | 内容版本号，用于乐观锁 |
| `bodyMd` | string | 否 | — | Markdown 正文 |
| `blocks` | array<`BlockInput`> | 否 | — | 内容块列表 |

### `UpdateProfileRequest`

| 字段 | 类型 | 必填 | 约束 | 说明 |
| --- | --- | --- | --- | --- |
| `displayName` | string | 否 | 长度 1–64 | 展示昵称 |
| `targetRole` | string | 否 | — | 目标岗位 / 方向 |
| `prepareWeeks` | integer(int32) | 否 | — | 计划准备周数 |
| `avatarUrl` | string | 否 | — | 头像地址 |

### `UpsertProblemRequest`

| 字段 | 类型 | 必填 | 约束 | 说明 |
| --- | --- | --- | --- | --- |
| `slug` | string | 否 | — | URL 友好标识，全局唯一 |
| `title` | string | 否 | — | 标题 |
| `difficulty` | string | 否 | — | 难度（EASY / MEDIUM / HARD） |
| `descriptionMd` | string | 否 | — | Markdown 格式描述 |
| `hintMd` | string | 否 | — | 提示（Markdown） |
| `solutionMd` | string | 否 | — | 题解（Markdown） |
| `timeLimitMs` | integer(int32) | 否 | — | 时间限制（毫秒） |
| `memoryLimitMb` | integer(int32) | 否 | — | 内存限制（MB） |
| `sourceUrl` | string | 否 | — | 内容来源链接 |
| `licenseInfo` | string | 否 | — | 版权 / 授权信息 |
| `contentVersion` | string | 否 | — | 内容版本号，用于乐观锁 |
| `testCases` | array<`TestCaseInput`> | 否 | — | 测试用例列表 |

### `VoiceUploadResult`

| 字段 | 类型 | 必填 | 约束 | 说明 |
| --- | --- | --- | --- | --- |
| `sessionId` | integer(int64) | 否 | — | 会话 ID |
| `audioUri` | string | 否 | — | 音频文件地址 |
| `storageEnabled` | boolean | 否 | — | 是否持久化存储 |
| `stored` | boolean | 否 | — | 是否已持久化 |
| `transcript` | string | 否 | — | 转写文本 |
| `transcribed` | boolean | 否 | — | 是否已完成转写 |
| `note` | string | 否 | — | 备注 |

### `WeaknessItem`

| 字段 | 类型 | 必填 | 约束 | 说明 |
| --- | --- | --- | --- | --- |
| `id` | integer(int64) | 否 | — | 主键 ID |
| `sourceType` | string | 否 | — | 来源类型 |
| `sourceId` | integer(int64) | 否 | — | 来源对象 ID |
| `severity` | integer(int32) | 否 | — | 严重程度 |
| `suggestion` | string | 否 | — | 改进建议 |
| `knowledgePointId` | integer(int64) | 否 | — | 知识点 ID |
| `knowledgeCode` | string | 否 | — | 知识点编码 |
| `knowledgeName` | string | 否 | — | 知识点名称 |
| `createdAt` | string | 否 | — | 创建时间 |
| `relatedLessons` | array<`RelatedLesson`> | 否 | — | 关联课时 |
| `relatedProblems` | array<`RelatedProblem`> | 否 | — | 关联题目 |

### `WeaknessLink`

| 字段 | 类型 | 必填 | 约束 | 说明 |
| --- | --- | --- | --- | --- |
| `weaknessId` | integer(int64) | 否 | — | 薄弱点 ID |
| `knowledgePointId` | integer(int64) | 否 | — | 知识点 ID |
| `knowledgeCode` | string | 否 | — | 知识点编码 |
| `knowledgeName` | string | 否 | — | 知识点名称 |
| `suggestion` | string | 否 | — | 改进建议 |
| `relatedLessons` | array<`RelatedLessonRef`> | 否 | — | 关联课时 |
| `relatedProblems` | array<`RelatedProblemRef`> | 否 | — | 关联题目 |

<a id="mod-24"></a>

## 24. 附录 B：如何更新本文档

```bash
# 1. 启动 api 服务（或确认已在 8080 运行）
# 2. 拉取最新规范并重新生成
curl -sS http://localhost:8080/v3/api-docs -o openapi/openapi.generated.json
python scripts/gen_api_doc.py
```

接口有增删改时，重跑上述两条命令即可；若新增了模块或接口说明，在 `scripts/api-doc-desc.json` 里补 `modules` / `endpoints` 条目。

