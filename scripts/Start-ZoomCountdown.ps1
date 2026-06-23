param(
    [int] $Minutes = 0
)

$ErrorActionPreference = "Stop"
. "$PSScriptRoot\prayer-room.config.ps1"

if ($Minutes -le 0) {
    $Minutes = [int] $PrayerRoomConfig.ZoomCountdownMinutes
}

if (-not (Test-Path -LiteralPath $PrayerRoomConfig.ZoomCountdownMusicFolder)) {
    throw "Zoom countdown music folder was not found: $($PrayerRoomConfig.ZoomCountdownMusicFolder)"
}

$musicFile = Get-ChildItem -LiteralPath $PrayerRoomConfig.ZoomCountdownMusicFolder -File -ErrorAction Stop |
    Where-Object { $_.Extension -in ".mp3", ".wav", ".m4a", ".aac", ".flac" } |
    Sort-Object Name |
    Select-Object -First 1

if (-not $musicFile) {
    throw "No supported audio file found in $($PrayerRoomConfig.ZoomCountdownMusicFolder)"
}

Write-Host "Starting Zoom countdown for $Minutes minutes..." -ForegroundColor Cyan

& "$PSScriptRoot\Install-OBS-ZoomScenes.ps1" -Day Today -CountdownMinutes $Minutes
& "$PSScriptRoot\Apply-Voicemeeter-PrayerRoom.ps1"
& "$PSScriptRoot\Set-PrayerRoomMode.ps1" -Mode MicLive
& "$PSScriptRoot\Invoke-ObsZoomVideo.ps1" -Action StartVirtualCamera
& "$PSScriptRoot\Invoke-ObsZoomVideo.ps1" -Action Countdown

Get-Process -Name "vlc" -ErrorAction SilentlyContinue | Stop-Process -Force
Start-Sleep -Milliseconds 500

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

    # Zoom is very easy to overload when the whole program mix is sent as a mic.
    # Prepare the countdown music quieter so the remote side does not crackle.
    $countdownMusicVolume = 0.25
    $sourceStamp = "{0:yyyyMMddHHmmss}-{1}" -f $musicFile.LastWriteTime, $musicFile.Length
    $safeBaseName = [IO.Path]::GetFileNameWithoutExtension($musicFile.Name) -replace '[^\w\-]+', '-'
    $preparedFile = Join-Path $cacheFolder ("{0}-{1}min-vol25-{2}.wav" -f $safeBaseName, $Minutes, $sourceStamp)

    if (-not (Test-Path -LiteralPath $preparedFile)) {
        Write-Host "Preparing stable quieter WAV for Zoom countdown music..." -ForegroundColor Cyan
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
            "-af", "volume=$countdownMusicVolume",
            "-sample_fmt", "s16",
            "-c:a", "pcm_s16le",
            $preparedFile
        )
        & $ffmpeg @ffmpegArgs | Out-Host
        if ($LASTEXITCODE -ne 0 -or -not (Test-Path -LiteralPath $preparedFile)) {
            throw "Could not prepare stable countdown WAV with ffmpeg."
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

public static class VmCountdownRemote {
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
    $result = [VmCountdownRemote]::VBVMR_SetParameterFloat($Name, $Value)
    if ($result -lt 0) {
        throw "Voicemeeter rejected $Name = $Value. Code: $result"
    }
}

function Set-VmString {
    param([string] $Name, [string] $Value)
    $result = [VmCountdownRemote]::VBVMR_SetParameterStringA($Name, $Value)
    if ($result -lt 0) {
        throw "Voicemeeter rejected $Name = '$Value'. Code: $result"
    }
}

function Invoke-VmScript {
    param([string] $Script)
    $result = [VmCountdownRemote]::VBVMR_SetParameters($Script)
    if ($result -ne 0) {
        throw "Voicemeeter rejected parameter script. Code: $result"
    }
}

$login = [VmCountdownRemote]::VBVMR_Login()
if ($login -ne 0) {
    throw "Voicemeeter Remote API was not ready. Code: $login"
}

try {
    Invoke-VmScript "Recorder.A1=1;Recorder.A2=0;Recorder.A3=0;Recorder.A4=0;Recorder.A5=0;Recorder.B1=1;Recorder.B2=1;Recorder.B3=0;Recorder.Gain=0;"
    Set-VmFloat "Recorder.Stop" 1
    Start-Sleep -Milliseconds 250
    Set-VmString "Recorder.Load" $playbackFile
    Start-Sleep -Milliseconds 250
    Set-VmFloat "Recorder.Play" 1
} finally {
    [VmCountdownRemote]::VBVMR_Logout() | Out-Null
}

Write-Host "Zoom countdown scene is live through OBS Virtual Camera." -ForegroundColor Green
Write-Host "Background music started: $playbackFile" -ForegroundColor Green
Write-Host "Countdown music is pre-lowered to 25% before Zoom receives it."
Write-Host "Background music is playing from Voicemeeter Recorder to A1, B1, and B2."
Write-Host "Zoom users hear it through Voicemeeter B2."
