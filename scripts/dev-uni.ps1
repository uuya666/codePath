# 启动移动端 H5 骨架（apps/uni :5175）
$ErrorActionPreference = 'Stop'
$root = Split-Path $PSScriptRoot -Parent
Set-Location (Join-Path $root 'apps\uni')
if (-not (Test-Path 'node_modules')) {
  pnpm install
}
pnpm dev
