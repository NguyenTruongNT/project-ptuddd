# Chạy chủ động sau khi nhóm trưởng cho phép ghi QA lên Cloud development.
# Không deploy, seed hoặc dùng dữ liệu demo cũ để thực hiện nghiệp vụ.
$ErrorActionPreference = 'Stop'
$handoffCloudDirectory = [IO.Path]::GetFullPath((Join-Path $PSScriptRoot '..'))
$previousHandoffKey = $env:HANDOFF_TEST_ADMIN_KEY
Push-Location -LiteralPath $handoffCloudDirectory
try {
    $handoffRef = 'dacrjfgleursgtnzeoix'
    $handoffConfig = Get-Content assets/config/supabase.public.json -Raw -Encoding UTF8 | ConvertFrom-Json
    $handoffLinkedRef = (Get-Content supabase/.temp/project-ref -Raw).Trim()
    if ($handoffConfig.SUPABASE_URL -ne "https://$handoffRef.supabase.co" -or $handoffLinkedRef -ne $handoffRef) {
        throw 'Chi cho phep Cloud development da cau hinh va link.'
    }
    # Credential chỉ nằm trong môi trường host, không vào --dart-define/log/APK.
    $savedHandoffPreference = $ErrorActionPreference
    $ErrorActionPreference = 'Continue'
    $handoffKeyRaw = & npx.cmd supabase@3.3.0 projects api-keys "--remote=$handoffRef" --reveal --output-format json 2>$null
    $handoffKeyExit = $LASTEXITCODE
    $ErrorActionPreference = $savedHandoffPreference
    if ($handoffKeyExit -ne 0) { throw 'Khong lay duoc credential QA Cloud.' }
    $handoffKeyResult = ($handoffKeyRaw -join "`n") | ConvertFrom-Json
    $handoffKeys = if ($handoffKeyResult.keys) { $handoffKeyResult.keys } else { $handoffKeyResult }
    $env:HANDOFF_TEST_ADMIN_KEY = ($handoffKeys | Where-Object { $_.name -eq 'service_role' } | Select-Object -First 1).api_key
    if (-not $env:HANDOFF_TEST_ADMIN_KEY) { throw 'Thieu credential quan tri fixture QA.' }
    $handoffKeyRaw = $null
    $handoffKeys = $null
    $handoffKeyResult = $null
    & flutter test --no-pub test/integration/handoff_supabase_test.dart --reporter expanded --dart-define=RUN_HANDOFF_CLOUD=true "--dart-define=HANDOFF_TEST_URL=$($handoffConfig.SUPABASE_URL)" "--dart-define=HANDOFF_TEST_PUBLIC_KEY=$($handoffConfig.SUPABASE_PUBLISHABLE_KEY)"
    if ($LASTEXITCODE -ne 0) { throw 'Kiem thu phoi hop Cloud chua dat; xem fixture manifest neu cleanup bao loi.' }
} finally {
    $env:HANDOFF_TEST_ADMIN_KEY = $previousHandoffKey
    $handoffKeyRaw = $null
    $handoffKeys = $null
    $handoffKeyResult = $null
    Pop-Location
}
