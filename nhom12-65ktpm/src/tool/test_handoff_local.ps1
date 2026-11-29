# Kiểm thử phối hợp chỉ trên local; không deploy hoặc ghi vào Cloud.
$ErrorActionPreference = 'Stop'
$handoffDirectory = [System.IO.Path]::GetFullPath((Join-Path $PSScriptRoot '..'))
$previousHandoffKey = $env:HANDOFF_TEST_ADMIN_KEY
Push-Location -LiteralPath $handoffDirectory
try {
    $savedPreference = $ErrorActionPreference
    $ErrorActionPreference = 'Continue'
    $statusOutput = & npx.cmd supabase@3.3.0 status -o json 2>$null
    $statusExit = $LASTEXITCODE
    $ErrorActionPreference = $savedPreference
    if ($statusExit -ne 0) { throw 'Supabase local chua chay.' }
    $handoffStatus = ($statusOutput -join "`n") | ConvertFrom-Json
    if ($handoffStatus.API_URL -ne 'http://127.0.0.1:54321') { throw 'Chi cho phep local.' }
    $env:HANDOFF_TEST_ADMIN_KEY = $handoffStatus.SERVICE_ROLE_KEY
    if (-not $env:HANDOFF_TEST_ADMIN_KEY) { $env:HANDOFF_TEST_ADMIN_KEY = $handoffStatus.SECRET_KEY }
    & flutter test --no-pub test/integration/handoff_supabase_test.dart --reporter expanded --dart-define=RUN_HANDOFF_LOCAL=true "--dart-define=HANDOFF_TEST_URL=$($handoffStatus.API_URL)" "--dart-define=HANDOFF_TEST_PUBLIC_KEY=$($handoffStatus.PUBLISHABLE_KEY)"
    if ($LASTEXITCODE -ne 0) { throw 'Kiem thu phoi hop local chua dat.' }
} finally {
    $env:HANDOFF_TEST_ADMIN_KEY = $previousHandoffKey
    Pop-Location
}
