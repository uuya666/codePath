# 写入 Docker Desktop daemon.json 国内镜像加速（DaoCloud），需管理员或 Docker Desktop 重启后生效
$ErrorActionPreference = 'Stop'
$path = Join-Path $env:USERPROFILE '.docker\daemon.json'
New-Item -ItemType Directory -Force -Path (Split-Path $path) | Out-Null
$json = @'
{
  "registry-mirrors": [
    "https://docker.m.daocloud.io"
  ]
}
'@
if (Test-Path $path) {
  Copy-Item $path "$path.bak-$(Get-Date -Format 'yyyyMMddHHmmss')" -Force
}
Set-Content -Path $path -Value $json -Encoding UTF8
Write-Host "Wrote $path"
Write-Host '请重启 Docker Desktop 后执行: docker info | findstr Mirror'
