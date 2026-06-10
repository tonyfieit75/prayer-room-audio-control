$ErrorActionPreference = "Stop"
. "$PSScriptRoot\prayer-room.config.ps1"

$runtimeFolder = Join-Path $env:TEMP "PrayerRoomAudioControl\reaper-runtime"
$statePath = Join-Path $runtimeFolder "recording-session.json"
$projectPath = Join-Path $PSScriptRoot "..\programs\reaper-backup\Prayer Room REAPER Backup.rpp"

New-Item -ItemType Directory -Force -Path $runtimeFolder | Out-Null

& "$PSScriptRoot\Start-ReaperBackup.ps1" -NoLaunch

if (-not (Test-Path -LiteralPath $projectPath)) {
    throw "REAPER backup project was not created: $projectPath"
}

Start-Process -FilePath $PrayerRoomConfig.ReaperPath -ArgumentList ('"{0}"' -f $projectPath)
Start-Sleep -Seconds 3

$signature = @"
using System;
using System.Runtime.InteropServices;

public static class PrayerRoomWindow {
    [DllImport("user32.dll")]
    public static extern bool SetForegroundWindow(IntPtr hWnd);

    [DllImport("user32.dll")]
    public static extern bool ShowWindow(IntPtr hWnd, int nCmdShow);

    [DllImport("user32.dll")]
    public static extern IntPtr SendMessage(IntPtr hWnd, int Msg, IntPtr wParam, IntPtr lParam);
}
"@

Add-Type -TypeDefinition $signature -ErrorAction SilentlyContinue
Add-Type -AssemblyName System.Windows.Forms

$reaper = $null
for ($attempt = 1; $attempt -le 10; $attempt++) {
    $reaper = Get-Process -Name "reaper" -ErrorAction SilentlyContinue |
        Where-Object { $_.MainWindowHandle -ne 0 -and $_.MainWindowTitle -like "*Prayer Room REAPER Backup*" } |
        Select-Object -First 1

    if ($reaper) {
        break
    }

    Start-Sleep -Milliseconds 500
}

if (-not $reaper) {
    $reaper = Get-Process -Name "reaper" -ErrorAction SilentlyContinue |
        Where-Object { $_.MainWindowHandle -ne 0 } |
        Select-Object -First 1
}

if (-not $reaper) {
    throw "Could not find a REAPER window."
}

[void][PrayerRoomWindow]::ShowWindow($reaper.MainWindowHandle, 9)
[void][PrayerRoomWindow]::SetForegroundWindow($reaper.MainWindowHandle)
Start-Sleep -Seconds 1

# REAPER command IDs: 1013 = Transport: Record. Sending the command directly is
# more reliable than a keyboard shortcut when Stream Deck launches the script.
[void][PrayerRoomWindow]::SendMessage($reaper.MainWindowHandle, 0x0111, [IntPtr]1013, [IntPtr]::Zero)
Start-Sleep -Milliseconds 800

$state = [ordered]@{
    Started = (Get-Date).ToString("o")
    ProjectPath = (Resolve-Path -LiteralPath $projectPath).Path
    RecordingFolder = $PrayerRoomConfig.ReaperBackupFolder
}

$state | ConvertTo-Json | Set-Content -LiteralPath $statePath -Encoding ASCII

Write-Host "REAPER recording started." -ForegroundColor Green
Write-Host "Recording folder: $($PrayerRoomConfig.ReaperBackupFolder)"
