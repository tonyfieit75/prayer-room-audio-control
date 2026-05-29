param(
    [string] $Path = ""
)

$ErrorActionPreference = "Stop"
. "$PSScriptRoot\prayer-room.config.ps1"

if (-not (Test-Path -LiteralPath $PrayerRoomConfig.VlcPath)) {
    throw "VLC was not found at $($PrayerRoomConfig.VlcPath)"
}

$musicTarget = $Path
if ([string]::IsNullOrWhiteSpace($musicTarget)) {
    $musicTarget = $PrayerRoomConfig.MusicFolder
}

$vlcArgs = @(
    "--aout=mmdevice",
    "--mmdevice-audio-device=$($PrayerRoomConfig.VlcMusicOutputDeviceId)",
    "--volume=220"
)

if (-not [string]::IsNullOrWhiteSpace($musicTarget)) {
    if (-not (Test-Path -LiteralPath $musicTarget)) {
        throw "Music path was not found: $musicTarget"
    }
    $vlcArgs += $musicTarget
}

Start-Process -FilePath $PrayerRoomConfig.VlcPath -ArgumentList $vlcArgs

Write-Host "Started VLC for Prayer Room music." -ForegroundColor Green
Write-Host "VLC output forced to: $($PrayerRoomConfig.VlcMusicOutputDeviceName)"
Write-Host "Voicemeeter strip to watch: 3 MUSIC -> ALL"
