$ErrorActionPreference = "Stop"

$dllPath = "C:\Program Files (x86)\VB\Voicemeeter\VoicemeeterRemote64.dll"

$signature = @"
using System;
using System.Runtime.InteropServices;

public static class VmParamTestRemote {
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

$parameters = @(
    "Strip(0).Mono",
    "Strip(0).mono",
    "Strip[0].Mono",
    "Strip[0].mono",
    "Strip(0).MC",
    "Strip(0).mc"
)

$login = [VmParamTestRemote]::VBVMR_Login()
Write-Host "Login result: $login"

try {
    $parameters | ForEach-Object {
        $parameter = $_
        $setResult = [VmParamTestRemote]::VBVMR_SetParameterFloat($parameter, 1)
        Start-Sleep -Milliseconds 100
        $value = [float] 0
        $getResult = [VmParamTestRemote]::VBVMR_GetParameterFloat($parameter, [ref] $value)
        [PSCustomObject]@{
            Parameter = $parameter
            SetResult = $setResult
            GetResult = $getResult
            Value = $value
        }
    } | Format-Table -AutoSize
} finally {
    [VmParamTestRemote]::VBVMR_Logout() | Out-Null
}
