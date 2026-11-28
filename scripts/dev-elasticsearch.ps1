# 启动可选 Elasticsearch（compose profile: es）
$ErrorActionPreference = 'Stop'
$root = Split-Path $PSScriptRoot -Parent
Set-Location (Join-Path $root 'deploy\docker')
docker compose --profile es up -d elasticsearch
if ($LASTEXITCODE -ne 0) { Write-Error 'elasticsearch start failed' }
Write-Host 'Waiting for ES :9200 ...'
for ($i = 0; $i -lt 40; $i++) {
  try {
    $r = Invoke-WebRequest -Uri 'http://127.0.0.1:9200' -UseBasicParsing -TimeoutSec 2
    if ($r.StatusCode -eq 200) {
      Write-Host 'ELASTICSEARCH_OK'
      Write-Host '启用检索: API 默认 CODEPATH_SEARCH_BACKEND=auto（ES 就绪即 hybrid）；或显式 elasticsearch'
      exit 0
    }
  } catch {
    Start-Sleep -Seconds 3
  }
}
Write-Error 'elasticsearch not ready'
