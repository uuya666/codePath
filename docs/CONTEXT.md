# CodePath 开发上下文

> 供后续对话 / Agent 接续使用。产品边界以根目录 `README.md` 为准；本文件只记录**实现进度与运行事实**，不新增产品需求。
>
> 更新日期：2026-12-01（删除比赛）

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

- 删除比赛：服务端 / 用户端 / 运营后台 / 提交 contestId；Flyway `V37__drop_contest_again.sql`
- README 与 ops-stack 去掉比赛相关描述

---

## 4. 建议下一步

1. Kotlin 等语言或运营侧配额面板  
2. 勿主动做微信 / LiveKit / 比赛  

**接续：`README.md` → 本文件 → `docs/ops-stack.md`。**
