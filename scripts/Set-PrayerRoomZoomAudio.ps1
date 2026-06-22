param(
    [switch] $NoLaunch,
    [switch] $UseObsAudio
)

$ErrorActionPreference = "Stop"
. "$PSScriptRoot\prayer-room.config.ps1"

function ConvertTo-HexAscii {
    param([string] $Text)

    $bytes = [Text.Encoding]::ASCII.GetBytes($Text)
    -join ($bytes | ForEach-Object { $_.ToString("x2") })
}

$signature = @"
using System;
using System.Runtime.InteropServices;

public enum ZoomAudioRole {
    eConsole = 0,
    eMultimedia = 1,
    eCommunications = 2
}

[StructLayout(LayoutKind.Sequential)]
public struct ZoomAudioPropertyKey {
    public Guid fmtid;
    public uint pid;
}

[ComImport]
[Guid("f8679f50-850a-41cf-9c72-430f290290c8")]
[InterfaceType(ComInterfaceType.InterfaceIsIUnknown)]
public interface IZoomAudioPolicyConfig {
    int GetMixFormat([MarshalAs(UnmanagedType.LPWStr)] string pszDeviceName, IntPtr ppFormat);
    int GetDeviceFormat([MarshalAs(UnmanagedType.LPWStr)] string pszDeviceName, int bDefault, IntPtr ppFormat);
    int ResetDeviceFormat([MarshalAs(UnmanagedType.LPWStr)] string pszDeviceName);
    int SetDeviceFormat([MarshalAs(UnmanagedType.LPWStr)] string pszDeviceName, IntPtr pEndpointFormat, IntPtr pMixFormat);
    int GetProcessingPeriod([MarshalAs(UnmanagedType.LPWStr)] string pszDeviceName, int bDefault, IntPtr pmftDefaultPeriod, IntPtr pmftMinimumPeriod);
    int SetProcessingPeriod([MarshalAs(UnmanagedType.LPWStr)] string pszDeviceName, IntPtr pmftPeriod);
    int GetShareMode([MarshalAs(UnmanagedType.LPWStr)] string pszDeviceName, IntPtr pMode);
    int SetShareMode([MarshalAs(UnmanagedType.LPWStr)] string pszDeviceName, IntPtr mode);
    int GetPropertyValue([MarshalAs(UnmanagedType.LPWStr)] string pszDeviceName, ref ZoomAudioPropertyKey key, IntPtr pv);
    int SetPropertyValue([MarshalAs(UnmanagedType.LPWStr)] string pszDeviceName, ref ZoomAudioPropertyKey key, IntPtr pv);
    int SetDefaultEndpoint([MarshalAs(UnmanagedType.LPWStr)] string wszDeviceId, ZoomAudioRole eRole);
    int SetEndpointVisibility([MarshalAs(UnmanagedType.LPWStr)] string pszDeviceName, int bVisible);
}

public static class ZoomAudioPolicyConfigFactory {
    [DllImport("ole32.dll")]
    private static extern int CoCreateInstance(
        ref Guid rclsid,
        IntPtr pUnkOuter,
        uint dwClsContext,
        ref Guid riid,
        out IntPtr ppv
    );

    private static IZoomAudioPolicyConfig Create() {
        Guid clsid = new Guid("870af99c-171d-4f9e-af0d-e63df40c2bc9");
        Guid iid = new Guid("f8679f50-850a-41cf-9c72-430f290290c8");
        IntPtr policyPtr;
        int hr = CoCreateInstance(ref clsid, IntPtr.Zero, 1, ref iid, out policyPtr);
        if (hr != 0 || policyPtr == IntPtr.Zero) {
            Marshal.ThrowExceptionForHR(hr);
        }

        try {
            return (IZoomAudioPolicyConfig) Marshal.GetTypedObjectForIUnknown(policyPtr, typeof(IZoomAudioPolicyConfig));
        } finally {
            Marshal.Release(policyPtr);
        }
    }

    public static int SetDefaultEndpoint(string deviceId, ZoomAudioRole role) {
        IZoomAudioPolicyConfig policyConfig = Create();
        return policyConfig.SetDefaultEndpoint(deviceId, role);
    }
}
"@

Add-Type -TypeDefinition $signature -ErrorAction SilentlyContinue

function Set-DefaultEndpoint {
    param(
        [string] $DeviceId,
        [string] $DeviceName,
        [ZoomAudioRole[]] $Roles
    )

    foreach ($role in $Roles) {
        $result = [ZoomAudioPolicyConfigFactory]::SetDefaultEndpoint($DeviceId, $role)
        if ($result -ne 0) {
            throw "Could not set $DeviceName as $role. HRESULT: 0x{0:X8}" -f $result
        }
    }
}

if (-not (Test-Path -LiteralPath $PrayerRoomConfig.ZoomPath)) {
    throw "Zoom was not found at $($PrayerRoomConfig.ZoomPath)"
}

Write-Host "Preparing Zoom audio routing..." -ForegroundColor Cyan

$targetMicName = $PrayerRoomConfig.ZoomMicDeviceName
$targetMicId = $PrayerRoomConfig.ZoomMicDeviceId
if ($UseObsAudio) {
    $targetMicName = $PrayerRoomConfig.ZoomObsMicDeviceName
    $targetMicId = $PrayerRoomConfig.ZoomObsMicDeviceId
}

$zoomProcesses = Get-Process -Name "Zoom","CptHost" -ErrorAction SilentlyContinue
if ($zoomProcesses) {
    Write-Host "Closing Zoom so the speaker and microphone settings can be applied cleanly..." -ForegroundColor Yellow
    $zoomProcesses | Stop-Process -Force
    Start-Sleep -Seconds 3
}

& "$PSScriptRoot\Apply-Voicemeeter-PrayerRoom.ps1"
& "$PSScriptRoot\Set-PrayerRoomMode.ps1" -Mode MicLive
& "$PSScriptRoot\Set-PrayerRoomMode.ps1" -Mode CallerLive

Set-DefaultEndpoint `
    -DeviceId $PrayerRoomConfig.ZoomSpeakerDeviceId `
    -DeviceName $PrayerRoomConfig.ZoomSpeakerDeviceName `
    -Roles @([ZoomAudioRole]::eCommunications)

Set-DefaultEndpoint `
    -DeviceId $targetMicId `
    -DeviceName $targetMicName `
    -Roles @([ZoomAudioRole]::eCommunications)

$zoomDataFolder = Join-Path $env:APPDATA "Zoom\data"
$viperPath = Join-Path $zoomDataFolder "viper.ini"
if (Test-Path -LiteralPath $viperPath) {
    $backupPath = Join-Path $zoomDataFolder ("viper.ini.prayer-room-{0}.bak" -f (Get-Date -Format "yyyyMMdd-HHmmss"))
    Copy-Item -LiteralPath $viperPath -Destination $backupPath -Force

    $viper = Get-Content -LiteralPath $viperPath -Raw
    $micHex = ConvertTo-HexAscii $targetMicName
    $speakerHex = ConvertTo-HexAscii $PrayerRoomConfig.ZoomSpeakerDeviceId

    if ($viper -match "(?m)^AECBSMIC=") {
        $viper = $viper -replace "(?m)^AECBSMIC=.*$", "AECBSMIC=$micHex"
    } else {
        $viper = $viper -replace "(?m)^\[APE\]\s*", "[APE]`r`nAECBSMIC=$micHex`r`n"
    }

    if ($viper -match "(?m)^AECBSSPK=") {
        $viper = $viper -replace "(?m)^AECBSSPK=.*$", "AECBSSPK=$speakerHex"
    } else {
        $viper = $viper -replace "(?m)^\[APE\]\s*", "[APE]`r`nAECBSSPK=$speakerHex`r`n"
    }

    Set-Content -LiteralPath $viperPath -Value $viper -Encoding ASCII
    Write-Host "Updated Zoom local audio hints: $viperPath" -ForegroundColor Green
    Write-Host "Backup: $backupPath"
}

Write-Host ""
Write-Host "Zoom microphone should be: $targetMicName" -ForegroundColor Green
Write-Host "Zoom speaker should be: $($PrayerRoomConfig.ZoomSpeakerDeviceName)" -ForegroundColor Green
Write-Host "Zoom caller return should move Voicemeeter strip 2 ZOOM/WA CALLER -> ROOM+OBS." -ForegroundColor Cyan
Write-Host "Your SM58 and music should reach Zoom through B2." -ForegroundColor Cyan
Write-Host ""
Write-Host "Manual Zoom settings to verify in the test meeting:" -ForegroundColor Yellow
Write-Host "1. Microphone: Same as System, or $($PrayerRoomConfig.ZoomMicDeviceName)"
Write-Host "2. Speaker: Same as System, or $($PrayerRoomConfig.ZoomSpeakerDeviceName)"
Write-Host "3. Enable Original Sound for Musicians if available."
Write-Host "4. Disable/low noise suppression for music tests if Zoom allows it."

if (-not $NoLaunch) {
    Start-Process -FilePath $PrayerRoomConfig.ZoomPath
    Write-Host "Zoom launched." -ForegroundColor Green
}
