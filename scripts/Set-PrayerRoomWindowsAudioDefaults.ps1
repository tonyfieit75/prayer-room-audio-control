$ErrorActionPreference = "Stop"
. "$PSScriptRoot\prayer-room.config.ps1"

$signature = @"
using System;
using System.Runtime.InteropServices;

public enum ERole {
    eConsole = 0,
    eMultimedia = 1,
    eCommunications = 2
}

[StructLayout(LayoutKind.Sequential)]
public struct PROPERTYKEY {
    public Guid fmtid;
    public uint pid;
}

[ComImport]
[Guid("f8679f50-850a-41cf-9c72-430f290290c8")]
[InterfaceType(ComInterfaceType.InterfaceIsIUnknown)]
public interface IPolicyConfig {
    int GetMixFormat([MarshalAs(UnmanagedType.LPWStr)] string pszDeviceName, IntPtr ppFormat);
    int GetDeviceFormat([MarshalAs(UnmanagedType.LPWStr)] string pszDeviceName, int bDefault, IntPtr ppFormat);
    int ResetDeviceFormat([MarshalAs(UnmanagedType.LPWStr)] string pszDeviceName);
    int SetDeviceFormat([MarshalAs(UnmanagedType.LPWStr)] string pszDeviceName, IntPtr pEndpointFormat, IntPtr pMixFormat);
    int GetProcessingPeriod([MarshalAs(UnmanagedType.LPWStr)] string pszDeviceName, int bDefault, IntPtr pmftDefaultPeriod, IntPtr pmftMinimumPeriod);
    int SetProcessingPeriod([MarshalAs(UnmanagedType.LPWStr)] string pszDeviceName, IntPtr pmftPeriod);
    int GetShareMode([MarshalAs(UnmanagedType.LPWStr)] string pszDeviceName, IntPtr pMode);
    int SetShareMode([MarshalAs(UnmanagedType.LPWStr)] string pszDeviceName, IntPtr mode);
    int GetPropertyValue([MarshalAs(UnmanagedType.LPWStr)] string pszDeviceName, ref PROPERTYKEY key, IntPtr pv);
    int SetPropertyValue([MarshalAs(UnmanagedType.LPWStr)] string pszDeviceName, ref PROPERTYKEY key, IntPtr pv);
    int SetDefaultEndpoint([MarshalAs(UnmanagedType.LPWStr)] string wszDeviceId, ERole eRole);
    int SetEndpointVisibility([MarshalAs(UnmanagedType.LPWStr)] string pszDeviceName, int bVisible);
}

public static class PolicyConfigFactory {
    [DllImport("ole32.dll")]
    private static extern int CoCreateInstance(
        ref Guid rclsid,
        IntPtr pUnkOuter,
        uint dwClsContext,
        ref Guid riid,
        out IntPtr ppv
    );

    private static IPolicyConfig Create() {
        Guid clsid = new Guid("870af99c-171d-4f9e-af0d-e63df40c2bc9");
        Guid iid = new Guid("f8679f50-850a-41cf-9c72-430f290290c8");
        IntPtr policyPtr;
        int hr = CoCreateInstance(ref clsid, IntPtr.Zero, 1, ref iid, out policyPtr);
        if (hr != 0 || policyPtr == IntPtr.Zero) {
            Marshal.ThrowExceptionForHR(hr);
        }

        try {
            return (IPolicyConfig) Marshal.GetTypedObjectForIUnknown(policyPtr, typeof(IPolicyConfig));
        } finally {
            Marshal.Release(policyPtr);
        }
    }

    public static int SetDefaultEndpoint(string deviceId, ERole role) {
        IPolicyConfig policyConfig = Create();
        return policyConfig.SetDefaultEndpoint(deviceId, role);
    }
}
"@

Add-Type -TypeDefinition $signature -ErrorAction SilentlyContinue

function Set-DefaultEndpoint {
    param(
        [string] $DeviceId,
        [string] $DeviceName,
        [ERole[]] $Roles
    )

    foreach ($role in $Roles) {
        $result = [PolicyConfigFactory]::SetDefaultEndpoint($DeviceId, $role)
        if ($result -ne 0) {
            throw "Could not set $DeviceName as $role. HRESULT: 0x{0:X8}" -f $result
        }
    }
}

# WhatsApp often resets its own controls to "Default Communications Device".
# Make that default point to the Prayer Room routing so no manual dropdowns are needed.
Set-DefaultEndpoint `
    -DeviceId $PrayerRoomConfig.WhatsAppSpeakerDeviceId `
    -DeviceName $PrayerRoomConfig.WhatsAppSpeakerDeviceName `
    -Roles @([ERole]::eCommunications)

Set-DefaultEndpoint `
    -DeviceId $PrayerRoomConfig.WhatsAppMicDeviceId `
    -DeviceName $PrayerRoomConfig.WhatsAppMicDeviceName `
    -Roles @([ERole]::eCommunications)

Write-Host "Windows communication speaker: $($PrayerRoomConfig.WhatsAppSpeakerDeviceName)" -ForegroundColor Green
Write-Host "Windows communication microphone: $($PrayerRoomConfig.WhatsAppMicDeviceName)" -ForegroundColor Green
