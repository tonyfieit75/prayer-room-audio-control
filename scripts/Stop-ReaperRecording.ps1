$ErrorActionPreference = "Stop"
. "$PSScriptRoot\prayer-room.config.ps1"

$runtimeFolder = Join-Path $env:TEMP "PrayerRoomAudioControl\reaper-runtime"
$statePath = Join-Path $runtimeFolder "recording-session.json"
$recordingFolder = $PrayerRoomConfig.ReaperBackupFolder

$startTime = (Get-Date).AddMinutes(-30)
if (Test-Path -LiteralPath $statePath) {
    $state = Get-Content -LiteralPath $statePath -Raw | ConvertFrom-Json
    if ($state.Started) {
        $startTime = [datetime]::Parse($state.Started).AddSeconds(-5)
    }
    if ($state.RecordingFolder) {
        $recordingFolder = [string]$state.RecordingFolder
    }
}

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

$logFolder = Join-Path $env:LOCALAPPDATA "PrayerRoomAudioControl"
$logPath = Join-Path $logFolder "reaper-stop.log"
New-Item -ItemType Directory -Force -Path $logFolder | Out-Null
function Write-StopLog {
    param([string] $Message)
    Add-Content -LiteralPath $logPath -Value ("[{0}] {1}" -f (Get-Date).ToString("yyyy-MM-dd HH:mm:ss"), $Message)
}

$reaper = Get-Process -Name "reaper" -ErrorAction SilentlyContinue |
    Where-Object { $_.MainWindowHandle -ne 0 -and $_.MainWindowTitle -like "*Prayer Room REAPER Backup*" } |
    Select-Object -First 1

if (-not $reaper) {
    $reaper = Get-Process -Name "reaper" -ErrorAction SilentlyContinue |
        Where-Object { $_.MainWindowHandle -ne 0 } |
        Select-Object -First 1
}

if ($reaper) {
    Write-StopLog "Found REAPER window: $($reaper.MainWindowTitle) / PID $($reaper.Id)"
    [void][PrayerRoomWindow]::ShowWindow($reaper.MainWindowHandle, 9)
    [void][PrayerRoomWindow]::SetForegroundWindow($reaper.MainWindowHandle)
    Start-Sleep -Seconds 1

    # REAPER command ID 1016 = Transport: Stop. Direct command delivery is more
    # reliable than keyboard shortcuts from Stream Deck/PowerShell.
    [void][PrayerRoomWindow]::SendMessage($reaper.MainWindowHandle, 0x0111, [IntPtr]1016, [IntPtr]::Zero)
    Write-StopLog "Sent REAPER Transport Stop command."
    Start-Sleep -Seconds 2

    # Accept REAPER's "Save recorded media" dialog if it appears.
    [System.Windows.Forms.SendKeys]::SendWait("{ENTER}")
    Write-StopLog "Sent Enter to accept recorded media."
    Start-Sleep -Seconds 3
} else {
    Write-StopLog "REAPER backup window was not found; converting recent files anyway."
    Write-Host "REAPER backup window was not found. Converting recent files anyway." -ForegroundColor Yellow
}

if (-not (Test-Path -LiteralPath $recordingFolder)) {
    throw "REAPER recording folder was not found: $recordingFolder"
}

$wavFiles = Get-ChildItem -LiteralPath $recordingFolder -File -Filter "*.wav" -ErrorAction SilentlyContinue |
    Where-Object { $_.LastWriteTime -ge $startTime } |
    Sort-Object LastWriteTime

if (-not $wavFiles) {
    Write-StopLog "No new REAPER WAV files found after $startTime."
    Write-Host "No new REAPER WAV files found after $startTime." -ForegroundColor Yellow
    return
}

$ffmpeg = (Get-Command ffmpeg -ErrorAction Stop).Source
$mp3Folder = Join-Path $recordingFolder "MP3"
New-Item -ItemType Directory -Force -Path $mp3Folder | Out-Null

$created = @()
foreach ($wav in $wavFiles) {
    $mp3Path = Join-Path $mp3Folder ($wav.BaseName + ".mp3")
    $ffmpegOutput = & $ffmpeg -hide_banner -y -i $wav.FullName -af "highpass=f=80,lowpass=f=14000,loudnorm=I=-16:TP=-1.5:LRA=11" -codec:a libmp3lame -b:a 160k $mp3Path 2>&1
    if ($LASTEXITCODE -ne 0) {
        $ffmpegOutput | ForEach-Object { Write-StopLog "ffmpeg: $_" }
        throw "ffmpeg failed while converting $($wav.FullName)"
    }
    $created += $mp3Path
    Write-StopLog "Converted $($wav.FullName) -> $mp3Path"
}

$finalMixWav = $wavFiles |
    Where-Object { $_.BaseName -like "*FINAL MIX*" } |
    Sort-Object LastWriteTime -Descending |
    Select-Object -First 1
$micOnlyWav = $wavFiles |
    Where-Object { $_.BaseName -like "*SM58 MIC ONLY*" } |
    Sort-Object LastWriteTime -Descending |
    Select-Object -First 1

if ($finalMixWav -and $micOnlyWav) {
    $finalHash = (Get-FileHash -Algorithm SHA256 -LiteralPath $finalMixWav.FullName).Hash
    $micHash = (Get-FileHash -Algorithm SHA256 -LiteralPath $micOnlyWav.FullName).Hash

    if ($finalHash -eq $micHash) {
        $message = "REAPER final mix and SM58 mic-only WAVs are identical. This is expected only when the recording contained SM58 mic audio by itself. During a service with music/caller/computer audio, they should be different."
        Write-StopLog $message
        Write-Host $message -ForegroundColor Yellow
    } else {
        Write-StopLog "REAPER final mix and SM58 mic-only WAVs are different, so the backup tracks are separated."
        Write-Host "REAPER final mix and SM58 mic-only tracks are separated." -ForegroundColor Green
    }
}

Remove-Item -LiteralPath $statePath -Force -ErrorAction SilentlyContinue

Write-Host "REAPER recording stopped and saved." -ForegroundColor Green
Write-Host "Converted MP3 files:" -ForegroundColor Cyan
$created | ForEach-Object { Write-Host $_ }
