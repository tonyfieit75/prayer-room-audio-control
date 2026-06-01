param(
    [string] $Folder = ""
)

$ErrorActionPreference = "Stop"
. "$PSScriptRoot\prayer-room.config.ps1"

if ([string]::IsNullOrWhiteSpace($Folder)) {
    $Folder = $PrayerRoomConfig.WeekendMeditationFolder
}

$resolvedFolder = Resolve-Path -LiteralPath $Folder -ErrorAction SilentlyContinue
if (-not $resolvedFolder) {
    throw "Weekend meditation folder was not found: $Folder"
}

$mediaExtensions = @(".mp3", ".wav", ".m4a", ".flac", ".aac", ".wma")
$tracks = Get-ChildItem -LiteralPath $resolvedFolder.Path -File |
    Where-Object { $mediaExtensions -contains $_.Extension.ToLowerInvariant() } |
    Sort-Object Name

if ($tracks.Count -eq 0) {
    throw "No audio tracks found in $($resolvedFolder.Path). Add files named like 01-opening.mp3, 02-meditation.mp3, 03-transition.mp3, 04-prayer-close.mp3."
}

$playlistPath = Join-Path $env:TEMP "prayer-room-weekend-meditation.m3u8"
$playlist = @("#EXTM3U")
foreach ($track in $tracks) {
    $playlist += "#EXTINF:-1,$($track.BaseName)"
    $playlist += $track.FullName
}

Set-Content -LiteralPath $playlistPath -Value $playlist -Encoding UTF8

Write-Host "Weekend Meditation playlist:" -ForegroundColor Cyan
$tracks | ForEach-Object { Write-Host "- $($_.Name)" }
Write-Host ""
Write-Host "Starting Weekend Meditation through CABLE-B / Voicemeeter strip 3..." -ForegroundColor Cyan

& "$PSScriptRoot\Start-MusicToWhatsApp.ps1" -Path $playlistPath
