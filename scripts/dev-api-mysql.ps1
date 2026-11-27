# 以 mysql profile 启动 API（需先 .\scripts\dev-mysql.ps1）
$ErrorActionPreference = 'Stop'
if (-not $env:JAVA_HOME) {
  Write-Error '请设置 JAVA_HOME 为 JDK 17+'
}
Set-Location (Split-Path $PSScriptRoot -Parent)
mvn -q -DskipTests package
if (-not $env:CODEPATH_MYSQL_PORT) { $env:CODEPATH_MYSQL_PORT = '3307' }
$env:SPRING_PROFILES_ACTIVE = 'mysql'
& "$env:JAVA_HOME\bin\java.exe" -jar codepath-api\target\codepath-api-0.1.0-SNAPSHOT.jar --spring.profiles.active=mysql
