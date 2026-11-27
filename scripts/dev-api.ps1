# 使用 JAVA_HOME（需 JDK 17+）启动 API；勿使用 PATH 上的 Java 8
$ErrorActionPreference = 'Stop'
if (-not $env:JAVA_HOME) {
  Write-Error '请设置 JAVA_HOME 为 JDK 17+（当前 Maven 使用的 JDK 即可）'
}
Set-Location (Split-Path $PSScriptRoot -Parent)
mvn -q -DskipTests package
& "$env:JAVA_HOME\bin\java.exe" -jar codepath-api\target\codepath-api-0.1.0-SNAPSHOT.jar
