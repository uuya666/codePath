# Live API smoke: login → courses / problems / search / community / growth / resume
# Usage: .\scripts\smoke-api.ps1 [-BaseUrl http://localhost:8080]
param(
  [string]$BaseUrl = "http://localhost:8080"
)

$ErrorActionPreference = "Stop"
$api = "$BaseUrl/api/v1"

function Assert-Ok($resp, $label) {
  if ($null -eq $resp) { throw "$label : empty response" }
  if ($resp.code -ne 0) { throw "$label : code=$($resp.code) msg=$($resp.message)" }
  Write-Host "  OK  $label"
}

Write-Host "Smoke against $api"

$login = Invoke-RestMethod -Method Post -Uri "$api/auth/login" -ContentType "application/json" `
  -Body '{"username":"demo","password":"demo123"}'
Assert-Ok $login "login"
$token = $login.data.token
$auth = @{ Authorization = "Bearer $token" }

Assert-Ok (Invoke-RestMethod -Uri "$api/auth/me" -Headers $auth) "auth me"
Assert-Ok (Invoke-RestMethod -Uri "$api/favorites/courses" -Headers $auth) "favorites list"
Assert-Ok (Invoke-RestMethod -Uri "$api/problems/daily") "daily problem"
Assert-Ok (Invoke-RestMethod -Uri "$api/courses" -Headers $auth) "courses"
Assert-Ok (Invoke-RestMethod -Uri "$api/problems") "problems"
Assert-Ok (Invoke-RestMethod -Uri "$api/problems/progress" -Headers $auth) "problem progress"
Assert-Ok (Invoke-RestMethod -Uri "$api/submissions?limit=10" -Headers $auth) "my submissions"
Assert-Ok (Invoke-RestMethod -Uri "$api/search?q=Java") "search"
Assert-Ok (Invoke-RestMethod -Uri "$api/community/posts?limit=5") "community posts"
Assert-Ok (Invoke-RestMethod -Uri "$api/growth/me" -Headers $auth) "growth me"
Assert-Ok (Invoke-RestMethod -Uri "$api/growth/leaderboard?type=points&limit=5") "growth board"
Assert-Ok (Invoke-RestMethod -Uri "$api/resumes" -Headers $auth) "resumes"
Assert-Ok (Invoke-RestMethod -Uri "$api/training/dashboard" -Headers $auth) "training"
Assert-Ok (Invoke-RestMethod -Uri "$api/interviews?limit=5" -Headers $auth) "interview history"

Write-Host "Smoke passed."
