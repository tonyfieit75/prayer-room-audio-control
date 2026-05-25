$ErrorActionPreference = "Stop"
. "$PSScriptRoot\prayer-room.config.ps1"

$dllPath = "C:\Program Files (x86)\VB\Voicemeeter\VoicemeeterRemote64.dll"
if (-not (Test-Path -LiteralPath $dllPath)) {
    throw "VoicemeeterRemote64.dll was not found at $dllPath"
}

$signature = @"
using System;
using System.Runtime.InteropServices;

public static class VmRemote {
    [DllImport(@"$dllPath", CallingConvention = CallingConvention.StdCall)]
    public static extern int VBVMR_Login();

    [DllImport(@"$dllPath", CallingConvention = CallingConvention.StdCall)]
    public static extern int VBVMR_Logout();

    [DllImport(@"$dllPath", CallingConvention = CallingConvention.StdCall)]
    public static extern int VBVMR_RunVoicemeeter(Int64 type);

    [DllImport(@"$dllPath", CallingConvention = CallingConvention.StdCall, CharSet = CharSet.Ansi)]
    public static extern int VBVMR_SetParameterFloat(string paramName, float value);

    [DllImport(@"$dllPath", CallingConvention = CallingConvention.StdCall, CharSet = CharSet.Ansi)]
    public static extern int VBVMR_SetParameterStringA(string paramName, string value);
}
"@

Add-Type -TypeDefinition $signature

function Set-VmFloat {
    param([string] $Name, [float] $Value)
    $result = [VmRemote]::VBVMR_SetParameterFloat($Name, $Value)
    if ($result -lt 0) {
        Write-Warning "Voicemeeter rejected $Name = $Value with code $result"
    }
}

function Set-VmString {
    param([string] $Name, [string] $Value)
    if ([string]::IsNullOrWhiteSpace($Value)) { return }
    $result = [VmRemote]::VBVMR_SetParameterStringA($Name, $Value)
    if ($result -lt 0) {
        Write-Warning "Voicemeeter rejected $Name = '$Value' with code $result"
    }
}

if (-not (Get-Process -Name "voicemeeter8x64" -ErrorAction SilentlyContinue)) {
    if (Test-Path -LiteralPath $PrayerRoomConfig.VoicemeeterPath) {
        Start-Process -FilePath $PrayerRoomConfig.VoicemeeterPath
        Start-Sleep -Seconds 5
    } else {
        [VmRemote]::VBVMR_RunVoicemeeter(3) | Out-Null
        Start-Sleep -Seconds 5
    }
}

$login = [VmRemote]::VBVMR_Login()
if ($login -lt 0) {
    throw "Could not connect to Voicemeeter Remote API. Code: $login"
}

try {
    Write-Host "Applying safe Prayer Room routing..." -ForegroundColor Cyan

    Set-VmString "Strip[0].Label" "SM58 Mic"
    Set-VmString "Strip[5].Label" "WhatsApp / Music"
    Set-VmString "Bus[0].Label" "Room Speakers"
    Set-VmString "Bus[5].Label" "OBS Recording"
    Set-VmString "Bus[6].Label" "WhatsApp Send"

    Set-VmString "Strip[0].Device.wdm" $PrayerRoomConfig.VoicemeeterMicDevice
    Set-VmString "Bus[0].Device.wdm" $PrayerRoomConfig.VoicemeeterA1Device

    # Start from a safe room state: mic is not sent loudly to ceiling speakers.
    Set-VmFloat "Strip[0].A1" 0
    Set-VmFloat "Strip[0].B1" 1
    Set-VmFloat "Strip[0].B2" 1
    Set-VmFloat "Strip[0].Gain" 0
    Set-VmFloat "Strip[0].Mute" 0

    # First virtual input: app/WhatsApp/music audio goes to room and recording,
    # but does not go back to WhatsApp's mic send.
    Set-VmFloat "Strip[5].A1" 1
    Set-VmFloat "Strip[5].B1" 1
    Set-VmFloat "Strip[5].B2" 0
    Set-VmFloat "Strip[5].Gain" -6
    Set-VmFloat "Strip[5].Mute" 0

    # Keep the other common virtual input away from the WhatsApp send as a loop guard.
    Set-VmFloat "Strip[6].A1" 1
    Set-VmFloat "Strip[6].B1" 1
    Set-VmFloat "Strip[6].B2" 0
    Set-VmFloat "Strip[6].Gain" -6

    # Conservative bus levels.
    Set-VmFloat "Bus[0].Gain" -12
    Set-VmFloat "Bus[0].Mute" 0
    Set-VmFloat "Bus[5].Gain" 0
    Set-VmFloat "Bus[5].Mute" 0
    Set-VmFloat "Bus[6].Gain" 0
    Set-VmFloat "Bus[6].Mute" 0

    Write-Host "Voicemeeter routing applied." -ForegroundColor Green
    Write-Host "Manual check: WhatsApp caller audio must not be routed to B2."
    Write-Host "Manual check: A1 hardware out should be your Focusrite Scarlett output."
} finally {
    [VmRemote]::VBVMR_Logout() | Out-Null
}

