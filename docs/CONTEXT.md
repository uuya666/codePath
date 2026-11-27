# CodePath 开发上下文

> 供后续对话 / Agent 接续使用。产品边界以根目录 `README.md` 为准；本文件只记录**实现进度与运行事实**，不新增产品需求。
>
> 更新日期：2026-11-27（成长值运营配置 / 语音面试录音上传）

---

## 1. 当前阶段

**v0.1 平台化能力继续补齐。** 成长值动作积分可运营配置；AI 面试支持浏览器录音上传与可选 Whisper 转写（不支持端点时降级为手输）。

---

## 2. 运行事实

| 项 | 值 |
| --- | --- |
| 成长配置 | Admin `/growth` · `GET/PUT /api/v1/admin/growth/actions` · 表 `growth_action_config` |
| 语音面试 | Web「语音回答」· `POST /api/v1/interviews/{id}/voice` · 提交时可带 `audioUri` |
| 转写 | `codepath.ai.speech.*` / `CODEPATH_SPEECH_*`；无端点或失败则只提示手输 |
| 录音存储 | 需 `CODEPATH_STORAGE_ENABLED=true`（local/minio）；关闭时仍可转写尝试 |
| 迁移 | Flyway `V13__growth_config_voice.sql` |

---

## 3. 本轮新增

- `growth_action_config` + `GrowthService` 读库发分 / Admin 配置页
- `SpeechToTextClient` + 面试语音上传；`interview_message.audio_uri`
- 分块图标此前已接到 Home / CourseCenter（`/icons/categories/*.svg`）

刻意未做：完整 WebRTC 实时对话、微信小程序正式构建链、ES / nsjail 深化。

---

## 4. 建议下一步

1. 将 `apps/uni` 迁入正式 `@dcloudio/uni-app` 并出微信小程序  
2. ES 替换 LIKE 检索（可选）  
3. 语音实时对话（WebRTC）或面试官角色扩展  

**接续：`README.md` → 本文件 → `docs/mvp-defaults.yaml`。**
