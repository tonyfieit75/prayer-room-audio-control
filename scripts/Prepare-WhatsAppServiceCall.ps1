$ErrorActionPreference = "Stop"
. "$PSScriptRoot\prayer-room.config.ps1"

$projectRoot = Split-Path -Parent $PSScriptRoot
$reportDir = Join-Path $projectRoot "reports"
New-Item -ItemType Directory -Force -Path $reportDir | Out-Null
$reportPath = Join-Path $reportDir ("wa-ready-{0}.txt" -f (Get-Date -Format "yyyyMMdd-HHmmss"))

$lines = New-Object System.Collections.Generic.List[string]
function Add-Line {
    param([string] $Text)
    $lines.Add($Text) | Out-Null
    Write-Host $Text
}

Add-Line "Prayer Room WhatsApp Ready Report"
Add-Line ("Time: {0}" -f (Get-Date))
Add-Line ""

try {
    Add-Line "[FIX] Applying Voicemeeter Prayer Room routing..."
    & "$PSScriptRoot\Apply-Voicemeeter-PrayerRoom.ps1" 2>&1 | ForEach-Object { Add-Line ("  {0}" -f $_) }

    Add-Line "[FIX] Restoring mic and caller live modes..."
    & "$PSScriptRoot\Set-PrayerRoomMode.ps1" -Mode MicLive 2>&1 | ForEach-Object { Add-Line ("  {0}" -f $_) }
    & "$PSScriptRoot\Set-PrayerRoomMode.ps1" -Mode CallerLive 2>&1 | ForEach-Object { Add-Line ("  {0}" -f $_) }

    Add-Line "[FIX] Setting Windows communication defaults for WhatsApp..."
    & "$PSScriptRoot\Set-PrayerRoomWindowsAudioDefaults.ps1" 2>&1 | ForEach-Object { Add-Line ("  {0}" -f $_) }

    Add-Line ""
    Add-Line "[PASS] Routing is ready for a WhatsApp call."
    Add-Line "WhatsApp speaker should use: Default Communications Device, or $($PrayerRoomConfig.WhatsAppSpeakerDeviceName)"
    Add-Line "WhatsApp microphone should use: Default Communications Device, or $($PrayerRoomConfig.WhatsAppMicDeviceName)"
    Add-Line ""
    Add-Line "[MANUAL] WhatsApp in-call mute cannot be changed by this script."
    Add-Line "If the mic icon inside the WhatsApp call window is muted, callers will hear nothing even when Voicemeeter is correct."
} catch {
    Add-Line ""
    Add-Line ("[FAIL] {0}" -f $_.Exception.Message)
    throw
} finally {
    $lines | Set-Content -LiteralPath $reportPath -Encoding UTF8
    Start-Process notepad.exe $reportPath
}
