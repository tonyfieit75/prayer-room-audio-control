param(
    [ValidateSet("TalkLive", "MusicOn", "MusicHigh", "MusicLow", "MusicOff", "MicMute", "MicLive", "CallerMute", "CallerLive", "PanicSafe", "SelfMonitorOn", "SelfMonitorOff", "RoomMicOn", "RoomMicOff")]
    [string] $Mode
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

public static class VmModeRemote {
    [DllImport(@"$dllPath", CallingConvention = CallingConvention.StdCall)]
    public static extern int VBVMR_Login();

    [DllImport(@"$dllPath", CallingConvention = CallingConvention.StdCall)]
    public static extern int VBVMR_Logout();

    [DllImport(@"$dllPath", CallingConvention = CallingConvention.StdCall, CharSet = CharSet.Ansi)]
    public static extern int VBVMR_SetParameters(string script);

    [DllImport(@"$dllPath", CallingConvention = CallingConvention.StdCall, CharSet = CharSet.Ansi)]
    public static extern int VBVMR_SetParameterStringA(string paramName, string value);

    [DllImport(@"$dllPath", CallingConvention = CallingConvention.StdCall)]
    public static extern int VBVMR_IsParametersDirty();
}
"@

Add-Type -TypeDefinition $signature -ErrorAction SilentlyContinue

function Invoke-VmScript {
    param([string] $Script)

    $result = [VmModeRemote]::VBVMR_SetParameters($Script)
    if ($result -ne 0) {
        throw "Voicemeeter rejected parameter script. Code: $result"
    }

    for ($attempt = 1; $attempt -le 8; $attempt++) {
        [void][VmModeRemote]::VBVMR_IsParametersDirty()
        Start-Sleep -Milliseconds 150
    }
}

function Set-VmString {
    param(
        [string] $Name,
        [string] $Value
    )

    if ([string]::IsNullOrWhiteSpace($Value)) {
        return
    }

    $result = [VmModeRemote]::VBVMR_SetParameterStringA($Name, $Value)
    if ($result -lt 0) {
        throw "Voicemeeter rejected string parameter '$Name' = '$Value'. Code: $result"
    }

    for ($attempt = 1; $attempt -le 8; $attempt++) {
        [void][VmModeRemote]::VBVMR_IsParametersDirty()
        Start-Sleep -Milliseconds 150
    }
}

$login = [VmModeRemote]::VBVMR_Login()
if ($login -ne 0) {
    throw "Could not connect to Voicemeeter Remote API. Code: $login"
}

try {
    $serviceMicLiveScript = "Strip(0).Mute=0;Strip(0).A1=0;Strip(0).A2=0;Strip(0).B1=1;Strip(0).B2=1;Strip(0).B3=1;"

    switch ($Mode) {
        "TalkLive" {
            Invoke-VmScript "$serviceMicLiveScript Strip(2).Mute=0;Strip(2).Gain=-24;Strip(2).A1=1;Strip(2).B1=1;Strip(2).B2=1;Recorder.A1=1;Recorder.B1=1;Recorder.B2=1;Recorder.Gain=-24;"
            Write-Host "Talk Live mode: mic on, music lowered." -ForegroundColor Green
        }
        "MusicOn" {
            Invoke-VmScript ("{0} Strip(2).Mute=0;Strip(2).Gain={1};Strip(2).A1=1;Strip(2).B1=1;Strip(2).B2=1;Strip(2).B3=0;Recorder.A1=1;Recorder.B1=1;Recorder.B2=1;Recorder.Gain=0;" -f $serviceMicLiveScript, $PrayerRoomConfig.MusicStripGain)
            Write-Host "Music On mode: music to room, OBS, and Zoom send." -ForegroundColor Green
        }
        "MusicHigh" {
            Invoke-VmScript ("{0} Strip(2).Mute=0;Strip(2).Gain={1};Strip(2).A1=1;Strip(2).B1=1;Strip(2).B2=1;Strip(2).B3=0;Recorder.A1=1;Recorder.B1=1;Recorder.B2=1;Recorder.Gain=0;" -f $serviceMicLiveScript, $PrayerRoomConfig.MusicHighStripGain)
            Write-Host "Music High mode: music raised for listening." -ForegroundColor Green
        }
        "MusicLow" {
            Invoke-VmScript "$serviceMicLiveScript Strip(2).Mute=0;Strip(2).Gain=-24;Strip(2).A1=1;Strip(2).B1=1;Strip(2).B2=1;Strip(2).B3=0;Recorder.A1=1;Recorder.B1=1;Recorder.B2=1;Recorder.Gain=-24;"
            Write-Host "Music Low mode: background music level." -ForegroundColor Green
        }
        "MusicOff" {
            Invoke-VmScript "$serviceMicLiveScript Strip(2).Mute=1;Strip(2).B2=0;Recorder.A1=0;Recorder.B1=0;Recorder.B2=0;"
            Write-Host "Music Off mode: music muted, removed from Zoom send, and mic kept live." -ForegroundColor Green
        }
        "MicMute" {
            Invoke-VmScript "Strip(0).Mute=1;Strip(0).B1=0;Strip(0).B2=0;Strip(0).B3=0;"
            Write-Host "Mic muted: SM58 removed from OBS, WhatsApp, and mic backup." -ForegroundColor Yellow
        }
        "MicLive" {
            Invoke-VmScript $serviceMicLiveScript
            Write-Host "Mic live: SM58 restored to OBS, WhatsApp, and mic backup." -ForegroundColor Green
        }
        "CallerMute" {
            Invoke-VmScript "Strip(1).Mute=1;Strip(1).A1=0;Strip(1).B1=0;Strip(1).B2=0;"
            Write-Host "Caller muted from room and OBS." -ForegroundColor Yellow
        }
        "CallerLive" {
            Invoke-VmScript "Strip(1).Mute=0;Strip(1).A1=1;Strip(1).B1=1;Strip(1).B2=0;"
            Write-Host "Caller restored to room and OBS; caller is still blocked from WhatsApp send." -ForegroundColor Green
        }
        "PanicSafe" {
            Invoke-VmScript "Bus(0).Mute=1;Strip(0).Mute=1;Strip(0).B1=0;Strip(0).B2=0;Strip(0).B3=0;Strip(2).Mute=1;Strip(2).B2=0;Recorder.A1=0;Recorder.B2=0;"
            Write-Host "Panic Safe: room speaker muted, mic muted, music muted, WhatsApp send protected." -ForegroundColor Red
        }
        "RoomMicOn" {
            Invoke-VmScript ("Bus(0).Mute=0;Strip(0).Mute=0;Strip(0).A1=1;Strip(0).A2=0;Strip(0).B1=1;Strip(0).B2=1;Strip(0).B3=1;Strip(0).Gain={0};Strip(0).Comp={1};Strip(0).Gate=1;" -f $PrayerRoomConfig.RoomMicStripGain, $PrayerRoomConfig.RoomMicStripComp)
            Write-Host "Room Mic on: SM58 is lightly routed to ceiling speakers and kept live for OBS/Zoom/backup." -ForegroundColor Green
            Write-Host "If feedback or crunchy sound starts, press Room Off or Panic Safe and lower the room speaker volume." -ForegroundColor Yellow
        }
        "RoomMicOff" {
            Invoke-VmScript ("Strip(0).A1=0;Strip(0).A2=0;Strip(0).Mute=0;Strip(0).B1=1;Strip(0).B2=1;Strip(0).B3=1;Strip(0).Gain={0};Strip(0).Comp={1};Strip(0).Gate=0;" -f $PrayerRoomConfig.MicStripGain, $PrayerRoomConfig.MicStripComp)
            Write-Host "Room Mic off: SM58 removed from ceiling speakers and normal service mic gain restored." -ForegroundColor Yellow
        }
        "SelfMonitorOn" {
            Set-VmString "Bus(1).Device.wdm" $PrayerRoomConfig.VoicemeeterHeadphoneDevice
            Invoke-VmScript "Bus(0).Mute=0;Bus(1).Mute=0;Strip(0).Mute=0;Strip(0).A1=0;Strip(0).A2=1;Strip(0).B1=1;Strip(0).B2=1;Strip(0).B3=1;"
            Write-Host "Self-monitor on: SM58 is routed to A2 headphones only. The mic is not sent to ceiling speakers." -ForegroundColor Green
        }
        "SelfMonitorOff" {
            Invoke-VmScript "Strip(0).A1=0;Strip(0).A2=0;Strip(0).Mute=0;Strip(0).B1=1;Strip(0).B2=1;Strip(0).B3=1;"
            Write-Host "Self-monitor off: SM58 removed from local monitor and kept live for service sends." -ForegroundColor Yellow
        }
    }
} finally {
    [VmModeRemote]::VBVMR_Logout() | Out-Null
}
