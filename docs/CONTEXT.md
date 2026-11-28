# CodePath 开发上下文

> 供后续对话 / Agent 接续使用。产品边界以根目录 `README.md` 为准；本文件只记录**实现进度与运行事实**，不新增产品需求。
>
> 更新日期：2026-11-28（平台冒烟 + Footer）

---

## 1. 当前阶段

**v0.1 平台化（跳过微信）。** Web/Admin UX 对齐后，补齐登录→学/练/赛/社/成长/简历 API 冒烟。

---

## 2. 运行事实

| 项 | 值 |
| --- | --- |
| API 冒烟（测试） | `MvpApiTest#platformJourneySmoke` |
| API 冒烟（本机） | `scripts/smoke-api.ps1` |
| ES / 沙箱 | CI 仅 `workflow_dispatch` |

暂缓：微信；LiveKit Ingress。

---

## 3. 本轮新增

- `platformJourneySmoke`：课程/题库/检索/比赛/社区/成长/简历/训练（已通过）  
- `scripts/smoke-api.ps1` 本机验活  
- HomeFooter：比赛入口；去重重复链接  
- 修复：公开 GET `/api/v1/contests/**`（列表/详情/榜/SSE）  

---

## 4. 建议下一步

1. 其它体验打磨 / 全量 `mvn test` 回归  
2. 本机可再跑 `scripts/smoke-api.ps1`  

**接续：`README.md` → 本文件。勿主动做微信。**
