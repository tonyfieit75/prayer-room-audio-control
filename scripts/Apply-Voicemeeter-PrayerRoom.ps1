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

    [DllImport(@"$dllPath", CallingConvention = CallingConvention.StdCall)]
    public static extern int VBVMR_IsParametersDirty();

    [DllImport(@"$dllPath", CallingConvention = CallingConvention.StdCall, CharSet = CharSet.Ansi)]
    public static extern int VBVMR_SetParameterFloat(string paramName, float value);

    [DllImport(@"$dllPath", CallingConvention = CallingConvention.StdCall, CharSet = CharSet.Ansi)]
    public static extern int VBVMR_SetParameters(string script);

    [DllImport(@"$dllPath", CallingConvention = CallingConvention.StdCall, CharSet = CharSet.Ansi)]
    public static extern int VBVMR_GetParameterFloat(string paramName, out float value);

    [DllImport(@"$dllPath", CallingConvention = CallingConvention.StdCall, CharSet = CharSet.Ansi)]
    public static extern int VBVMR_SetParameterStringA(string paramName, string value);
}
"@

Add-Type -TypeDefinition $signature -ErrorAction SilentlyContinue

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

function Sync-VmParameters {
    for ($attempt = 1; $attempt -le 10; $attempt++) {
        [void][VmRemote]::VBVMR_IsParametersDirty()
        Start-Sleep -Milliseconds 250
    }
}

function Invoke-VmScript {
    param([string] $Script)
    $result = [VmRemote]::VBVMR_SetParameters($Script)
    if ($result -ne 0) {
        throw "Voicemeeter rejected parameter script. Code: $result"
    }
}

function Get-VmFloat {
    param([string] $Name)
    $value = [float] 0
    $result = [VmRemote]::VBVMR_GetParameterFloat($Name, [ref] $value)
    if ($result -lt 0) {
        throw "Voicemeeter could not read $Name. Code: $result"
    }
    return $value
}

function Assert-VmFloat {
    param([string] $Name, [float] $Expected)
    $actual = Get-VmFloat $Name
    if ([math]::Abs($actual - $Expected) -gt 0.01) {
        throw "Voicemeeter route verification failed for $Name. Expected $Expected, got $actual."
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

function Connect-VoicemeeterRemote {
    for ($attempt = 1; $attempt -le 6; $attempt++) {
        $login = [VmRemote]::VBVMR_Login()
        if ($login -eq 0) {
            return
        }

        if ($login -eq 1) {
            [VmRemote]::VBVMR_RunVoicemeeter(3) | Out-Null
            Start-Sleep -Seconds 3
            continue
        }

        if ($login -lt 0 -and $attempt -eq 6) {
            throw "Could not connect to Voicemeeter Remote API. Code: $login"
        }

        Start-Sleep -Seconds 2
    }

    throw "Voicemeeter Remote API did not become ready."
}

Connect-VoicemeeterRemote

try {
    Write-Host "Applying safe Prayer Room routing..." -ForegroundColor Cyan

    Set-VmString "Strip(0).Label" "1 MIC -> OBS+WA"
    Set-VmString "Strip(1).Label" "2 ZOOM/WA -> ROOM"
    Set-VmString "Strip(2).Label" "3 MUSIC -> ALL"
    Set-VmString "Strip(5).Label" "6 PC AUDIO -> ROOM+OBS"
    Set-VmString "Strip(6).Label" "7 AUX -> ROOM+OBS"
    Set-VmString "Bus(0).Label" "A1 ROOM SPEAKERS"
    Set-VmString "Bus(1).Label" "A2 HEADPHONES"
    Set-VmString "Bus(5).Label" "B1 OBS REC"
    Set-VmString "Bus(6).Label" "B2 ZOOM/WA SEND"
    Set-VmString "Bus(7).Label" "B3 MIC BACKUP"

    Set-VmString "Strip(0).Device.wdm" $PrayerRoomConfig.VoicemeeterMicDevice
    Set-VmString "Strip(1).Device.wdm" $PrayerRoomConfig.VoicemeeterWhatsAppReturnDevice
    Set-VmString "Strip(2).Device.wdm" $PrayerRoomConfig.VoicemeeterMusicDevice
    Set-VmString "Bus(0).Device.wdm" $PrayerRoomConfig.VoicemeeterA1Device
    Set-VmString "Bus(1).Device.wdm" $PrayerRoomConfig.VoicemeeterHeadphoneDevice

    # Start from a safe room state: mic is not sent loudly to ceiling speakers.
    Set-VmFloat "Strip(0).A1" 0
    Set-VmFloat "Strip(0).A2" 0
    Set-VmFloat "Strip(0).A3" 0
    Set-VmFloat "Strip(0).A4" 0
    Set-VmFloat "Strip(0).A5" 0
    Set-VmFloat "Strip(0).B1" 1
    Set-VmFloat "Strip(0).B2" 1
    Set-VmFloat "Strip(0).B3" 1
    Set-VmFloat "Strip(0).Mono" 1
    Set-VmFloat "Strip(0).Gain" $PrayerRoomConfig.MicStripGain
    Set-VmFloat "Strip(0).Comp" $PrayerRoomConfig.MicStripComp
    Set-VmFloat "Strip(0).Gate" 0
    Set-VmFloat "Strip(0).Mute" 0

    # Zoom and WhatsApp caller audio return through Cable A on the second hardware strip.
    # Send it to the room and OBS, but never back to WhatsApp's mic send.
    Set-VmFloat "Strip(1).A1" 1
    Set-VmFloat "Strip(1).A2" 0
    Set-VmFloat "Strip(1).A3" 0
    Set-VmFloat "Strip(1).A4" 0
    Set-VmFloat "Strip(1).A5" 0
    Set-VmFloat "Strip(1).B1" 1
    Set-VmFloat "Strip(1).B2" 0
    Set-VmFloat "Strip(1).B3" 0
    Set-VmFloat "Strip(1).Gain" 0
    Set-VmFloat "Strip(1).Mute" 0

    # Music returns through Cable B on the third hardware strip. Music is allowed
    # to go to WhatsApp, unlike caller audio.
    Set-VmFloat "Strip(2).A1" 1
    Set-VmFloat "Strip(2).A2" 0
    Set-VmFloat "Strip(2).A3" 0
    Set-VmFloat "Strip(2).A4" 0
    Set-VmFloat "Strip(2).A5" 0
    Set-VmFloat "Strip(2).B1" 1
    Set-VmFloat "Strip(2).B2" 1
    Set-VmFloat "Strip(2).B3" 0
    Set-VmFloat "Strip(2).Gain" $PrayerRoomConfig.MusicStripGain
    Set-VmFloat "Strip(2).Mute" 0

    # First virtual input: computer/music audio goes to room and recording,
    # but does not go back to WhatsApp's mic send.
    Set-VmFloat "Strip(5).A1" 1
    Set-VmFloat "Strip(5).A2" 0
    Set-VmFloat "Strip(5).A3" 0
    Set-VmFloat "Strip(5).A4" 0
    Set-VmFloat "Strip(5).A5" 0
    Set-VmFloat "Strip(5).B1" 1
    Set-VmFloat "Strip(5).B2" 0
    Set-VmFloat "Strip(5).B3" 0
    Set-VmFloat "Strip(5).Gain" -6
    Set-VmFloat "Strip(5).Mute" 0

    # Keep the other common virtual input away from the WhatsApp send as a loop guard.
    Set-VmFloat "Strip(6).A1" 1
    Set-VmFloat "Strip(6).A2" 0
    Set-VmFloat "Strip(6).A3" 0
    Set-VmFloat "Strip(6).A4" 0
    Set-VmFloat "Strip(6).A5" 0
    Set-VmFloat "Strip(6).B1" 1
    Set-VmFloat "Strip(6).B2" 0
    Set-VmFloat "Strip(6).B3" 0
    Set-VmFloat "Strip(6).Gain" -6

    # The built-in cassette/recorder can reopen with every route enabled. Keep it
    # out of the room and WhatsApp send; OBS is the recorder for this setup.
    Set-VmFloat "Recorder.A1" 0
    Set-VmFloat "Recorder.A2" 0
    Set-VmFloat "Recorder.A3" 0
    Set-VmFloat "Recorder.A4" 0
    Set-VmFloat "Recorder.A5" 0
    Set-VmFloat "Recorder.B1" 1
    Set-VmFloat "Recorder.B2" 0
    Set-VmFloat "Recorder.B3" 0

    # Conservative bus levels.
    Set-VmFloat "Bus(0).Gain" 0
    Set-VmFloat "Bus(0).Mute" 0
    Set-VmFloat "Bus(1).Gain" 0
    Set-VmFloat "Bus(1).Mute" 0
    Set-VmFloat "Bus(5).Gain" 0
    Set-VmFloat "Bus(5).Mute" 0
    Set-VmFloat "Bus(6).Gain" 0
    Set-VmFloat "Bus(6).Mute" 0
    Sync-VmParameters

    # Re-apply the values that affect post-media recovery. Voicemeeter can report
    # success before the value is visible to other apps, so these are set after a
    # sync pass as well.
    Set-VmFloat "Strip(0).Gain" $PrayerRoomConfig.MicStripGain
    Set-VmFloat "Strip(0).Comp" $PrayerRoomConfig.MicStripComp
    Set-VmFloat "Strip(2).Gain" $PrayerRoomConfig.MusicStripGain
    Invoke-VmScript ("Strip(0).Gain={0};Strip(2).Gain={1};" -f $PrayerRoomConfig.MicStripGain, $PrayerRoomConfig.MusicStripGain)
    Set-VmFloat "Recorder.A1" 0
    Set-VmFloat "Recorder.B1" 1
    Set-VmFloat "Recorder.B2" 0
    Sync-VmParameters

    @(
        "Strip(0).A1=0;Strip(0).A2=0;Strip(0).A3=0;Strip(0).A4=0;Strip(0).A5=0;Strip(0).B1=1;Strip(0).B2=1;Strip(0).B3=1;",
        "Strip(1).A1=1;Strip(1).A2=0;Strip(1).A3=0;Strip(1).A4=0;Strip(1).A5=0;Strip(1).B1=1;Strip(1).B2=0;Strip(1).B3=0;",
        "Strip(2).A1=1;Strip(2).A2=0;Strip(2).A3=0;Strip(2).A4=0;Strip(2).A5=0;Strip(2).B1=1;Strip(2).B2=1;Strip(2).B3=0;",
        "Strip(5).A1=1;Strip(5).A2=0;Strip(5).A3=0;Strip(5).A4=0;Strip(5).A5=0;Strip(5).B1=1;Strip(5).B2=0;Strip(5).B3=0;",
        "Strip(6).A1=1;Strip(6).A2=0;Strip(6).A3=0;Strip(6).A4=0;Strip(6).A5=0;Strip(6).B1=1;Strip(6).B2=0;Strip(6).B3=0;",
        "Recorder.A1=0;Recorder.A2=0;Recorder.A3=0;Recorder.A4=0;Recorder.A5=0;Recorder.B1=1;Recorder.B2=0;Recorder.B3=0;"
    ) | ForEach-Object {
        Invoke-VmScript $_
        Start-Sleep -Milliseconds 100
    }

    Start-Sleep -Milliseconds 500
    Sync-VmParameters

    Assert-VmFloat "Strip(0).A1" 0
    Assert-VmFloat "Strip(0).B1" 1
    Assert-VmFloat "Strip(0).B2" 1
    Assert-VmFloat "Strip(0).B3" 1
    Assert-VmFloat "Strip(0).Gain" $PrayerRoomConfig.MicStripGain
    Assert-VmFloat "Strip(1).A1" 1
    Assert-VmFloat "Strip(1).B1" 1
    Assert-VmFloat "Strip(1).B2" 0
    Assert-VmFloat "Strip(2).A1" 1
    Assert-VmFloat "Strip(2).B1" 1
    Assert-VmFloat "Strip(2).Gain" $PrayerRoomConfig.MusicStripGain
    Assert-VmFloat "Recorder.A1" 0
    Assert-VmFloat "Recorder.B1" 1
    Assert-VmFloat "Recorder.B2" 0

    Write-Host "Voicemeeter routing applied." -ForegroundColor Green
    Write-Host "Manual check: WhatsApp caller audio must not be routed to B2."
    Write-Host "Manual check: A1 hardware out should be your Focusrite Scarlett output."
    & "$PSScriptRoot\Show-PrayerRoomLegend.ps1"
} finally {
    [VmRemote]::VBVMR_Logout() | Out-Null
}

