param(
    [int] $Minutes = 0
)

$ErrorActionPreference = "Stop"
. "$PSScriptRoot\prayer-room.config.ps1"

if ($Minutes -le 0) {
    $Minutes = [int] $PrayerRoomConfig.ZoomCountdownMinutes
}

if (-not (Test-Path -LiteralPath $PrayerRoomConfig.ZoomCountdownMusicFolder)) {
    throw "Background music folder was not found: $($PrayerRoomConfig.ZoomCountdownMusicFolder)"
}

$musicFile = Get-ChildItem -LiteralPath $PrayerRoomConfig.ZoomCountdownMusicFolder -File -ErrorAction Stop |
    Where-Object { $_.Extension -in ".mp3", ".wav", ".m4a", ".aac", ".flac" } |
    Sort-Object Name |
    Select-Object -First 1

if (-not $musicFile) {
    throw "No supported background audio file found in $($PrayerRoomConfig.ZoomCountdownMusicFolder)"
}

Write-Host "Starting Prayer Room background music without VLC..." -ForegroundColor Cyan
Write-Host "Source: $($musicFile.FullName)"

Get-Process -Name "vlc" -ErrorAction SilentlyContinue | Stop-Process -Force
Start-Sleep -Milliseconds 300

$ffmpeg = "C:\ffmpeg\bin\ffmpeg.exe"
if (-not (Test-Path -LiteralPath $ffmpeg)) {
    $ffmpegCommand = Get-Command ffmpeg.exe -ErrorAction SilentlyContinue
    if ($ffmpegCommand) {
        $ffmpeg = $ffmpegCommand.Source
    }
}

$playbackFile = $musicFile.FullName
if (Test-Path -LiteralPath $ffmpeg) {
    $cacheFolder = Join-Path $env:LOCALAPPDATA "PrayerRoom\ZoomCountdown"
    New-Item -ItemType Directory -Path $cacheFolder -Force | Out-Null

    # Keep this source quiet before it reaches Zoom. The Stream Deck Music
    # Low/High/Off buttons then control Recorder.Gain during service.
    $backgroundMusicVolume = 0.25
    $sourceStamp = "{0:yyyyMMddHHmmss}-{1}" -f $musicFile.LastWriteTime, $musicFile.Length
    $safeBaseName = [IO.Path]::GetFileNameWithoutExtension($musicFile.Name) -replace '[^\w\-]+', '-'
    $preparedFile = Join-Path $cacheFolder ("{0}-{1}min-vol25-{2}.wav" -f $safeBaseName, $Minutes, $sourceStamp)

    if (-not (Test-Path -LiteralPath $preparedFile)) {
        Write-Host "Preparing stable quieter WAV for background music..." -ForegroundColor Cyan
        $seconds = [Math]::Max(60, $Minutes * 60)
        $ffmpegArgs = @(
            "-hide_banner",
            "-y",
            "-stream_loop", "-1",
            "-i", $musicFile.FullName,
            "-t", $seconds,
            "-vn",
            "-ar", "44100",
            "-ac", "2",
            "-af", "volume=$backgroundMusicVolume",
            "-sample_fmt", "s16",
            "-c:a", "pcm_s16le",
            $preparedFile
        )
        & $ffmpeg @ffmpegArgs | Out-Host
        if ($LASTEXITCODE -ne 0 -or -not (Test-Path -LiteralPath $preparedFile)) {
            throw "Could not prepare stable background WAV with ffmpeg."
        }
    }

    $playbackFile = $preparedFile
}

$dllPath = "C:\Program Files (x86)\VB\Voicemeeter\VoicemeeterRemote64.dll"
if (-not (Test-Path -LiteralPath $dllPath)) {
    throw "VoicemeeterRemote64.dll was not found at $dllPath"
}

$signature = @"
using System;
using System.Runtime.InteropServices;

public static class VmBackgroundMusicRemote {
    [DllImport(@"$dllPath", CallingConvention = CallingConvention.StdCall)]
    public static extern int VBVMR_Login();

    [DllImport(@"$dllPath", CallingConvention = CallingConvention.StdCall)]
    public static extern int VBVMR_Logout();

    [DllImport(@"$dllPath", CallingConvention = CallingConvention.StdCall, CharSet = CharSet.Ansi)]
    public static extern int VBVMR_SetParameterFloat(string paramName, float value);

    [DllImport(@"$dllPath", CallingConvention = CallingConvention.StdCall, CharSet = CharSet.Ansi)]
    public static extern int VBVMR_SetParameters(string script);

    [DllImport(@"$dllPath", CallingConvention = CallingConvention.StdCall, CharSet = CharSet.Ansi)]
    public static extern int VBVMR_SetParameterStringA(string paramName, string value);
}
"@

Add-Type -TypeDefinition $signature -ErrorAction SilentlyContinue

function Set-VmFloat {
    param([string] $Name, [float] $Value)
    $result = [VmBackgroundMusicRemote]::VBVMR_SetParameterFloat($Name, $Value)
    if ($result -lt 0) {
        throw "Voicemeeter rejected $Name = $Value. Code: $result"
    }
}

function Set-VmString {
    param([string] $Name, [string] $Value)
    $result = [VmBackgroundMusicRemote]::VBVMR_SetParameterStringA($Name, $Value)
    if ($result -lt 0) {
        throw "Voicemeeter rejected $Name = '$Value'. Code: $result"
    }
}

function Invoke-VmScript {
    param([string] $Script)
    $result = [VmBackgroundMusicRemote]::VBVMR_SetParameters($Script)
    if ($result -ne 0) {
        throw "Voicemeeter rejected parameter script. Code: $result"
    }
}

$login = [VmBackgroundMusicRemote]::VBVMR_Login()
if ($login -ne 0) {
    throw "Voicemeeter Remote API was not ready. Code: $login"
}

try {
    Invoke-VmScript "Strip(0).Mute=0;Strip(0).A1=0;Strip(0).B1=1;Strip(0).B2=1;Strip(0).B3=1;Recorder.A1=1;Recorder.A2=0;Recorder.A3=0;Recorder.A4=0;Recorder.A5=0;Recorder.B1=1;Recorder.B2=1;Recorder.B3=0;Recorder.Gain=0;"
    Set-VmFloat "Recorder.Stop" 1
    Start-Sleep -Milliseconds 250
    Set-VmString "Recorder.Load" $playbackFile
    Start-Sleep -Milliseconds 250
    Set-VmFloat "Recorder.Play" 1
} finally {
    [VmBackgroundMusicRemote]::VBVMR_Logout() | Out-Null
}

Write-Host "Background music started through Voicemeeter Recorder." -ForegroundColor Green
Write-Host "No VLC was launched."
Write-Host "Use Music Low, Music High, Music On, or Music Off to control the level."
