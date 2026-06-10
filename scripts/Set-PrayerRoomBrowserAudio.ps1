$ErrorActionPreference = "Stop"
. "$PSScriptRoot\prayer-room.config.ps1"

$signature = @"
using System;
using System.Runtime.InteropServices;

public enum BrowserAudioRole {
    eConsole = 0,
    eMultimedia = 1,
    eCommunications = 2
}

[StructLayout(LayoutKind.Sequential)]
public struct BrowserAudioPropertyKey {
    public Guid fmtid;
    public uint pid;
}

[ComImport]
[Guid("f8679f50-850a-41cf-9c72-430f290290c8")]
[InterfaceType(ComInterfaceType.InterfaceIsIUnknown)]
public interface IBrowserAudioPolicyConfig {
    int GetMixFormat([MarshalAs(UnmanagedType.LPWStr)] string pszDeviceName, IntPtr ppFormat);
    int GetDeviceFormat([MarshalAs(UnmanagedType.LPWStr)] string pszDeviceName, int bDefault, IntPtr ppFormat);
    int ResetDeviceFormat([MarshalAs(UnmanagedType.LPWStr)] string pszDeviceName);
    int SetDeviceFormat([MarshalAs(UnmanagedType.LPWStr)] string pszDeviceName, IntPtr pEndpointFormat, IntPtr pMixFormat);
    int GetProcessingPeriod([MarshalAs(UnmanagedType.LPWStr)] string pszDeviceName, int bDefault, IntPtr pmftDefaultPeriod, IntPtr pmftMinimumPeriod);
    int SetProcessingPeriod([MarshalAs(UnmanagedType.LPWStr)] string pszDeviceName, IntPtr pmftPeriod);
    int GetShareMode([MarshalAs(UnmanagedType.LPWStr)] string pszDeviceName, IntPtr pMode);
    int SetShareMode([MarshalAs(UnmanagedType.LPWStr)] string pszDeviceName, IntPtr mode);
    int GetPropertyValue([MarshalAs(UnmanagedType.LPWStr)] string pszDeviceName, ref BrowserAudioPropertyKey key, IntPtr pv);
    int SetPropertyValue([MarshalAs(UnmanagedType.LPWStr)] string pszDeviceName, ref BrowserAudioPropertyKey key, IntPtr pv);
    int SetDefaultEndpoint([MarshalAs(UnmanagedType.LPWStr)] string wszDeviceId, BrowserAudioRole eRole);
    int SetEndpointVisibility([MarshalAs(UnmanagedType.LPWStr)] string pszDeviceName, int bVisible);
}

public static class BrowserAudioPolicyConfigFactory {
    [DllImport("ole32.dll")]
    private static extern int CoCreateInstance(
        ref Guid rclsid,
        IntPtr pUnkOuter,
        uint dwClsContext,
        ref Guid riid,
        out IntPtr ppv
    );

    private static IBrowserAudioPolicyConfig Create() {
        Guid clsid = new Guid("870af99c-171d-4f9e-af0d-e63df40c2bc9");
        Guid iid = new Guid("f8679f50-850a-41cf-9c72-430f290290c8");
        IntPtr policyPtr;
        int hr = CoCreateInstance(ref clsid, IntPtr.Zero, 1, ref iid, out policyPtr);
        if (hr != 0 || policyPtr == IntPtr.Zero) {
            Marshal.ThrowExceptionForHR(hr);
        }

        try {
            return (IBrowserAudioPolicyConfig) Marshal.GetTypedObjectForIUnknown(policyPtr, typeof(IBrowserAudioPolicyConfig));
        } finally {
            Marshal.Release(policyPtr);
        }
    }

    public static int SetDefaultEndpoint(string deviceId, BrowserAudioRole role) {
        IBrowserAudioPolicyConfig policyConfig = Create();
        return policyConfig.SetDefaultEndpoint(deviceId, role);
    }
}
"@

Add-Type -TypeDefinition $signature -ErrorAction SilentlyContinue

function Set-DefaultEndpoint {
    param(
        [string] $DeviceId,
        [string] $DeviceName,
        [BrowserAudioRole[]] $Roles
    )

    foreach ($role in $Roles) {
        $result = [BrowserAudioPolicyConfigFactory]::SetDefaultEndpoint($DeviceId, $role)
        if ($result -ne 0) {
            throw "Could not set $DeviceName as $role. HRESULT: 0x{0:X8}" -f $result
        }
    }
}

& "$PSScriptRoot\Apply-Voicemeeter-PrayerRoom.ps1"
& "$PSScriptRoot\Set-PrayerRoomMode.ps1" -Mode MusicOn
& "$PSScriptRoot\Set-PrayerRoomMode.ps1" -Mode CallerLive

Set-DefaultEndpoint `
    -DeviceId $PrayerRoomConfig.VlcMusicOutputDeviceId `
    -DeviceName $PrayerRoomConfig.VlcMusicOutputDeviceName `
    -Roles @([BrowserAudioRole]::eConsole, [BrowserAudioRole]::eMultimedia)

Write-Host "Browser/system playback is now routed to: $($PrayerRoomConfig.VlcMusicOutputDeviceName)" -ForegroundColor Green
Write-Host "Voicemeeter strip to watch: 3 MUSIC -> ALL" -ForegroundColor Cyan
Write-Host "OBS and REAPER final mix will capture Chrome/Edge audio through B1." -ForegroundColor Green
Write-Host ""
Write-Host "If Chrome or Edge was already open and still bypasses Voicemeeter, close and reopen that browser." -ForegroundColor Yellow
Write-Host "In Windows Volume Mixer, Chrome/Edge should be set to Default or $($PrayerRoomConfig.VlcMusicOutputDeviceName)." -ForegroundColor Yellow
