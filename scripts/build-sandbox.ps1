# 构建 CodePath 判题沙箱镜像（Linux 容器，需 Docker）
$ErrorActionPreference = 'Stop'
$root = Split-Path $PSScriptRoot -Parent
$dir = Join-Path $root 'deploy\docker\sandbox'
# 保证 run.sh 为 LF，避免容器内 bash 解析失败
$run = Join-Path $dir 'run.sh'
$raw = [System.IO.File]::ReadAllText($run) -replace "`r`n", "`n" -replace "`r", "`n"
[System.IO.File]::WriteAllText($run, $raw)

$tag = if ($env:CODEPATH_SANDBOX_IMAGE) { $env:CODEPATH_SANDBOX_IMAGE } else { 'codepath/sandbox:0.1' }
Write-Host "Building $tag from $dir ..."
docker build -t $tag $dir
if ($LASTEXITCODE -ne 0) { Write-Error 'sandbox image build failed' }
Write-Host "SANDBOX_IMAGE_OK $tag"
Write-Host 'API 默认 CODEPATH_JUDGE_EXECUTOR=auto：镜像就绪后自动用 Docker 沙箱'
Write-Host '强制沙箱: $env:CODEPATH_JUDGE_EXECUTOR="docker"'
Write-Host '加固: cap-drop / no-new-privileges / seccomp；镜像内 nsjail 可用则自动包裹'
Write-Host '验证: docker image inspect' $tag
