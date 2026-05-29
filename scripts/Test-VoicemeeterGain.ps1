$ErrorActionPreference = "Stop"

$dllPath = "C:\Program Files (x86)\VB\Voicemeeter\VoicemeeterRemote64.dll"

$signature = @"
using System;
using System.Runtime.InteropServices;

public static class VmGainTestRemote {
    [DllImport(@"$dllPath", CallingConvention = CallingConvention.StdCall)]
    public static extern int VBVMR_Login();

    [DllImport(@"$dllPath", CallingConvention = CallingConvention.StdCall)]
    public static extern int VBVMR_Logout();

    [DllImport(@"$dllPath", CallingConvention = CallingConvention.StdCall, CharSet = CharSet.Ansi)]
    public static extern int VBVMR_SetParameterFloat(string paramName, float value);

    [DllImport(@"$dllPath", CallingConvention = CallingConvention.StdCall, CharSet = CharSet.Ansi)]
    public static extern int VBVMR_GetParameterFloat(string paramName, out float value);
}
"@

Add-Type -TypeDefinition $signature
[VmGainTestRemote]::VBVMR_Login() | Out-Null

try {
    @(0, 3, 6, 8, 10, 12) | ForEach-Object {
        $target = [float] $_
        [VmGainTestRemote]::VBVMR_SetParameterFloat("Strip(0).Gain", $target) | Out-Null
        Start-Sleep -Milliseconds 300
        $value = [float] 0
        [VmGainTestRemote]::VBVMR_GetParameterFloat("Strip(0).Gain", [ref] $value) | Out-Null
        [PSCustomObject]@{
            Target = $target
            Readback = $value
        }
    } | Format-Table -AutoSize
} finally {
    [VmGainTestRemote]::VBVMR_Logout() | Out-Null
}
