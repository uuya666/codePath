# 将 apps/uni 页面迁入官方 @dcloudio/uni-app（mp-weixin）的辅助脚本。
# 不自动覆盖现有 H5 骨架；生成旁路目录 apps/uni-mp 供对照迁移。
$ErrorActionPreference = 'Stop'
$root = Split-Path $PSScriptRoot -Parent
$target = Join-Path $root 'apps\uni-mp'

Write-Host @"
CodePath uni → 微信小程序脚手架步骤

1) 安装官方 CLI（任选其一）:
   npm i -g @dcloudio/uvm
   npx degit dcloudio/uni-preset-vue#vite-ts `"$target`"

2) 将以下页面从 apps/uni/src/pages 拷入 uni-mp/src/pages:
   HomePage / LearnPage / PlanPage / InterviewPage
   MistakesPage / GrowthPage / MePage / LoginPage

3) 用 apps/uni/src/shims/uni.ts 与 api.ts 替换小程序请求层
   （正式环境改为全局 uni.request，去掉 H5 localStorage 分支）

4) pages.json / tabBar 已与 apps/uni/pages.json 对齐，可直接对照合并

5) 构建（uni-mp 已排除出 pnpm workspace，需独立安装）:
   cd apps/uni-mp
   pnpm install --ignore-workspace
   pnpm build:mp-weixin
   # 用微信开发者工具打开 dist/build/mp-weixin

当前 H5 骨架仍用:  .\scripts\dev-uni.ps1
"@

if (Test-Path $target) {
  Write-Host "已存在 $target ，跳过 degit。请按上方步骤手工合并页面。"
  exit 0
}

$degit = Get-Command npx -ErrorAction SilentlyContinue
if (-not $degit) {
  Write-Host "未找到 npx，请先安装 Node.js 后重跑本脚本或手工 degit。"
  exit 1
}

Write-Host "正在生成 $target ..."
Push-Location $root
try {
  npx --yes degit dcloudio/uni-preset-vue#vite-ts "apps/uni-mp"
  Write-Host "完成。请按步骤 2–5 迁移页面。"
} catch {
  Write-Host "degit 失败: $_"
  Write-Host "可手工执行: npx degit dcloudio/uni-preset-vue#vite-ts apps/uni-mp"
  exit 1
} finally {
  Pop-Location
}
