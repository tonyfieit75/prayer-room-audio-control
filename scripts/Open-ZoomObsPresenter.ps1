$ErrorActionPreference = "Stop"
. "$PSScriptRoot\prayer-room.config.ps1"

function Quote-ArgumentValue {
    param([string] $Value)

    '"' + ($Value -replace '"', '\"') + '"'
}

if (-not (Test-Path -LiteralPath $PrayerRoomConfig.ObsPath)) {
    throw "OBS was not found at $($PrayerRoomConfig.ObsPath)"
}

if ([string]::IsNullOrWhiteSpace($PrayerRoomConfig.PresenterImagePath) -or
    -not (Test-Path -LiteralPath $PrayerRoomConfig.PresenterImagePath)) {
    throw "Zoom presenter image was not found: $($PrayerRoomConfig.PresenterImagePath)"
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

Write-Host "Refreshing OBS Prayer Room scene with Zoom presenter..." -ForegroundColor Cyan
& "$PSScriptRoot\Enable-ObsWebSocket.ps1"
& "$PSScriptRoot\Install-OBS-PrayerRoom.ps1"

$obsArgs = @(
    "--disable-shutdown-check",
    "--profile", (Quote-ArgumentValue $PrayerRoomConfig.ObsProfile),
    "--collection", (Quote-ArgumentValue $PrayerRoomConfig.ObsCollection),
    "--scene", (Quote-ArgumentValue $PrayerRoomConfig.ObsScene)
)

Start-Process -FilePath $PrayerRoomConfig.ObsPath `
    -WorkingDirectory $PrayerRoomConfig.ObsWorkingDir `
    -ArgumentList $obsArgs

Write-Host "OBS opened with the Zoom presenter. Press OBS Start to begin recording." -ForegroundColor Green
