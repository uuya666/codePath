# 启动本地 MySQL / Redis / MinIO（MVP 可选依赖）
$ErrorActionPreference = 'Stop'
Set-Location (Join-Path $PSScriptRoot '..\deploy\docker')
docker compose up -d mysql
Write-Host 'Waiting for MySQL healthy...'
$ok = $false
for ($i = 0; $i -lt 40; $i++) {
  $id = docker compose ps -q mysql
  if ($id) {
    $h = docker inspect --format='{{.State.Health.Status}}' $id 2>$null
    if ($h -eq 'healthy') { $ok = $true; break }
  }
  Start-Sleep -Seconds 3
}
if (-not $ok) {
  Write-Error 'MySQL 未进入 healthy，请检查 docker compose logs mysql'
}
$port = if ($env:CODEPATH_MYSQL_PORT) { $env:CODEPATH_MYSQL_PORT } else { '3307' }
Write-Host "MySQL_OK host=localhost port=$port  user=codepath pass=codepath db=codepath"
Write-Host '然后运行: .\scripts\dev-api-mysql.ps1'
