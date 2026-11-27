# MySQL + RocketMQ + Docker 沙箱启动 API
$ErrorActionPreference = 'Stop'
if (-not $env:JAVA_HOME) {
  Write-Error '请设置 JAVA_HOME 为 JDK 17+'
}
Set-Location (Split-Path $PSScriptRoot -Parent)
if (-not $env:CODEPATH_MYSQL_PORT) { $env:CODEPATH_MYSQL_PORT = '3307' }
$env:SPRING_PROFILES_ACTIVE = 'mysql'
$env:CODEPATH_JUDGE_QUEUE_MODE = $(if ($env:CODEPATH_JUDGE_QUEUE_MODE) { $env:CODEPATH_JUDGE_QUEUE_MODE } else { 'rocketmq' })
$env:CODEPATH_JUDGE_EXECUTOR = 'docker'
if (-not $env:CODEPATH_ROCKETMQ_NAME_SERVER) { $env:CODEPATH_ROCKETMQ_NAME_SERVER = '127.0.0.1:9876' }
if (-not $env:CODEPATH_SANDBOX_IMAGE) { $env:CODEPATH_SANDBOX_IMAGE = 'codepath/sandbox:0.1' }
if ($env:DEEPSEEK_API_KEY -and -not $env:CODEPATH_OPENAI_API_KEY) {
  $env:CODEPATH_OPENAI_API_KEY = $env:DEEPSEEK_API_KEY
  if (-not $env:CODEPATH_OPENAI_BASE_URL) { $env:CODEPATH_OPENAI_BASE_URL = 'https://api.deepseek.com/v1' }
  if (-not $env:CODEPATH_OPENAI_MODEL) { $env:CODEPATH_OPENAI_MODEL = 'deepseek-chat' }
}
& "$PSScriptRoot\build-sandbox.ps1"
mvn -q -DskipTests package
& "$env:JAVA_HOME\bin\java.exe" -jar codepath-api\target\codepath-api-0.1.0-SNAPSHOT.jar --spring.profiles.active=mysql
