# Pastebin Lite - Test Script for Windows PowerShell
# Usage: .\test-all.ps1 "https://your-app.vercel.app"

param(
    [string]$BaseUrl = "http://localhost:3000"
)

Write-Host "========================================" -ForegroundColor Blue
Write-Host "  Pastebin Lite - Test Suite" -ForegroundColor Blue
Write-Host "========================================" -ForegroundColor Blue
Write-Host "Testing URL: $BaseUrl`n" -ForegroundColor Yellow

$TestsPassed = 0
$TestsFailed = 0

function Test-Result {
    param([bool]$Pass, [string]$Message)
    if ($Pass) {
        Write-Host "✓ PASSED: $Message" -ForegroundColor Green
        $script:TestsPassed++
    } else {
        Write-Host "✗ FAILED: $Message" -ForegroundColor Red
        $script:TestsFailed++
    }
}

# Test 1: Health Check
Write-Host "`nTest 1: Health Check" -ForegroundColor Blue
try {
    $health = Invoke-RestMethod -Uri "$BaseUrl/api/healthz" -Method Get
    Test-Result ($health.ok -eq $true) "Health check returns ok:true"
} catch {
    Test-Result $false "Health check failed: $_"
}

# Test 2: Create Simple Paste
Write-Host "`nTest 2: Create Simple Paste" -ForegroundColor Blue
try {
    $body = @{content="Hello, World!"} | ConvertTo-Json
    $create = Invoke-RestMethod -Uri "$BaseUrl/api/pastes" -Method Post -Body $body -ContentType "application/json"
    $pasteId = $create.id
    Test-Result ($null -ne $pasteId) "Create paste returns valid ID: $pasteId"
} catch {
    Test-Result $false "Failed to create paste: $_"
}

# Test 3: Fetch Paste via API
Write-Host "`nTest 3: Fetch Paste via API" -ForegroundColor Blue
try {
    $fetch = Invoke-RestMethod -Uri "$BaseUrl/api/pastes/$pasteId" -Method Get
    Test-Result ($fetch.content -eq "Hello, World!") "Fetch returns correct content"
} catch {
    Test-Result $false "Fetch failed: $_"
}

# Test 4: Create Paste with TTL
Write-Host "`nTest 4: Create Paste with TTL" -ForegroundColor Blue
try {
    $body = @{content="TTL Test"; ttl_seconds=60} | ConvertTo-Json
    $ttlCreate = Invoke-RestMethod -Uri "$BaseUrl/api/pastes" -Method Post -Body $body -ContentType "application/json"
    $ttlId = $ttlCreate.id
    $ttlFetch = Invoke-RestMethod -Uri "$BaseUrl/api/pastes/$ttlId" -Method Get
    Test-Result ($null -ne $ttlFetch.expires_at) "Paste with TTL has expires_at: $($ttlFetch.expires_at)"
} catch {
    Test-Result $false "TTL test failed: $_"
}

# Test 5: Create Paste with Max Views
Write-Host "`nTest 5: Create Paste with Max Views (2 views)" -ForegroundColor Blue
try {
    $body = @{content="View Test"; max_views=2} | ConvertTo-Json
    $viewCreate = Invoke-RestMethod -Uri "$BaseUrl/api/pastes" -Method Post -Body $body -ContentType "application/json"
    $viewId = $viewCreate.id
    
    # First fetch
    $first = Invoke-RestMethod -Uri "$BaseUrl/api/pastes/$viewId" -Method Get
    Test-Result ($first.remaining_views -eq 1) "First fetch: remaining_views = 1"
    
    # Second fetch
    $second = Invoke-RestMethod -Uri "$BaseUrl/api/pastes/$viewId" -Method Get
    Test-Result ($second.remaining_views -eq 0) "Second fetch: remaining_views = 0"
    
    # Third fetch should fail with 404
    try {
        $third = Invoke-RestMethod -Uri "$BaseUrl/api/pastes/$viewId" -Method Get
        Test-Result $false "Third fetch should return 404"
    } catch {
        Test-Result ($_.Exception.Response.StatusCode.value__ -eq 404) "Third fetch returns 404 (view limit exceeded)"
    }
} catch {
    Test-Result $false "View limit test failed: $_"
}

# Test 6: Invalid Input
Write-Host "`nTest 6: Invalid Input Handling" -ForegroundColor Blue
try {
    $body = @{content=""} | ConvertTo-Json
    Invoke-RestMethod -Uri "$BaseUrl/api/pastes" -Method Post -Body $body -ContentType "application/json"
    Test-Result $false "Empty content should return 400"
} catch {
    Test-Result ($_.Exception.Response.StatusCode.value__ -eq 400) "Empty content returns 400"
}

# Test 7: Non-existent Paste
Write-Host "`nTest 7: Non-existent Paste" -ForegroundColor Blue
try {
    Invoke-RestMethod -Uri "$BaseUrl/api/pastes/nonexistent123" -Method Get
    Test-Result $false "Non-existent paste should return 404"
} catch {
    Test-Result ($_.Exception.Response.StatusCode.value__ -eq 404) "Non-existent paste returns 404"
}

# Test 8: Max Views = 1
Write-Host "`nTest 8: Paste with Max Views = 1" -ForegroundColor Blue
try {
    $body = @{content="One View"; max_views=1} | ConvertTo-Json
    $oneView = Invoke-RestMethod -Uri "$BaseUrl/api/pastes" -Method Post -Body $body -ContentType "application/json"
    $oneViewId = $oneView.id
    
    # First fetch should work
    $firstFetch = Invoke-RestMethod -Uri "$BaseUrl/api/pastes/$oneViewId" -Method Get
    Test-Result ($firstFetch.content -eq "One View") "Max views=1: first fetch succeeds"
    
    # Second fetch should fail
    try {
        $secondFetch = Invoke-RestMethod -Uri "$BaseUrl/api/pastes/$oneViewId" -Method Get
        Test-Result $false "Max views=1: second fetch should return 404"
    } catch {
        Test-Result ($_.Exception.Response.StatusCode.value__ -eq 404) "Max views=1: second fetch returns 404"
    }
} catch {
    Test-Result $false "Max views=1 test failed: $_"
}

# Summary
Write-Host "`n========================================" -ForegroundColor Blue
Write-Host "  Test Summary" -ForegroundColor Blue
Write-Host "========================================" -ForegroundColor Blue
Write-Host "Tests Passed: $TestsPassed" -ForegroundColor Green
Write-Host "Tests Failed: $TestsFailed" -ForegroundColor Red

if ($TestsFailed -eq 0) {
    Write-Host "`n🎉 All tests passed! Your application is ready for submission." -ForegroundColor Green
    exit 0
} else {
    Write-Host "`n⚠️  Some tests failed. Please review and fix the issues." -ForegroundColor Red
    exit 1
}
