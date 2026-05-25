$ErrorActionPreference = "Stop"

Write-Host "Installing Prayer Room OBS configuration..." -ForegroundColor Cyan
& "$PSScriptRoot\Install-OBS-PrayerRoom.ps1"

Write-Host ""
Write-Host "Applying Voicemeeter Prayer Room routing..." -ForegroundColor Cyan
& "$PSScriptRoot\Apply-Voicemeeter-PrayerRoom.ps1"

Write-Host ""
Write-Host "Done. Open OBS with the Prayer Room profile and verify meters before a live call." -ForegroundColor Green

