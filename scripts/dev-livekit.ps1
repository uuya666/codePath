# 启动 LiveKit SFU（面试实时语音）；默认 profile，不随主栈启动
$ErrorActionPreference = 'Stop'
Set-Location (Join-Path $PSScriptRoot '..\deploy\docker')
docker compose --profile livekit up -d livekit
Write-Host 'Waiting for LiveKit 7880...'
$ok = $false
for ($i = 0; $i -lt 40; $i++) {
  $t = Test-NetConnection -ComputerName 127.0.0.1 -Port 7880 -WarningAction SilentlyContinue
  if ($t.TcpTestSucceeded) { $ok = $true; break }
  Start-Sleep -Seconds 1
}
if (-not $ok) { Write-Error 'LiveKit 未就绪（需 Docker）' }
Write-Host 'LIVEKIT_OK ws://127.0.0.1:7880'
Write-Host '启用面试 SFU（与 compose / application.yml 默认密钥一致，secret ≥32 字节）:'
Write-Host '  $env:CODEPATH_LIVEKIT_ENABLED = "true"'
Write-Host '  $env:CODEPATH_LIVEKIT_URL = "ws://127.0.0.1:7880"'
Write-Host '  $env:CODEPATH_LIVEKIT_API_KEY = "devkey"'
Write-Host '  $env:CODEPATH_LIVEKIT_API_SECRET = "codepath_livekit_dev_secret_32b!!"'
Write-Host '然后重启 API：.\scripts\dev-api.ps1'
Write-Host '未启用时面试仍可用：本机 WebRTC 信令 + /voice 存证 + 浏览器 TTS。'
