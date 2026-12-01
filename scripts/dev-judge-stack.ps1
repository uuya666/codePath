# 一键拉起「生产向」判题栈：MySQL + Redis + RocketMQ + 沙箱镜像 + API(produce) + Worker(consume)
# 用法：先确保 Docker 可用；本脚本会按序启动依赖并开两个 Java 进程提示。
$ErrorActionPreference = 'Stop'
if (-not $env:JAVA_HOME) {
  Write-Error '请设置 JAVA_HOME 为 JDK 17+'
}
$root = Split-Path $PSScriptRoot -Parent
Set-Location $root

Write-Host '== 1) MySQL / Redis / RocketMQ =='
& "$PSScriptRoot\dev-mysql.ps1"
& "$PSScriptRoot\dev-redis.ps1"
& "$PSScriptRoot\dev-rocketmq.ps1"

Write-Host '== 2) 构建沙箱镜像 =='
& "$PSScriptRoot\build-sandbox.ps1"

if (-not $env:CODEPATH_MYSQL_PORT) { $env:CODEPATH_MYSQL_PORT = '3307' }
if (-not $env:CODEPATH_ROCKETMQ_NAME_SERVER) { $env:CODEPATH_ROCKETMQ_NAME_SERVER = '127.0.0.1:9876' }
if (-not $env:CODEPATH_SANDBOX_IMAGE) { $env:CODEPATH_SANDBOX_IMAGE = 'codepath/sandbox:0.1' }

Write-Host '== 3) 打包 =='
mvn -q -pl codepath-api,codepath-judge-worker -am -DskipTests package

Write-Host ''
Write-Host '接下来请开两个终端：'
Write-Host '  A) API（只生产消息，不本地消费）：'
Write-Host '     $env:SPRING_PROFILES_ACTIVE="mysql"'
Write-Host '     $env:CODEPATH_JUDGE_QUEUE_MODE="rocketmq"'
Write-Host '     $env:CODEPATH_JUDGE_PRODUCE="true"'
Write-Host '     $env:CODEPATH_JUDGE_CONSUME="false"'
Write-Host '     $env:CODEPATH_JUDGE_EXECUTOR="docker"'
Write-Host '     $env:CODEPATH_REDIS_ENABLED="true"'
Write-Host '     $env:CODEPATH_JUDGE_SSE_SUBSCRIBE="true"'
Write-Host '     .\scripts\dev-api-rocketmq.ps1   # 或直接 java -jar codepath-api\target\...'
Write-Host ''
Write-Host '  B) Worker（消费 + 沙箱）：'
Write-Host '     .\scripts\dev-judge-worker.ps1'
Write-Host ''
Write-Host '可再开多个 Worker 做水平扩展（同一 consumer-group）。详见 docs/ops-stack.md'
