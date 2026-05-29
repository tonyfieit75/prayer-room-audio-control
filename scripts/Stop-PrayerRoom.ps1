$ErrorActionPreference = "Stop"

Write-Host "Stopping Prayer Room session helpers..." -ForegroundColor Cyan

$processNames = @(
    "obs64",
    "WhatsApp.Root",
    "WhatsApp"
)

foreach ($name in $processNames) {
    $processes = Get-Process -Name $name -ErrorAction SilentlyContinue
    foreach ($process in $processes) {
        Write-Host "Closing $($process.ProcessName)..."
        $process.CloseMainWindow() | Out-Null
        Start-Sleep -Seconds 2
        if (-not $process.HasExited) {
            Write-Warning "$($process.ProcessName) is still running. Forcing it closed."
            $process | Stop-Process -Force
        }
    }
}

Write-Host ""
Write-Host "Voicemeeter was left open intentionally so the audio engine stays under your control."
Write-Host "Mute the mic in Voicemeeter and turn down the Fosi amplifier before powering down."

