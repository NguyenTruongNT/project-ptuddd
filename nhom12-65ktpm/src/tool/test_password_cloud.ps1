# QA Auth thật; không deploy và không ghi vào tài khoản có sẵn.
$ErrorActionPreference = 'Stop'
$passwordCloudDirectory = [IO.Path]::GetFullPath((Join-Path $PSScriptRoot '..'))
$previousPasswordKey = $env:PASSWORD_TEST_ADMIN_KEY
Push-Location -LiteralPath $passwordCloudDirectory
try {
    $passwordRef = 'dacrjfgleursgtnzeoix'
    $passwordConfig = Get-Content assets/config/supabase.public.json -Raw -Encoding UTF8 | ConvertFrom-Json
    $passwordLinkedRef = (Get-Content supabase/.temp/project-ref -Raw).Trim()
    if ($passwordConfig.SUPABASE_URL -ne "https://$passwordRef.supabase.co" -or $passwordLinkedRef -ne $passwordRef) {
        throw 'Chi cho phep project Cloud development da cau hinh va link.'
    }
    # Credential quản trị chỉ cấp cho tiến trình test host, không vào app/define/log.
    $savedPasswordPreference = $ErrorActionPreference
    $ErrorActionPreference = 'Continue'
    $passwordKeyRaw = & npx.cmd supabase@3.3.0 projects api-keys "--remote=$passwordRef" --reveal --output-format json 2>$null
    $passwordKeyExit = $LASTEXITCODE
    $ErrorActionPreference = $savedPasswordPreference
    if ($passwordKeyExit -ne 0) { throw 'Khong lay duoc credential QA Cloud.' }
    $passwordKeyResult = ($passwordKeyRaw -join "`n") | ConvertFrom-Json
    $passwordKeys = if ($passwordKeyResult.keys) { $passwordKeyResult.keys } else { $passwordKeyResult }
    $env:PASSWORD_TEST_ADMIN_KEY = ($passwordKeys | Where-Object { $_.name -eq 'service_role' } | Select-Object -First 1).api_key
    if (-not $env:PASSWORD_TEST_ADMIN_KEY) { throw 'Thieu credential quan tri fixture QA.' }
    $passwordKeyRaw = $null
    $passwordKeys = $null
    $passwordKeyResult = $null
    & flutter test --no-pub test/integration/password_change_cloud_test.dart --reporter expanded --dart-define=RUN_PASSWORD_CLOUD=true "--dart-define=PASSWORD_TEST_URL=$($passwordConfig.SUPABASE_URL)" "--dart-define=PASSWORD_TEST_PUBLIC_KEY=$($passwordConfig.SUPABASE_PUBLISHABLE_KEY)"
    if ($LASTEXITCODE -ne 0) { throw 'Kiem thu Auth Cloud chua dat; kiem tra manifest QA neu cleanup bao loi.' }
} finally {
    $env:PASSWORD_TEST_ADMIN_KEY = $previousPasswordKey
    $passwordKeyRaw = $null
    $passwordKeys = $null
    $passwordKeyResult = $null
    Pop-Location
}
