# CodePath 开发上下文

> 供后续对话 / Agent 接续使用。产品边界以根目录 `README.md` 为准；本文件只记录**实现进度与运行事实**，不新增产品需求。
>
> 更新日期：2026-11-27（打卡成长值排行榜 / uni H5 骨架）

---

## 1. 当前阶段

**v0.1 平台化能力继续补齐。** 打卡、成长值流水、能力维度、排行榜已通；`apps/uni` 为移动端 H5 骨架（uni-app 页面约定）。

---

## 2. 运行事实

| 项 | 值 |
| --- | --- |
| 成长 | `/growth` · `POST /api/v1/growth/checkin` · `GET /growth/me` · `GET /growth/leaderboard` |
| 积分 | 打卡 5(+连续加成) / 完课 10 / AC 15 / 面试 25 / 发帖 8 |
| 移动端 | `apps/uni` · `.\scripts\dev-uni.ps1` · `:5175` |
| 迁移 | Flyway `V12__growth_checkin_leaderboard.sql` |

---

## 3. 本轮新增

- `GrowthService` + `GrowthAwarder` 钩子（完课/AC/面试/发帖）
- Web 成长中心页
- `apps/uni` Vue3 H5 + `pages.json` / `manifest.json`

刻意未做：原生微信小程序编译链、语音面试、完整 uni-app 微信构建。

---

## 4. 建议下一步

1. 语音面试（WebRTC / 录音上传）  
2. 将 `apps/uni` 迁入正式 `@dcloudio/uni-app` 并出微信小程序  
3. 成长值运营配置化  

**接续：`README.md` → 本文件 → `docs/mvp-defaults.yaml`。**
