# CodePath 移动端（uni-app 约定骨架）

当前为 **Vue3 + Vite H5** 实现，目录与 `pages.json` / `manifest.json` 对齐 uni-app 约定，便于后续迁入 `@dcloudio/uni-app` / 微信小程序。

## 运行

```powershell
# 先启动 API :8080
cd apps/uni
pnpm install
pnpm dev
```

浏览器打开 http://localhost:5175

## 已覆盖

- 首页 / 学习域与课程列表 / 成长打卡与排行榜 / 登录

桌面完整能力仍在 `apps/web`（判题编辑器、AI 面试 SSE 等）。
