# 启动 RocketMQ NameServer + Broker（需 Docker）
$ErrorActionPreference = 'Stop'
Set-Location (Join-Path $PSScriptRoot '..\deploy\docker')
docker compose up -d rocketmq-namesrv rocketmq-broker
Write-Host 'Waiting for RocketMQ NameServer...'
$ok = $false
for ($i = 0; $i -lt 40; $i++) {
  $id = docker compose ps -q rocketmq-namesrv
  if ($id) {
    $h = docker inspect --format='{{.State.Health.Status}}' $id 2>$null
    if ($h -eq 'healthy') { $ok = $true; break }
    # 无 health 时用端口探测
    try {
      $tcp = Test-NetConnection -ComputerName 127.0.0.1 -Port 9876 -WarningAction SilentlyContinue
      if ($tcp.TcpTestSucceeded) { $ok = $true; break }
    } catch { }
  }
  Start-Sleep -Seconds 3
}
if (-not $ok) {
  Write-Error 'RocketMQ NameServer 未就绪，请检查: docker compose logs rocketmq-namesrv rocketmq-broker'
}
Write-Host 'RocketMQ_OK namesrv=127.0.0.1:9876'
Write-Host '启动 API 时设置: $env:CODEPATH_JUDGE_QUEUE_MODE="rocketmq"'
