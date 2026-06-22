$ErrorActionPreference = "Stop"

Write-Host "Cleaning current Zoom/Prayer Room audio session..." -ForegroundColor Cyan

Get-Process -Name "vlc" -ErrorAction SilentlyContinue | Stop-Process -Force

try {
    & "$PSScriptRoot\Release-VoicemeeterRecorder.ps1"
} catch {
    Write-Warning "Voicemeeter recorder could not be released: $($_.Exception.Message)"
}

try {
    & "$PSScriptRoot\Stop-DailySpot.ps1"
} catch {
    Write-Host "No daily spot loop needed to stop."
}

& "$PSScriptRoot\Apply-Voicemeeter-PrayerRoom.ps1"
& "$PSScriptRoot\Set-PrayerRoomMode.ps1" -Mode MusicOff
& "$PSScriptRoot\Set-PrayerRoomMode.ps1" -Mode MicLive
& "$PSScriptRoot\Invoke-ObsZoomVideo.ps1" -Action Countdown

Write-Host "Clean reset complete." -ForegroundColor Green
Write-Host "Stopped VLC and Voicemeeter recorder playback. Routing is quiet and ready for Countdown."
