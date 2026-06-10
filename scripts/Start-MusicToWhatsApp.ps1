param(
    [string] $Path = "",
    [int] $Track = 0,
    [switch] $StopExisting,
    [switch] $NoRecoverAfterExit
)

$ErrorActionPreference = "Stop"
. "$PSScriptRoot\prayer-room.config.ps1"

if (-not (Test-Path -LiteralPath $PrayerRoomConfig.VlcPath)) {
    throw "VLC was not found at $($PrayerRoomConfig.VlcPath)"
}

$musicTarget = $Path
if ($Track -gt 0) {
    $trackIndex = $Track - 1
    if (-not $PrayerRoomConfig.MusicTracks -or $trackIndex -lt 0 -or $trackIndex -ge $PrayerRoomConfig.MusicTracks.Count) {
        throw "Music track $Track is not configured in prayer-room.config.ps1."
    }
    $musicTarget = $PrayerRoomConfig.MusicTracks[$trackIndex].Path
}
if ([string]::IsNullOrWhiteSpace($musicTarget)) {
    $musicTarget = $PrayerRoomConfig.MusicFolder
}

if ($StopExisting) {
    Get-Process -Name "vlc" -ErrorAction SilentlyContinue | Stop-Process -Force
    Start-Sleep -Milliseconds 500
}

$vlcArgs = @(
    "--aout=mmdevice",
    "--mmdevice-audio-device=$($PrayerRoomConfig.VlcMusicOutputDeviceId)",
    "--volume=220",
    "--play-and-exit"
)

if (-not [string]::IsNullOrWhiteSpace($musicTarget)) {
    if (-not (Test-Path -LiteralPath $musicTarget)) {
        throw "Music path was not found: $musicTarget"
    }
    $vlcArgs += ('"{0}"' -f ($musicTarget -replace '"', '\"'))
}

$vlc = Start-Process -FilePath $PrayerRoomConfig.VlcPath -ArgumentList ($vlcArgs -join " ") -PassThru

Write-Host "Started VLC for Prayer Room music." -ForegroundColor Green
Write-Host "VLC output forced to: $($PrayerRoomConfig.VlcMusicOutputDeviceName)"
Write-Host "Voicemeeter strip to watch: 3 MUSIC -> ALL"

if (-not $NoRecoverAfterExit) {
    Write-Host "When VLC exits, Prayer Room routing will be restored automatically."
    Wait-Process -Id $vlc.Id
    Start-Sleep -Seconds 1
    Write-Host "VLC ended. Restoring Prayer Room routing..." -ForegroundColor Cyan
    & "$PSScriptRoot\Apply-Voicemeeter-PrayerRoom.ps1"
    & "$PSScriptRoot\Set-PrayerRoomWindowsAudioDefaults.ps1"
}
