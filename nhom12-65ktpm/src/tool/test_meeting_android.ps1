param([ValidatePattern('^emulator-[0-9]+$')][string]$Device='emulator-5554')
# Chỉ emulator: cấp foreground permission và phát tọa độ mô phỏng qua Android thật.
# Không đụng tài khoản, Supabase hoặc vị trí của điện thoại người dùng.
$ErrorActionPreference='Continue'
$meetingDirectory=[IO.Path]::GetFullPath((Join-Path $PSScriptRoot '..'))
$meetingAdb=Join-Path $env:LOCALAPPDATA 'Android\Sdk\platform-tools\adb.exe'
$meetingOut=Join-Path $meetingDirectory '.dart_tool/meeting-device-stdout.log'
$meetingErr=Join-Path $meetingDirectory '.dart_tool/meeting-device-stderr.log'
$meetingProcess=Start-Process -FilePath $env:ComSpec -ArgumentList '/d','/c',"flutter test integration_test/meeting_android_test.dart -d $Device --reporter expanded" -WorkingDirectory $meetingDirectory -WindowStyle Hidden -RedirectStandardOutput $meetingOut -RedirectStandardError $meetingErr -PassThru
# Giữ handle trước khi process kết thúc để Windows PowerShell đọc ExitCode đúng.
$null=$meetingProcess.Handle
try {
    $meetingDeadline=[DateTime]::UtcNow.AddMinutes(8)
    while (-not $meetingProcess.HasExited) {
        if ([DateTime]::UtcNow -gt $meetingDeadline) { throw 'Android meeting test timeout.' }
        # APK test được cài lại nên grant phải đi sau bước install. Lặp ngắn cũng
        # bảo đảm GPS nhận fix trong lúc plugin thực sự đang chờ đọc, không cache.
        & $meetingAdb -s $Device shell pm grant com.example.studyshare android.permission.ACCESS_COARSE_LOCATION *> $null
        & $meetingAdb -s $Device shell pm grant com.example.studyshare android.permission.ACCESS_FINE_LOCATION *> $null
        & $meetingAdb -s $Device shell cmd location set-location-enabled true *> $null
        & $meetingAdb -s $Device emu geo fix 105.8239 21.0074 *> $null
        Start-Sleep -Milliseconds 900
        $meetingProcess.Refresh()
    }
    $meetingProcess.WaitForExit()
    Get-Content $meetingOut -Encoding UTF8 -Tail 12
    if ($meetingProcess.ExitCode -ne 0) { Get-Content $meetingErr -Tail 12; throw 'Android meeting test failed.' }
} catch {
    Write-Error $_
    exit 1
} finally {
    if (-not $meetingProcess.HasExited) {
        # Chỉ kết thúc cây tiến trình test vừa tạo nếu timeout/lỗi host.
        & taskkill.exe /PID $meetingProcess.Id /T /F *> $null
    }
}
exit 0
