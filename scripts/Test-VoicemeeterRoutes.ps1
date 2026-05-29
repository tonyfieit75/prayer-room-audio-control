$ErrorActionPreference = "Stop"

$dllPath = "C:\Program Files (x86)\VB\Voicemeeter\VoicemeeterRemote64.dll"

$signature = @"
using System;
using System.Runtime.InteropServices;

public static class VmRouteTestRemote {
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
[VmRouteTestRemote]::VBVMR_Login() | Out-Null

try {
    @(
        "Strip(2).B2",
        "Strip[2].B2",
        "Strip(3).B2",
        "Strip[3].B2",
        "Strip(4).B2",
        "Strip[4].B2",
        "Strip(5).B2",
        "Strip[5].B2",
        "Strip(6).B2",
        "Strip(7).B2",
        "Recorder.B2"
    ) | ForEach-Object {
        $parameter = $_
        $setResult = [VmRouteTestRemote]::VBVMR_SetParameterFloat($parameter, 0)
        Start-Sleep -Milliseconds 200
        $value = [float] 0
        $getResult = [VmRouteTestRemote]::VBVMR_GetParameterFloat($parameter, [ref] $value)
        [PSCustomObject]@{
            Parameter = $parameter
            SetResult = $setResult
            GetResult = $getResult
            Value = $value
        }
    } | Format-Table -AutoSize
} finally {
    [VmRouteTestRemote]::VBVMR_Logout() | Out-Null
}
