$ErrorActionPreference = "Stop"

$dllPath = "C:\Program Files (x86)\VB\Voicemeeter\VoicemeeterRemote64.dll"

$signature = @"
using System;
using System.Runtime.InteropServices;

public static class VmB3TestRemote {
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
[VmB3TestRemote]::VBVMR_Login() | Out-Null

try {
    @(
        "Strip(0).B1",
        "Strip(0).B2",
        "Strip(0).B3",
        "Strip[0].B1",
        "Strip[0].B2",
        "Strip[0].B3",
        "Strip(1).B3",
        "Strip(2).B3",
        "Recorder.B3"
    ) | ForEach-Object {
        $parameter = $_
        $setResult = [VmB3TestRemote]::VBVMR_SetParameterFloat($parameter, 1)
        Start-Sleep -Milliseconds 250
        $value = [float] 0
        $getResult = [VmB3TestRemote]::VBVMR_GetParameterFloat($parameter, [ref] $value)
        [PSCustomObject]@{
            Parameter = $parameter
            SetResult = $setResult
            GetResult = $getResult
            Value = $value
        }
    } | Format-Table -AutoSize
} finally {
    [VmB3TestRemote]::VBVMR_Logout() | Out-Null
}
