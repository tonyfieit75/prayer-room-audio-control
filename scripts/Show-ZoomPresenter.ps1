param(
    [switch] $KeepMusic
)

$ErrorActionPreference = "Stop"

Write-Host "Switching Zoom virtual camera to presenter..." -ForegroundColor Cyan
& "$PSScriptRoot\Invoke-ObsZoomVideo.ps1" -Action Presenter

if (-not $KeepMusic) {
    Get-Process -Name "vlc" -ErrorAction SilentlyContinue | Stop-Process -Force
    & "$PSScriptRoot\Release-VoicemeeterRecorder.ps1"
    & "$PSScriptRoot\Set-PrayerRoomMode.ps1" -Mode MusicOff
    Write-Host "Countdown background music stopped." -ForegroundColor Green
} else {
    & "$PSScriptRoot\Set-PrayerRoomMode.ps1" -Mode MusicLow
    Write-Host "Countdown background music kept at low service level." -ForegroundColor Green
}

& "$PSScriptRoot\Set-PrayerRoomMode.ps1" -Mode MicLive
Write-Host "Zoom presenter is live. Mic is routed for service." -ForegroundColor Green
