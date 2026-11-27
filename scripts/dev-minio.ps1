# 启动 MinIO（对象存储：代码快照 / 报告 / 简历）
$ErrorActionPreference = 'Stop'
$root = Split-Path $PSScriptRoot -Parent
Set-Location (Join-Path $root 'deploy\docker')
$env:Path = "G:\develop\Docker\Docker\resources\bin;" + $env:Path
docker compose up -d minio
if ($LASTEXITCODE -ne 0) { Write-Error 'minio start failed' }
Write-Host 'MINIO_OK http://127.0.0.1:9000 (console :9001)'
Write-Host '账号 minio / miniocodepath'
Write-Host '启用: $env:CODEPATH_STORAGE_ENABLED="true"; $env:CODEPATH_STORAGE_TYPE="minio"'
Write-Host '若镜像拉失败，改用本地目录: $env:CODEPATH_STORAGE_ENABLED="true"; $env:CODEPATH_STORAGE_TYPE="local"'
