param(
    [ValidateSet("Speakers", "Headphones")]
    [string] $Output
)

$ErrorActionPreference = "Stop"
. "$PSScriptRoot\prayer-room.config.ps1"

$dllPath = "C:\Program Files (x86)\VB\Voicemeeter\VoicemeeterRemote64.dll"
if (-not (Test-Path -LiteralPath $dllPath)) {
    throw "VoicemeeterRemote64.dll was not found at $dllPath"
}

$signature = @"
using System;
using System.Runtime.InteropServices;

public static class VmOutputRemote {
    [DllImport(@"$dllPath", CallingConvention = CallingConvention.StdCall)]
    public static extern int VBVMR_Login();

    [DllImport(@"$dllPath", CallingConvention = CallingConvention.StdCall)]
    public static extern int VBVMR_Logout();

    [DllImport(@"$dllPath", CallingConvention = CallingConvention.StdCall)]
    public static extern int VBVMR_RunVoicemeeter(Int64 type);

    [DllImport(@"$dllPath", CallingConvention = CallingConvention.StdCall)]
    public static extern int VBVMR_IsParametersDirty();

    [DllImport(@"$dllPath", CallingConvention = CallingConvention.StdCall, CharSet = CharSet.Ansi)]
    public static extern int VBVMR_SetParameterStringA(string paramName, string value);

    [DllImport(@"$dllPath", CallingConvention = CallingConvention.StdCall, CharSet = CharSet.Ansi)]
    public static extern int VBVMR_SetParameterFloat(string paramName, float value);
}
"@

Add-Type -TypeDefinition $signature

if (-not (Get-Process -Name "voicemeeter8x64" -ErrorAction SilentlyContinue)) {
    if (Test-Path -LiteralPath $PrayerRoomConfig.VoicemeeterPath) {
        Start-Process -FilePath $PrayerRoomConfig.VoicemeeterPath
    } else {
        [VmOutputRemote]::VBVMR_RunVoicemeeter(3) | Out-Null
    }
    Start-Sleep -Seconds 5
}

$login = [VmOutputRemote]::VBVMR_Login()
if ($login -ne 0) {
    throw "Could not connect to Voicemeeter Remote API. Code: $login"
}

try {
    if ($Output -eq "Speakers") {
        $device = $PrayerRoomConfig.VoicemeeterRoomSpeakerDevice
        $label = "A1 ROOM SPEAKERS"
        $message = "Ceiling speakers are now the room output."
    } else {
        $device = $PrayerRoomConfig.VoicemeeterHeadphoneDevice
        $label = "A1 HEADPHONES"
        $message = "Headphones are now the room output."
    }

    $result = [VmOutputRemote]::VBVMR_SetParameterStringA("Bus(0).Device.wdm", $device)
    if ($result -lt 0) {
        throw "Voicemeeter rejected A1 output device '$device'. Code: $result"
    }

    [void][VmOutputRemote]::VBVMR_SetParameterStringA("Bus(0).Label", $label)
    [void][VmOutputRemote]::VBVMR_SetParameterFloat("Bus(0).Mute", 0)

    for ($attempt = 1; $attempt -le 10; $attempt++) {
        [void][VmOutputRemote]::VBVMR_IsParametersDirty()
        Start-Sleep -Milliseconds 250
    }

    Write-Host $message -ForegroundColor Green
    Write-Host "A1 device: $device"
} finally {
    [VmOutputRemote]::VBVMR_Logout() | Out-Null
}
