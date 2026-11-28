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

- 首页 / 学习域与课程列表 / 个性化计划
- AI 面试（精简文本流程）/ 错题本
- 成长打卡与排行榜 / 登录

桌面完整能力仍在 `apps/web`（Monaco 判题、SSE 追问、实时语音等）。

## 迁入正式 uni-app（后续）

1. 使用 `@dcloudio/uvm` / 官方脚手架创建同名 pages  
2. 将 `src/pages/*` 改为 `.vue` 单文件并替换 `RouterLink` → `navigator`  
3. 用微信开发者工具打开 `dist/dev/mp-weixin` 预览  

本仓库刻意未捆绑完整微信构建链，避免本机缺 CLI / 证书时阻塞 H5 演示。
