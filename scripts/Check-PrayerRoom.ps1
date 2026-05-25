$ErrorActionPreference = "Stop"
. "$PSScriptRoot\prayer-room.config.ps1"

function Test-ConfiguredPath {
    param(
        [string] $Name,
        [string] $Path
    )

    if ([string]::IsNullOrWhiteSpace($Path)) {
        [PSCustomObject]@{ Name = $Name; Status = "Not configured"; Path = $Path }
        return
    }

    if (Test-Path -LiteralPath $Path) {
        [PSCustomObject]@{ Name = $Name; Status = "Found"; Path = $Path }
    } else {
        [PSCustomObject]@{ Name = $Name; Status = "Missing"; Path = $Path }
    }
}

$results = @(
    Test-ConfiguredPath "Voicemeeter Potato" $PrayerRoomConfig.VoicemeeterPath
    Test-ConfiguredPath "OBS Studio" $PrayerRoomConfig.ObsPath
    Test-ConfiguredPath "WhatsApp Desktop" $PrayerRoomConfig.WhatsAppDesktopPath
)

$results | Format-Table -AutoSize

if (-not [string]::IsNullOrWhiteSpace($PrayerRoomConfig.WhatsAppAppUserModelId)) {
    Write-Host "WhatsApp Store app configured as: $($PrayerRoomConfig.WhatsAppAppUserModelId)"
}

Write-Host ""
Write-Host "Safety check before live use:" -ForegroundColor Cyan
Write-Host "1. In Voicemeeter, WhatsApp callers must NOT be routed to B2."
Write-Host "2. SM58 should be off or very low in A1 room speakers."
Write-Host "3. OBS should record B1 only, not uncontrolled Desktop Audio."
Write-Host "4. Test with one remote caller before the meeting."
