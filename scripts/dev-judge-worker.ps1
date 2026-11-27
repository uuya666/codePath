# 独立判题 Worker（RocketMQ Consumer + 沙箱）
$ErrorActionPreference = 'Stop'
if (-not $env:JAVA_HOME) {
  Write-Error '请设置 JAVA_HOME 为 JDK 17+'
}
Set-Location (Split-Path $PSScriptRoot -Parent)
if (-not $env:CODEPATH_MYSQL_PORT) { $env:CODEPATH_MYSQL_PORT = '3307' }
if (-not $env:CODEPATH_ROCKETMQ_NAME_SERVER) { $env:CODEPATH_ROCKETMQ_NAME_SERVER = '127.0.0.1:9876' }
if (-not $env:CODEPATH_JUDGE_EXECUTOR) { $env:CODEPATH_JUDGE_EXECUTOR = 'docker' }
if (-not $env:CODEPATH_SANDBOX_IMAGE) { $env:CODEPATH_SANDBOX_IMAGE = 'codepath/sandbox:0.1' }
if (-not $env:CODEPATH_WORKER_PORT) { $env:CODEPATH_WORKER_PORT = '8081' }
if (-not $env:CODEPATH_REDIS_ENABLED) { $env:CODEPATH_REDIS_ENABLED = 'true' }
if (-not $env:CODEPATH_JUDGE_SSE_PUBLISH) { $env:CODEPATH_JUDGE_SSE_PUBLISH = 'true' }
if (-not $env:CODEPATH_JUDGE_SSE_SUBSCRIBE) { $env:CODEPATH_JUDGE_SSE_SUBSCRIBE = 'false' }
$env:CODEPATH_WORKER_DB_URL = "jdbc:mysql://localhost:$($env:CODEPATH_MYSQL_PORT)/codepath?useSSL=false&allowPublicKeyRetrieval=true&serverTimezone=UTC&characterEncoding=utf8"
mvn -q -pl codepath-judge-worker -am -DskipTests package
& "$env:JAVA_HOME\bin\java.exe" -jar codepath-judge-worker\target\codepath-judge-worker-0.1.0-SNAPSHOT.jar
