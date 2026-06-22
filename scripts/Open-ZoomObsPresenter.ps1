$ErrorActionPreference = "Stop"
. "$PSScriptRoot\prayer-room.config.ps1"

function Quote-ArgumentValue {
    param([string] $Value)

    '"' + ($Value -replace '"', '\"') + '"'
}

if (-not (Test-Path -LiteralPath $PrayerRoomConfig.ObsPath)) {
    throw "OBS was not found at $($PrayerRoomConfig.ObsPath)"
}

if ([string]::IsNullOrWhiteSpace($PrayerRoomConfig.DailyPresenterFolder) -or
    -not (Test-Path -LiteralPath $PrayerRoomConfig.DailyPresenterFolder)) {
    throw "Zoom daily presenter folder was not found: $($PrayerRoomConfig.DailyPresenterFolder)"
}

$obsProcess = Get-Process -Name "obs64" -ErrorAction SilentlyContinue
if ($obsProcess) {
    Write-Host "OBS is already open. Bringing it to the front; use OBS Start/Stop for recording." -ForegroundColor Yellow
    $signature = @"
using System;
using System.Runtime.InteropServices;
public static class Win32Window {
    [DllImport("user32.dll")] public static extern bool SetForegroundWindow(IntPtr hWnd);
}
"@
    Add-Type -TypeDefinition $signature -ErrorAction SilentlyContinue
    foreach ($process in $obsProcess) {
        if ($process.MainWindowHandle -ne [IntPtr]::Zero) {
            [void] [Win32Window]::SetForegroundWindow($process.MainWindowHandle)
            break
        }
    }
    return
}

$obsSentinelFolder = Join-Path $env:APPDATA "obs-studio\.sentinel"
if (Test-Path -LiteralPath $obsSentinelFolder) {
    Get-ChildItem -LiteralPath $obsSentinelFolder -File -ErrorAction SilentlyContinue |
        Remove-Item -Force -ErrorAction SilentlyContinue
}

Write-Host "Refreshing OBS Prayer Room scene and Zoom countdown/presenter scenes..." -ForegroundColor Cyan
& "$PSScriptRoot\Enable-ObsWebSocket.ps1"
& "$PSScriptRoot\Install-OBS-PrayerRoom.ps1"
& "$PSScriptRoot\Install-OBS-ZoomScenes.ps1" -Day Today -CountdownMinutes $PrayerRoomConfig.ZoomCountdownMinutes

$obsArgs = @(
    "--disable-shutdown-check",
    "--startvirtualcam",
    "--profile", (Quote-ArgumentValue $PrayerRoomConfig.ObsProfile),
    "--collection", (Quote-ArgumentValue $PrayerRoomConfig.ObsCollection),
    "--scene", (Quote-ArgumentValue $PrayerRoomConfig.ZoomCountdownScene)
)

Start-Process -FilePath $PrayerRoomConfig.ObsPath `
    -WorkingDirectory $PrayerRoomConfig.ObsWorkingDir `
    -ArgumentList $obsArgs

Write-Host "OBS opened on Zoom Countdown with OBS Virtual Camera starting." -ForegroundColor Green
Write-Host "In Zoom, set Camera to: OBS Virtual Camera" -ForegroundColor Cyan
Write-Host "Use the Stream Deck Presenter button when ready to switch full screen." -ForegroundColor Cyan
