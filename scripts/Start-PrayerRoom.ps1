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

Write-Host "Starting Prayer Room Audio Control..." -ForegroundColor Cyan

Start-IfExists "Voicemeeter Potato" $PrayerRoomConfig.VoicemeeterPath | Out-Null
Start-Sleep -Seconds 4

$obsArgs = @()

if (-not [string]::IsNullOrWhiteSpace($PrayerRoomConfig.ObsProfile)) {
    $obsArgs += "--profile"
    $obsArgs += $PrayerRoomConfig.ObsProfile
}

if (-not [string]::IsNullOrWhiteSpace($PrayerRoomConfig.ObsCollection)) {
    $obsArgs += "--collection"
    $obsArgs += $PrayerRoomConfig.ObsCollection
}

if (-not [string]::IsNullOrWhiteSpace($PrayerRoomConfig.ObsScene)) {
    $obsArgs += "--scene"
    $obsArgs += $PrayerRoomConfig.ObsScene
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
