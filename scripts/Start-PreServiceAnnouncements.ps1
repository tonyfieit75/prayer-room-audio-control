param(
    [string] $ServiceTime = "20:00",
    [switch] $TestNow
)

$ErrorActionPreference = "Stop"
. "$PSScriptRoot\prayer-room.config.ps1"

$announcementFolder = $PrayerRoomConfig.AnnouncementFolder
if (-not (Test-Path -LiteralPath $announcementFolder)) {
    & "$PSScriptRoot\New-PrayerRoomAnnouncements.ps1"
}

function Get-PreferredAnnouncementFile {
    param(
        [string[]] $Candidates
    )

    foreach ($candidate in $Candidates) {
        $path = Join-Path $announcementFolder $candidate
        if (Test-Path -LiteralPath $path) {
            return $candidate
        }
    }

    return $Candidates[0]
}

$schedule = @(
    @{ MinutesBefore = 30; File = "service-starts-in-30-minutes.wav"; WaitSeconds = 8 },
    @{ MinutesBefore = 20; File = "service-starts-in-20-minutes.wav"; WaitSeconds = 8 },
    @{
        MinutesBefore = 10
        File = Get-PreferredAnnouncementFile @(
            "pre-service-welcome-elevenlabs.mp3",
            "pre-service-welcome-elevenlabs.wav",
            "service-starts-in-10-minutes.wav"
        )
        WaitSeconds = 0
    },
    @{ MinutesBefore = 0; File = "service-starts-now.wav"; WaitSeconds = 8 }
)

if ($TestNow) {
    foreach ($item in $schedule) {
        $path = Join-Path $announcementFolder $item.File
        & "$PSScriptRoot\Play-PrayerRoomAnnouncement.ps1" -Path $path -WaitSeconds $item.WaitSeconds
        Start-Sleep -Seconds 2
    }
    return
}

$today = Get-Date
$parts = $ServiceTime.Split(":")
if ($parts.Count -ne 2) {
    throw "ServiceTime must be in HH:mm format, for example 20:00."
}

$serviceStart = Get-Date -Year $today.Year -Month $today.Month -Day $today.Day -Hour ([int] $parts[0]) -Minute ([int] $parts[1]) -Second 0
if ($serviceStart -lt $today.AddMinutes(-1)) {
    $serviceStart = $serviceStart.AddDays(1)
}

Write-Host "Pre-service announcements scheduled for service start: $serviceStart"

foreach ($item in $schedule) {
    $playAt = $serviceStart.AddMinutes(-1 * $item.MinutesBefore)
    $now = Get-Date
    if ($playAt -lt $now) {
        Write-Host "Skipping past announcement: $($item.File)"
        continue
    }

    $wait = [int] [math]::Ceiling(($playAt - $now).TotalSeconds)
    Write-Host "Waiting until $playAt for $($item.File)"
    Start-Sleep -Seconds $wait
    $path = Join-Path $announcementFolder $item.File
    & "$PSScriptRoot\Play-PrayerRoomAnnouncement.ps1" -Path $path -WaitSeconds $item.WaitSeconds
}
