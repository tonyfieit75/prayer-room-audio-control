param(
    [int] $Minutes = 0
)

$ErrorActionPreference = "Stop"
. "$PSScriptRoot\prayer-room.config.ps1"

if ($Minutes -le 0) {
    $Minutes = [int] $PrayerRoomConfig.ZoomCountdownMinutes
}

Write-Host "Starting clean Zoom service setup..." -ForegroundColor Cyan
Write-Host "This is the daily start path: Zoom + Voicemeeter + OBS countdown + quieter music."

$processNames = @("vlc", "obs64", "Zoom", "CptHost")
foreach ($name in $processNames) {
    $processes = Get-Process -Name $name -ErrorAction SilentlyContinue
    foreach ($process in $processes) {
        Write-Host "Closing stale $($process.ProcessName)..."
        $process.CloseMainWindow() | Out-Null
        Start-Sleep -Milliseconds 750
        if (-not $process.HasExited) {
            $process | Stop-Process -Force
        }
    }
}

try {
    & "$PSScriptRoot\Stop-DailySpot.ps1"
} catch {
    Write-Host "No daily spot loop needed to stop."
}

try {
    & "$PSScriptRoot\Release-VoicemeeterRecorder.ps1"
} catch {
    Write-Warning "Voicemeeter recorder could not be released before start: $($_.Exception.Message)"
}

& "$PSScriptRoot\Set-PrayerRoomZoomAudio.ps1"
& "$PSScriptRoot\Start-ZoomCountdown.ps1" -Minutes $Minutes

Write-Host ""
Write-Host "Clean Zoom service start is ready." -ForegroundColor Green
Write-Host "Zoom audio:"
Write-Host "  Microphone: $($PrayerRoomConfig.ZoomMicDeviceName)"
Write-Host "  Speaker:    $($PrayerRoomConfig.ZoomSpeakerDeviceName)"
Write-Host "OBS:"
Write-Host "  Camera:     OBS Virtual Camera"
Write-Host "  Scene:      $($PrayerRoomConfig.ZoomCountdownScene)"
Write-Host "When service starts, press the Zoom Presenter button to show today's presenter."
