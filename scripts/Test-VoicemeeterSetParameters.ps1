$ErrorActionPreference = "Stop"

$dllPath = "C:\Program Files (x86)\VB\Voicemeeter\VoicemeeterRemote64.dll"

$signature = @"
using System;
using System.Runtime.InteropServices;

public static class VmSetParametersTestRemote {
    [DllImport(@"$dllPath", CallingConvention = CallingConvention.StdCall)]
    public static extern int VBVMR_Login();

    [DllImport(@"$dllPath", CallingConvention = CallingConvention.StdCall)]
    public static extern int VBVMR_Logout();

    [DllImport(@"$dllPath", CallingConvention = CallingConvention.StdCall, CharSet = CharSet.Ansi)]
    public static extern int VBVMR_SetParameters(string script);

    [DllImport(@"$dllPath", CallingConvention = CallingConvention.StdCall, CharSet = CharSet.Ansi)]
    public static extern int VBVMR_GetParameterFloat(string paramName, out float value);
}
"@

Add-Type -TypeDefinition $signature
[VmSetParametersTestRemote]::VBVMR_Login() | Out-Null

try {
    @(
        "Strip(5).B2=0;",
        "Strip(5).B2=0.0;",
        "Strip(5).B2=false;",
        "Strip(5).B2=False;",
        "Strip(5).B2=OFF;",
        "Strip(5).B2=off;",
        "Strip(5).B2=-1;"
    ) | ForEach-Object {
        $script = $_
        $setResult = [VmSetParametersTestRemote]::VBVMR_SetParameters($script)
        Start-Sleep -Milliseconds 300
        $value = [float] 0
        $getResult = [VmSetParametersTestRemote]::VBVMR_GetParameterFloat("Strip(5).B2", [ref] $value)
        [PSCustomObject]@{
            Script = $script
            SetResult = $setResult
            GetResult = $getResult
            Value = $value
        }
    } | Format-Table -AutoSize
} finally {
    [VmSetParametersTestRemote]::VBVMR_Logout() | Out-Null
}
