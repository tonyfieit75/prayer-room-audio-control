$ErrorActionPreference = "Stop"

$scripts = @(
    "Install-OBS-PrayerRoom.ps1",
    "Apply-Voicemeeter-PrayerRoom.ps1",
    "Install-PrayerRoom-Automation.ps1",
    "Start-PrayerRoom.ps1",
    "Check-PrayerRoom.ps1",
    "Stop-PrayerRoom.ps1"
)

foreach ($script in $scripts) {
    $path = Join-Path $PSScriptRoot $script
    $tokens = $null
    $errors = $null
    [System.Management.Automation.Language.Parser]::ParseFile($path, [ref] $tokens, [ref] $errors) | Out-Null
    if ($errors) {
        Write-Host "Syntax errors in $script" -ForegroundColor Red
        $errors | Format-List *
        exit 1
    }
}

Write-Host "All Prayer Room scripts parsed successfully."
