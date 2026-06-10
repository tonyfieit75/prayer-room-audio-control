$ErrorActionPreference = "Stop"

Write-Host "Stopping Prayer Room session..." -ForegroundColor Cyan

try {
    & "$PSScriptRoot\Stop-DailySpot.ps1"
} catch {
    Write-Host "Daily spot loop was not running or could not be stopped."
}

try {
    & "$PSScriptRoot\Invoke-ObsRecording.ps1" -Action Stop
} catch {
    Write-Host "OBS recording was not running or could not be stopped through WebSocket."
}

$processNames = @(
    "obs64",
    "vlc",
    "WhatsApp.Root",
    "WhatsApp",
    "voicemeeter8x64"
)

foreach ($name in $processNames) {
    $processes = Get-Process -Name $name -ErrorAction SilentlyContinue
    foreach ($process in $processes) {
        Write-Host "Closing $($process.ProcessName)..."
        $process.CloseMainWindow() | Out-Null
        Start-Sleep -Seconds 2
        if (-not $process.HasExited) {
            Write-Warning "$($process.ProcessName) is still running. Forcing it closed."
            $process | Stop-Process -Force
        }
    }
}

Write-Host ""
Write-Host "Prayer Room apps are closed." -ForegroundColor Green
Write-Host "Stream Deck stays open so you can start the room again."
Write-Host "Turn down the Fosi amplifier before powering down."

