$ErrorActionPreference = "Stop"
. "$PSScriptRoot\prayer-room.config.ps1"

function Start-IfExists {
    param(
        [string] $Name,
        [string] $Path,
        [string] $WorkingDirectory = "",
        [string[]] $ArgumentList = @()
    )

    if ([string]::IsNullOrWhiteSpace($Path) -or -not (Test-Path -LiteralPath $Path)) {
        Write-Warning "$Name was not found at: $Path"
        return $false
    }

    $startParams = @{
        FilePath = $Path
    }

    if (-not [string]::IsNullOrWhiteSpace($WorkingDirectory)) {
        $startParams.WorkingDirectory = $WorkingDirectory
    }

    if ($ArgumentList.Count -gt 0) {
        $startParams.ArgumentList = $ArgumentList
    }

    Start-Process @startParams
    Write-Host "Started $Name"
    return $true
}

function Quote-ArgumentValue {
    param([string] $Value)

    '"' + ($Value -replace '"', '\"') + '"'
}

Write-Host "Starting Prayer Room Audio Control..." -ForegroundColor Cyan

Write-Host "Closing stale OBS/WhatsApp processes for a clean start..." -ForegroundColor Cyan
Get-Process -Name "obs64","WhatsApp.Root","WhatsApp" -ErrorAction SilentlyContinue | Stop-Process -Force
Start-Sleep -Seconds 2

$obsSentinelFolder = Join-Path $env:APPDATA "obs-studio\.sentinel"
if (Test-Path -LiteralPath $obsSentinelFolder) {
    Get-ChildItem -LiteralPath $obsSentinelFolder -File -ErrorAction SilentlyContinue |
        Remove-Item -Force -ErrorAction SilentlyContinue
    Write-Host "Cleared stale OBS safe-mode sentinel files." -ForegroundColor Cyan
}

Start-IfExists "Voicemeeter Potato" $PrayerRoomConfig.VoicemeeterPath | Out-Null
Start-Sleep -Seconds 4

Write-Host "Applying saved Prayer Room Voicemeeter routing..." -ForegroundColor Cyan
& "$PSScriptRoot\Apply-Voicemeeter-PrayerRoom.ps1"
Start-Sleep -Seconds 1

Write-Host "Applying Windows WhatsApp communication audio defaults..." -ForegroundColor Cyan
& "$PSScriptRoot\Set-PrayerRoomWindowsAudioDefaults.ps1"
Start-Sleep -Seconds 1

Write-Host "Enabling OBS WebSocket for Stream Deck recording buttons..." -ForegroundColor Cyan
& "$PSScriptRoot\Enable-ObsWebSocket.ps1"
Start-Sleep -Seconds 1

$obsArgs = @()

$obsArgs += "--disable-shutdown-check"

if (-not [string]::IsNullOrWhiteSpace($PrayerRoomConfig.ObsProfile)) {
    $obsArgs += "--profile"
    $obsArgs += Quote-ArgumentValue $PrayerRoomConfig.ObsProfile
}

if (-not [string]::IsNullOrWhiteSpace($PrayerRoomConfig.ObsCollection)) {
    $obsArgs += "--collection"
    $obsArgs += Quote-ArgumentValue $PrayerRoomConfig.ObsCollection
}

if (-not [string]::IsNullOrWhiteSpace($PrayerRoomConfig.ObsScene)) {
    $obsArgs += "--scene"
    $obsArgs += Quote-ArgumentValue $PrayerRoomConfig.ObsScene
}

if ($PrayerRoomConfig.StartRecording) {
    $obsArgs += "--startrecording"
}

Start-IfExists "OBS Studio" $PrayerRoomConfig.ObsPath $PrayerRoomConfig.ObsWorkingDir $obsArgs | Out-Null
Start-Sleep -Seconds 3

if (Test-Path -LiteralPath $PrayerRoomConfig.WhatsAppDesktopPath) {
    Start-IfExists "WhatsApp Desktop" $PrayerRoomConfig.WhatsAppDesktopPath | Out-Null
} elseif (-not [string]::IsNullOrWhiteSpace($PrayerRoomConfig.WhatsAppAppUserModelId)) {
    Start-Process "shell:AppsFolder\$($PrayerRoomConfig.WhatsAppAppUserModelId)"
    Write-Host "Opened WhatsApp Microsoft Store app"
} else {
    Start-Process $PrayerRoomConfig.WhatsAppWebUrl
    Write-Host "Opened WhatsApp Web"
}

if (-not [string]::IsNullOrWhiteSpace($PrayerRoomConfig.IntroAudioPath)) {
    if (Test-Path -LiteralPath $PrayerRoomConfig.IntroAudioPath) {
        Start-Process -FilePath $PrayerRoomConfig.IntroAudioPath
        Write-Host "Opened intro audio path"
    } else {
        Write-Warning "IntroAudioPath was configured but not found: $($PrayerRoomConfig.IntroAudioPath)"
    }
}

Write-Host ""
Write-Host "Manual live-safety check:" -ForegroundColor Yellow
Write-Host "- In Voicemeeter, confirm WhatsApp callers are routed to A1 and B1 only."
Write-Host "- Confirm WhatsApp callers are NOT routed to B2."
Write-Host "- Keep SM58 to A1 off or very low."
Write-Host "- Start with the Fosi amplifier low, then raise slowly."
& "$PSScriptRoot\Show-PrayerRoomLegend.ps1"
