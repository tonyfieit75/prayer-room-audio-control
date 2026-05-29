$ErrorActionPreference = "Stop"
. "$PSScriptRoot\prayer-room.config.ps1"

$idlePath = Join-Path $PrayerRoomConfig.AnnouncementFolder "recorder-idle-valid.wav"
function New-RecorderIdleFile {
    param([string] $Path)

    Add-Type -AssemblyName System.Speech
    New-Item -ItemType Directory -Force -Path $PrayerRoomConfig.AnnouncementFolder | Out-Null
    $speaker = New-Object System.Speech.Synthesis.SpeechSynthesizer
    try {
        $speaker.Volume = 1
        $speaker.SetOutputToWaveFile($Path)
        $speaker.Speak("pause")
    } finally {
        $speaker.Dispose()
    }
}

$idleFile = Get-Item -LiteralPath $idlePath -ErrorAction SilentlyContinue
if ($null -eq $idleFile -or $idleFile.Length -lt 10000) {
    New-RecorderIdleFile -Path $idlePath
}

$dllPath = "C:\Program Files (x86)\VB\Voicemeeter\VoicemeeterRemote64.dll"
if (-not (Test-Path -LiteralPath $dllPath)) {
    throw "VoicemeeterRemote64.dll was not found at $dllPath"
}

$signature = @"
using System;
using System.Runtime.InteropServices;

public static class VmRecorderReleaseRemote {
    [DllImport(@"$dllPath", CallingConvention = CallingConvention.StdCall)]
    public static extern int VBVMR_Login();

    [DllImport(@"$dllPath", CallingConvention = CallingConvention.StdCall)]
    public static extern int VBVMR_Logout();

    [DllImport(@"$dllPath", CallingConvention = CallingConvention.StdCall, CharSet = CharSet.Ansi)]
    public static extern int VBVMR_SetParameterFloat(string paramName, float value);

    [DllImport(@"$dllPath", CallingConvention = CallingConvention.StdCall, CharSet = CharSet.Ansi)]
    public static extern int VBVMR_SetParameterStringA(string paramName, string value);
}
"@

Add-Type -TypeDefinition $signature

$login = [VmRecorderReleaseRemote]::VBVMR_Login()
if ($login -ne 0) {
    throw "Voicemeeter Remote API was not ready. Code: $login"
}

try {
    [VmRecorderReleaseRemote]::VBVMR_SetParameterFloat("Recorder.Stop", 1) | Out-Null
    Start-Sleep -Milliseconds 250
    [VmRecorderReleaseRemote]::VBVMR_SetParameterStringA("Recorder.Load", $idlePath) | Out-Null
    Write-Host "Voicemeeter recorder released to idle file: $idlePath" -ForegroundColor Green
} finally {
    [VmRecorderReleaseRemote]::VBVMR_Logout() | Out-Null
}
