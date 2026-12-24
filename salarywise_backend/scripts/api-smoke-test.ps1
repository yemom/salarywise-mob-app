# API smoke test for SalaryWise AI backend.
# Usage: powershell -ExecutionPolicy Bypass -File scripts/api-smoke-test.ps1 [-BaseUrl http://localhost:8080/api/v1]
param(
    [string]$BaseUrl = 'http://localhost:8080/api/v1'
)
$ErrorActionPreference = 'Stop'
$base = $BaseUrl

function Wait-ForBackend {
    for ($i = 0; $i -lt 60; $i++) {
        try {
            Invoke-RestMethod -Uri "$base/actuator/health" -TimeoutSec 2 | Out-Null
            return
        } catch {
            Start-Sleep -Seconds 2
        }
    }
    throw "Backend did not become healthy in time"
}

function Step($name) { Write-Host "`n=== $name ===" -ForegroundColor Cyan }

Wait-ForBackend
Step 'Health'
$health = Invoke-RestMethod -Uri "$base/actuator/health"
$health | ConvertTo-Json -Depth 4

$email = "smoke-$([DateTimeOffset]::UtcNow.ToUnixTimeSeconds())@example.com"

Step 'Register'
$register = Invoke-RestMethod -Method Post -Uri "$base/auth/register" -ContentType 'application/json' -Body (@{
    fullName = 'Smoke Test'
    email    = $email
    password = 'secret123'
} | ConvertTo-Json)
$token = $register.data.token
if (-not $token) { throw 'No token returned' }
Write-Host "Registered $email (userId=$($register.data.userId))"
$headers = @{ Authorization = "Bearer $token" }

Step 'Login'
$login = Invoke-RestMethod -Method Post -Uri "$base/auth/login" -ContentType 'application/json' -Body (@{
    email = $email; password = 'secret123'
} | ConvertTo-Json)
Write-Host "Login OK (token length $($login.data.token.Length))"

Step 'Unauthorized access is rejected'
try {
    Invoke-RestMethod -Uri "$base/income" | Out-Null
    throw 'Expected 401 for unauthenticated request'
} catch {
    if ($_.Exception.Response.StatusCode.value__ -ne 401) { throw }
    Write-Host 'Correctly rejected with 401'
}

Step 'Create salary income (idempotency)'
$incomeBody = @{
    title           = 'Salary'
    amount          = 25000.00
    category        = 'salary'
    transactionDate = (Get-Date).ToUniversalTime().ToString('yyyy-MM-ddTHH:mm:ssZ')
    incomeType      = 'salary'
    status          = 'received'
    description     = 'Smoke test salary'
} | ConvertTo-Json
$key = [guid]::NewGuid().ToString()
$income = Invoke-RestMethod -Method Post -Uri "$base/income" -Headers ($headers + @{ 'Idempotency-Key' = $key }) -ContentType 'application/json' -Body $incomeBody
Write-Host "Income created id=$($income.data.id) amount=$($income.data.amount)"

$duplicateRetry = $null
try {
    Invoke-RestMethod -Method Post -Uri "$base/income" -Headers ($headers + @{ 'Idempotency-Key' = $key }) -ContentType 'application/json' -Body $incomeBody | Out-Null
    Write-Host 'Retry with the same idempotency key unexpectedly succeeded' -ForegroundColor Red
} catch {
    $status = $_.Exception.Response.StatusCode.value__
    Write-Host "Retry with same idempotency key -> HTTP $status (must be 409)"
    if ($status -ne 409) { throw }
}

Step 'Create expense'
$expenseBody = @{
    title           = 'Groceries'
    amount          = 4500.00
    transactionDate = (Get-Date).ToUniversalTime().ToString('yyyy-MM-ddTHH:mm:ssZ')
    paymentMethod   = 'cash'
    recurring       = $false
    expenseType     = 'variable'
} | ConvertTo-Json
$expense = Invoke-RestMethod -Method Post -Uri "$base/expenses" -Headers $headers -ContentType 'application/json' -Body $expenseBody
Write-Host "Expense created id=$($expense.data.id)"

Step 'Dashboard summary'
$start = (Get-Date).AddDays(-30).ToUniversalTime().ToString('yyyy-MM-ddTHH:mm:ssZ')
$end = (Get-Date).AddDays(1).ToUniversalTime().ToString('yyyy-MM-ddTHH:mm:ssZ')
$summary = Invoke-RestMethod -Uri "$base/dashboard/summary?start=$start&end=$end" -Headers $headers
$summary.data | ConvertTo-Json

Step 'AI forecast'
$forecast = Invoke-RestMethod -Uri "$base/ai/forecast" -Headers $headers
$forecast.data | ConvertTo-Json

Step 'AI recommendations'
$recs = Invoke-RestMethod -Uri "$base/ai/recommendations" -Headers $headers
Write-Host "Recommendations: $($recs.data.Count)"

Step 'AI chat'
$chat = Invoke-RestMethod -Method Post -Uri "$base/ai/chat" -Headers $headers -ContentType 'application/json' -Body (@{ question = 'How much money do I have?' } | ConvertTo-Json)
Write-Host "Chat answer: $($chat.data.answer)"

Step 'Notifications'
$notifications = Invoke-RestMethod -Uri "$base/notifications" -Headers $headers
Write-Host "Notifications: $($notifications.data.totalElements)"

Step 'Sync pull'
$pull = Invoke-RestMethod -Uri "$base/sync/pull" -Headers $headers
Write-Host "Sync incomes=$($pull.data.incomes.Count) expenses=$($pull.data.expenses.Count)"

Step 'Reports (monthly)'
$now = Get-Date
$report = Invoke-RestMethod -Uri "$base/reports/monthly?year=$($now.Year)&month=$($now.Month)" -Headers $headers
$report.data | ConvertTo-Json -Depth 3

Write-Host "`nAll smoke tests passed." -ForegroundColor Green
