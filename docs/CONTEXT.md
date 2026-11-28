# CodePath 开发上下文

> 供后续对话 / Agent 接续使用。产品边界以根目录 `README.md` 为准；本文件只记录**实现进度与运行事实**，不新增产品需求。
>
> 更新日期：2026-11-28（LLM 自适应面试追问）

---

## 1. 当前阶段

**v0.1 平台化（跳过微信）。** 面试回答后优先 LLM 生成追问（`interview_followup`）；失败/无模型/配额用尽则降级题库。`plan_json` 含 `bankCursor` + `followupsUsed`/`maxFollowups`。

---

## 2. 运行事实

| 项 | 值 |
| --- | --- |
| 追问 | `InterviewService.resolveNextQuestion` → `tryLlmFollowup` |
| 题库游标 | `bankCursor`（开场后为 1）；自适应追问不推进游标 |
| SSE | `delta` 按词块/标点推送（非模型真流式） |
| 降级 | template Provider 或 schema 失败 → `nextBankQuestion` |

暂缓：微信；LiveKit Ingress 真推媒体；Docker 判题默认。

---

## 3. 本轮新增

- LLM 自适应追问 + 题库游标  
- 词块 SSE delta  

---

## 4. 建议下一步

1. Docker 沙箱作为常规判题路径  
2. LlmProvider 真流式（若 SDK 支持）  
3. ES hybrid 可选默认  

**接续：`README.md` → 本文件。勿主动做微信。**
