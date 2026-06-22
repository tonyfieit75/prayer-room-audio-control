$ErrorActionPreference = "Stop"

Write-Host "Cleaning current Zoom/Prayer Room audio session..." -ForegroundColor Cyan

function Stop-PrayerRoomProcess {
    param([string] $Name)

    $processes = Get-Process -Name $Name -ErrorAction SilentlyContinue
    foreach ($process in $processes) {
        Write-Host "Closing $($process.ProcessName)..."
        $process.CloseMainWindow() | Out-Null
        Start-Sleep -Milliseconds 750
        if (-not $process.HasExited) {
            Write-Warning "$($process.ProcessName) did not close by itself. Forcing it closed."
            $process | Stop-Process -Force
        }
    }
}

Stop-PrayerRoomProcess "vlc"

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

Stop-PrayerRoomProcess "obs64"
Stop-PrayerRoomProcess "Zoom"
Stop-PrayerRoomProcess "CptHost"

Write-Host "Clean reset complete." -ForegroundColor Green
Write-Host "Zoom, OBS, VLC, and old recorder playback are closed."
Write-Host "Voicemeeter is quiet and ready. Next step: press Zoom Ready."
