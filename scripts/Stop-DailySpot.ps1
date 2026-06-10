$ErrorActionPreference = "Stop"

$runtimeFolder = Join-Path $env:TEMP "PrayerRoomAudioControl\daily-spot-runtime"
$stopPath = Join-Path $runtimeFolder "stop.flag"

New-Item -ItemType Directory -Force -Path $runtimeFolder | Out-Null
Set-Content -LiteralPath $stopPath -Value "STOP" -Encoding ASCII

try {
    & "$PSScriptRoot\Release-VoicemeeterRecorder.ps1"
} catch {
    Write-Warning "Daily spot loop was stopped, but Voicemeeter recorder release failed: $($_.Exception.Message)"
}

Get-Process -Name "vlc" -ErrorAction SilentlyContinue | Stop-Process -Force

Write-Host "Daily spot VLC instances stopped." -ForegroundColor Yellow
