$ErrorActionPreference = "Stop"
. "$PSScriptRoot\prayer-room.config.ps1"

Write-Host "Preparing WhatsApp call audio routing..." -ForegroundColor Cyan
& "$PSScriptRoot\Apply-Voicemeeter-PrayerRoom.ps1"
& "$PSScriptRoot\Set-PrayerRoomMode.ps1" -Mode MicLive
& "$PSScriptRoot\Set-PrayerRoomMode.ps1" -Mode CallerLive
& "$PSScriptRoot\Set-PrayerRoomWindowsAudioDefaults.ps1"

Write-Host ""
Write-Host "Important: if the WhatsApp call window mic button is muted, callers will still hear silence." -ForegroundColor Yellow
Write-Host "Before speaking live, make sure the WhatsApp in-call microphone icon is unmuted." -ForegroundColor Yellow
Write-Host ""

$groupUrl = $PrayerRoomConfig.WhatsAppGroupUrl
if ([string]::IsNullOrWhiteSpace($groupUrl)) {
    throw "WhatsAppGroupUrl is not configured in prayer-room.config.ps1."
}

$inviteCode = ""
if ($groupUrl -match "chat\.whatsapp\.com/([^/?#]+)") {
    $inviteCode = $Matches[1]
}

if (-not [string]::IsNullOrWhiteSpace($PrayerRoomConfig.WhatsAppAppUserModelId)) {
    Start-Process "shell:AppsFolder\$($PrayerRoomConfig.WhatsAppAppUserModelId)"
    Start-Sleep -Seconds 2
}

if (-not [string]::IsNullOrWhiteSpace($inviteCode)) {
    Start-Process "whatsapp://chat?code=$inviteCode"
    Write-Host "Opened WhatsApp client with group invite code." -ForegroundColor Green
} else {
    Start-Process "whatsapp://send?text=$([uri]::EscapeDataString($groupUrl))"
    Write-Host "Opened WhatsApp client with group link text." -ForegroundColor Yellow
}
