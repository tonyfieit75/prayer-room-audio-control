param(
    [Parameter(Mandatory = $true)]
    [string] $Path,

    [int] $WaitSeconds = 8
)

$ErrorActionPreference = "Stop"

if (-not (Test-Path -LiteralPath $Path)) {
    throw "Announcement file not found: $Path"
}

function Get-AudioDurationSeconds {
    param([string] $AudioPath)

    $ffprobe = "C:\ffmpeg\bin\ffprobe.exe"
    if (-not (Test-Path -LiteralPath $ffprobe)) {
        $ffprobeCommand = Get-Command ffprobe.exe -ErrorAction SilentlyContinue
        if ($ffprobeCommand) {
            $ffprobe = $ffprobeCommand.Source
        }
    }

    if (Test-Path -LiteralPath $ffprobe) {
        $duration = & $ffprobe -v error -show_entries format=duration -of default=noprint_wrappers=1:nokey=1 $AudioPath
        if ($LASTEXITCODE -eq 0 -and $duration) {
            return [int] [math]::Ceiling([double] $duration)
        }
    }

    return 120
}

if ($WaitSeconds -le 0) {
    $WaitSeconds = (Get-AudioDurationSeconds -AudioPath $Path) + 2
}

$idlePath = Join-Path (Split-Path -Parent $Path) "recorder-idle-valid.wav"

$dllPath = "C:\Program Files (x86)\VB\Voicemeeter\VoicemeeterRemote64.dll"
if (-not (Test-Path -LiteralPath $dllPath)) {
    throw "VoicemeeterRemote64.dll was not found at $dllPath"
}

$signature = @"
using System;
using System.Runtime.InteropServices;

public static class VmAnnouncementRemote {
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

Add-Type -TypeDefinition $signature

$login = [VmAnnouncementRemote]::VBVMR_Login()
if ($login -ne 0) {
    throw "Voicemeeter Remote API was not ready. Code: $login"
}

function Set-VmFloat {
    param([string] $Name, [float] $Value)
    $result = [VmAnnouncementRemote]::VBVMR_SetParameterFloat($Name, $Value)
    if ($result -lt 0) {
        throw "Voicemeeter rejected $Name = $Value. Code: $result"
    }
}

function Set-VmString {
    param([string] $Name, [string] $Value)
    $result = [VmAnnouncementRemote]::VBVMR_SetParameterStringA($Name, $Value)
    if ($result -lt 0) {
        throw "Voicemeeter rejected $Name = '$Value'. Code: $result"
    }
}

function Invoke-VmScript {
    param([string] $Script)
    $result = [VmAnnouncementRemote]::VBVMR_SetParameters($Script)
    if ($result -ne 0) {
        throw "Voicemeeter rejected parameter script. Code: $result"
    }
}

try {
    # Announcements intentionally go to room, OBS, and WhatsApp.
    Invoke-VmScript "Recorder.A1=1;Recorder.A2=0;Recorder.A3=0;Recorder.A4=0;Recorder.A5=0;Recorder.B1=1;Recorder.B2=1;Recorder.B3=0;"

    Set-VmFloat "Recorder.Stop" 1
    Start-Sleep -Milliseconds 250
    Set-VmString "Recorder.Load" $Path
    Start-Sleep -Milliseconds 250
    Set-VmFloat "Recorder.Play" 1
    Write-Host "Playing announcement: $Path"
    Start-Sleep -Seconds $WaitSeconds
    Set-VmFloat "Recorder.Stop" 1
} finally {
    # Return the recorder to safe/default Prayer Room routing.
    Set-VmFloat "Recorder.Stop" 1
    if (Test-Path -LiteralPath $idlePath) {
        Set-VmString "Recorder.Load" $idlePath
    }
    Invoke-VmScript "Recorder.A1=0;Recorder.A2=0;Recorder.A3=0;Recorder.A4=0;Recorder.A5=0;Recorder.B1=1;Recorder.B2=0;Recorder.B3=0;"
    [VmAnnouncementRemote]::VBVMR_Logout() | Out-Null
}
