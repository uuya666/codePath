# 检查判题沙箱镜像是否就绪；可选跑一条最小 Python 用例
$ErrorActionPreference = 'Stop'
$tag = if ($env:CODEPATH_SANDBOX_IMAGE) { $env:CODEPATH_SANDBOX_IMAGE } else { 'codepath/sandbox:0.1' }

function Has-Docker {
  try {
    docker version --format '{{.Server.Version}}' 2>$null | Out-Null
    return ($LASTEXITCODE -eq 0)
  } catch {
    return $false
  }
}

if (-not (Has-Docker)) {
  Write-Host 'SANDBOX_VERIFY_SKIP docker 不可用（未安装或未启动）'
  Write-Host '安装 Docker Desktop 后执行: .\scripts\build-sandbox.ps1'
  exit 0
}

$inspect = docker image inspect $tag 2>$null
if ($LASTEXITCODE -ne 0) {
  Write-Host "SANDBOX_IMAGE_MISSING $tag"
  Write-Host '请先: .\scripts\build-sandbox.ps1'
  exit 1
}
Write-Host "SANDBOX_IMAGE_OK $tag"

$runSmoke = $args -contains '-Smoke'
if (-not $runSmoke) {
  Write-Host '提示: 加 -Smoke 可跑镜像内最小 Python 冒烟（需几秒）'
  Write-Host 'API 侧: 保持 CODEPATH_JUDGE_EXECUTOR=auto（有镜像则 docker），或强制 docker'
  exit 0
}

$work = Join-Path $env:TEMP ("codepath-sandbox-smoke-" + [guid]::NewGuid().ToString('N'))
New-Item -ItemType Directory -Path $work | Out-Null
try {
  Set-Content -Path (Join-Path $work 'Main.py') -Value "print(int(input())+int(input()))" -Encoding ascii
  Set-Content -Path (Join-Path $work 'stdin.txt') -Value "1`n2`n" -Encoding ascii
  # 与生产一致：无网络；把工作目录挂到 /work
  $out = docker run --rm --network=none `
    --cpus=1 --memory=256m --pids-limit=64 `
    -v "${work}:/work" -w /work `
    $tag python /work/Main.py
  if ($LASTEXITCODE -ne 0) {
    Write-Error "smoke run failed: $out"
  }
  $got = ($out | Out-String).Trim()
  if ($got -ne '3') {
    Write-Error "smoke unexpected output: '$got' (want 3)"
  }
  Write-Host 'SANDBOX_SMOKE_OK python print(1+2) -> 3'
} finally {
  Remove-Item -Recurse -Force $work -ErrorAction SilentlyContinue
}
