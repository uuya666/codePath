# 启动 Redis（访客限流可选依赖）
$ErrorActionPreference = 'Stop'
Set-Location (Join-Path $PSScriptRoot '..\deploy\docker')
docker compose up -d redis
Write-Host 'Waiting for Redis 6379...'
$ok = $false
for ($i = 0; $i -lt 30; $i++) {
  $t = Test-NetConnection -ComputerName 127.0.0.1 -Port 6379 -WarningAction SilentlyContinue
  if ($t.TcpTestSucceeded) { $ok = $true; break }
  Start-Sleep -Seconds 1
}
if (-not $ok) { Write-Error 'Redis 未就绪' }
Write-Host 'REDIS_OK 127.0.0.1:6379'
Write-Host '启用限流: $env:CODEPATH_REDIS_ENABLED="true"'
