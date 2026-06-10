$ErrorActionPreference = "Stop"

$dllPath = "C:\Program Files (x86)\VB\Voicemeeter\VoicemeeterRemote64.dll"

$signature = @"
using System;
using System.Runtime.InteropServices;

public static class VmDebugRemote {
    [DllImport(@"$dllPath", CallingConvention = CallingConvention.StdCall)]
    public static extern int VBVMR_Login();

    [DllImport(@"$dllPath", CallingConvention = CallingConvention.StdCall)]
    public static extern int VBVMR_Logout();

    [DllImport(@"$dllPath", CallingConvention = CallingConvention.StdCall)]
    public static extern int VBVMR_IsParametersDirty();

    [DllImport(@"$dllPath", CallingConvention = CallingConvention.StdCall, CharSet = CharSet.Ansi)]
    public static extern int VBVMR_GetParameterFloat(string paramName, out float value);
}
"@

Add-Type -TypeDefinition $signature

$login = [VmDebugRemote]::VBVMR_Login()
Write-Host "Login result: $login"
if ($login -lt 0) {
    throw "Could not connect to Voicemeeter Remote API. Code: $login"
}

try {
    [VmDebugRemote]::VBVMR_IsParametersDirty() | Out-Null
    Start-Sleep -Milliseconds 250

    $parameters = @(
        "Strip(0).A1",
        "Strip(0).B1",
        "Strip(0).B2",
        "Strip(0).B3",
        "Strip(0).Mute",
        "Strip(0).Mono",
        "Strip(0).Gain",
        "Strip(1).A1",
        "Strip(1).B1",
        "Strip(1).B2",
        "Strip(1).B3",
        "Strip(1).Mute",
        "Strip(2).A1",
        "Strip(2).B1",
        "Strip(2).B2",
        "Strip(2).B3",
        "Strip(2).Mute",
        "Strip(2).Gain",
        "Strip(5).A1",
        "Strip(5).B1",
        "Strip(5).B2",
        "Strip(5).B3",
        "Strip(6).A1",
        "Strip(6).B1",
        "Strip(6).B2",
        "Strip(6).B3",
        "Recorder.A1",
        "Recorder.B1",
        "Recorder.B2",
        "Recorder.B3",
        "Bus(0).Mute",
        "Bus(5).Mute",
        "Bus(6).Mute",
        "Bus[0].Gain"
    )

    $parameters | ForEach-Object {
        $parameter = $_
        $value = [float] 0
        $result = [VmDebugRemote]::VBVMR_GetParameterFloat($parameter, [ref] $value)
        [PSCustomObject]@{
            Parameter = $parameter
            Result = $result
            Value = $value
        }
    } | Format-Table -AutoSize
} finally {
    [VmDebugRemote]::VBVMR_Logout() | Out-Null
}
