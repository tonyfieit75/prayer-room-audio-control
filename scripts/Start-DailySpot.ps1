param(
    [ValidateSet("Today", "Lundi", "Mardi", "Mercredi", "Jeudi", "Vendredi", "Monday", "Tuesday", "Wednesday", "Thursday", "Friday", "IEP")]
    [string] $Day = "Today",

    [string] $SpotFolder = "",
    [string] $WorshipPath = "",
    [int] $RepeatEveryMinutes = 0,
    [int] $SpotSeconds = 0,
    [int] $SpotStartDelayMilliseconds = 0,
    [int] $MusicVlcVolume = 0,
    [int] $SpotVlcVolume = 0,

    [switch] $PreviewOnly
)

$ErrorActionPreference = "Stop"
. "$PSScriptRoot\prayer-room.config.ps1"

if ([string]::IsNullOrWhiteSpace($WorshipPath)) {
    $WorshipPath = $PrayerRoomConfig.MusicFolder
}
if ([string]::IsNullOrWhiteSpace($SpotFolder)) {
    if ($PrayerRoomConfig.ContainsKey("DailySpotFolder") -and -not [string]::IsNullOrWhiteSpace($PrayerRoomConfig.DailySpotFolder)) {
        $SpotFolder = $PrayerRoomConfig.DailySpotFolder
    } else {
        $SpotFolder = "$env:USERPROFILE\Music\spots\daily"
    }
}
if (-not $PSBoundParameters.ContainsKey("RepeatEveryMinutes") -and $PrayerRoomConfig.ContainsKey("DailySpotRepeatMinutes")) {
    $RepeatEveryMinutes = [int] $PrayerRoomConfig.DailySpotRepeatMinutes
}
if (-not $PSBoundParameters.ContainsKey("RepeatEveryMinutes") -and $RepeatEveryMinutes -le 0) {
    $RepeatEveryMinutes = 4
}
if ($SpotSeconds -le 0 -and $PrayerRoomConfig.ContainsKey("DailySpotSeconds")) {
    $SpotSeconds = [int] $PrayerRoomConfig.DailySpotSeconds
}
if ($SpotSeconds -le 0) {
    $SpotSeconds = 32
}
if (-not $PSBoundParameters.ContainsKey("SpotStartDelayMilliseconds") -and $PrayerRoomConfig.ContainsKey("DailySpotStartDelayMilliseconds")) {
    $SpotStartDelayMilliseconds = [int] $PrayerRoomConfig.DailySpotStartDelayMilliseconds
}
if ($SpotStartDelayMilliseconds -lt 0) {
    $SpotStartDelayMilliseconds = 0
}
if ($MusicVlcVolume -le 0 -and $PrayerRoomConfig.ContainsKey("DailySpotMusicVlcVolume")) {
    $MusicVlcVolume = [int] $PrayerRoomConfig.DailySpotMusicVlcVolume
}
if ($MusicVlcVolume -le 0) {
    $MusicVlcVolume = 150
}
if ($SpotVlcVolume -le 0 -and $PrayerRoomConfig.ContainsKey("DailySpotSpotVlcVolume")) {
    $SpotVlcVolume = [int] $PrayerRoomConfig.DailySpotSpotVlcVolume
}
if ($SpotVlcVolume -le 0) {
    $SpotVlcVolume = 200
}

$runtimeFolder = Join-Path $env:TEMP "PrayerRoomAudioControl\daily-spot-runtime"
$stopPath = Join-Path $runtimeFolder "stop.flag"

$dayMap = @{
    Monday = @{ French = "Lundi"; English = "Monday" }
    Tuesday = @{ French = "Mardi"; English = "Tuesday" }
    Wednesday = @{ French = "Mercredi"; English = "Wednesday" }
    Thursday = @{ French = "Jeudi"; English = "Thursday" }
    Friday = @{ French = "Vendredi"; English = "Friday" }
    IEP = @{ French = "IEP"; English = "IEP"; Aliases = @("IEP", "Ali-impossible-possble_v3") }
}

function Get-RequestedDay {
    param([string] $Requested)

    if ($Requested -eq "Today") {
        $today = (Get-Date).DayOfWeek.ToString()
        if (-not $dayMap.ContainsKey($today)) {
            throw "No daily spot is configured for $today. Use Lundi through Vendredi."
        }

        return $today
    }

    foreach ($key in $dayMap.Keys) {
        $info = $dayMap[$key]
        if ($Requested -eq $key -or $Requested -eq $info.French) {
            return $key
        }
    }

    throw "Unsupported day: $Requested"
}

function Find-SpotFile {
    param(
        [string] $Folder,
        [string[]] $Aliases
    )

    $resolvedFolder = Resolve-Path -LiteralPath $Folder -ErrorAction SilentlyContinue
    if (-not $resolvedFolder) {
        throw "Daily spot folder was not found: $Folder"
    }

    $mediaExtensions = @(".mp3", ".wav", ".m4a", ".flac", ".aac", ".wma")
    $aliasPattern = ($Aliases | ForEach-Object { [regex]::Escape($_) }) -join "|"

    $matches = Get-ChildItem -LiteralPath $resolvedFolder.Path -File |
        Where-Object { $mediaExtensions -contains $_.Extension.ToLowerInvariant() } |
        Where-Object { $_.BaseName -match "(?i)(^|[-_\s])($aliasPattern)($|[-_\s])" } |
        Sort-Object LastWriteTime -Descending

    if ($matches.Count -eq 0) {
        throw "No spot file found in $($resolvedFolder.Path) for: $($Aliases -join ', ')"
    }

    return $matches[0]
}

function Test-StopRequested {
    return (Test-Path -LiteralPath $stopPath)
}

function Wait-Interruptible {
    param([int] $Seconds)

    $deadline = (Get-Date).AddSeconds($Seconds)
    while ((Get-Date) -lt $deadline) {
        if (Test-StopRequested) {
            return $false
        }
        Start-Sleep -Seconds 1
    }

    return $true
}

function Wait-InterruptibleMilliseconds {
    param([int] $Milliseconds)

    if ($Milliseconds -le 0) {
        return (-not (Test-StopRequested))
    }

    $deadline = (Get-Date).AddMilliseconds($Milliseconds)
    while ((Get-Date) -lt $deadline) {
        if (Test-StopRequested) {
            return $false
        }

        $remaining = [int] [Math]::Ceiling(($deadline - (Get-Date)).TotalMilliseconds)
        Start-Sleep -Milliseconds ([Math]::Min(100, [Math]::Max(1, $remaining)))
    }

    return $true
}

function Start-VlcAudio {
    param(
        [string] $AudioPath,
        [int] $Volume,
        [switch] $PlayAndExit
    )

    $args = @(
        "--aout=mmdevice",
        "--mmdevice-audio-device=$($PrayerRoomConfig.VlcMusicOutputDeviceId)",
        "--volume=$Volume",
        "--no-one-instance",
        "--no-playlist-enqueue",
        "--qt-start-minimized",
        "--no-video"
    )

    if ($PlayAndExit) {
        $args += "--play-and-exit"
    }

    $args += ('"{0}"' -f ($AudioPath -replace '"', '\"'))
    return Start-Process -FilePath $PrayerRoomConfig.VlcPath -ArgumentList ($args -join " ") -PassThru -WindowStyle Minimized
}

function Play-SpotOnce {
    param(
        [string] $SpotPath,
        [int] $Seconds,
        [int] $Volume
    )

    if (Test-StopRequested) {
        return
    }

    Write-Host "Starting original spot file in second VLC instance: $SpotPath" -ForegroundColor Cyan
    $spotProcess = Start-VlcAudio -AudioPath $SpotPath -Volume $Volume -PlayAndExit
    $deadline = (Get-Date).AddSeconds($Seconds)

    while ((Get-Date) -lt $deadline) {
        if (Test-StopRequested) {
            break
        }

        $stillRunning = Get-Process -Id $spotProcess.Id -ErrorAction SilentlyContinue
        if (-not $stillRunning) {
            return
        }

        Start-Sleep -Milliseconds 500
    }

    $stillRunning = Get-Process -Id $spotProcess.Id -ErrorAction SilentlyContinue
    if ($stillRunning) {
        $stillRunning | Stop-Process -Force
    }

    Write-Host "Spot VLC stopped." -ForegroundColor Yellow
}

$selectedDay = Get-RequestedDay -Requested $Day
$dayInfo = $dayMap[$selectedDay]
if ($dayInfo.ContainsKey("Aliases")) {
    $spotAliases = [string[]] $dayInfo.Aliases
} else {
    $spotAliases = @($dayInfo.French, $dayInfo.English)
}
$spotFile = Find-SpotFile -Folder $SpotFolder -Aliases $spotAliases

if (-not (Test-Path -LiteralPath $WorshipPath)) {
    throw "Worship music was not found: $WorshipPath"
}

Write-Host "Starting two-VLC daily spot flow for $($dayInfo.French) / $($dayInfo.English)..." -ForegroundColor Cyan
Write-Host "Background music: $WorshipPath"
Write-Host "Original spot file: $($spotFile.FullName)"
Write-Host "Background VLC volume: $MusicVlcVolume"
Write-Host "Spot VLC volume: $SpotVlcVolume"
Write-Host "Spot length limit: $SpotSeconds seconds"
Write-Host "Spot start delay: $SpotStartDelayMilliseconds ms"
Write-Host "Repeat: $RepeatEveryMinutes minutes after each spot stops"

if ($PreviewOnly) {
    Write-Host "Preview only. Nothing was played." -ForegroundColor Yellow
    return
}

New-Item -ItemType Directory -Force -Path $runtimeFolder | Out-Null
Remove-Item -LiteralPath $stopPath -Force -ErrorAction SilentlyContinue

& "$PSScriptRoot\Set-PrayerRoomMode.ps1" -Mode MusicOn
Get-Process -Name "vlc" -ErrorAction SilentlyContinue | Stop-Process -Force

Write-Host "Starting background music first in VLC instance 1..." -ForegroundColor Cyan
$backgroundProcess = Start-VlcAudio -AudioPath $WorshipPath -Volume $MusicVlcVolume

if (-not (Wait-InterruptibleMilliseconds -Milliseconds $SpotStartDelayMilliseconds)) {
    return
}

try {
    while (-not (Test-StopRequested)) {
        Play-SpotOnce -SpotPath $spotFile.FullName -Seconds $SpotSeconds -Volume $SpotVlcVolume

        if (Test-StopRequested) {
            break
        }
        if ($RepeatEveryMinutes -le 0) {
            break
        }

        Write-Host "Waiting $RepeatEveryMinutes minutes before the next spot..."
        [void](Wait-Interruptible -Seconds ($RepeatEveryMinutes * 60))
    }
} finally {
    $stillRunning = Get-Process -Id $backgroundProcess.Id -ErrorAction SilentlyContinue
    if ($stillRunning) {
        $stillRunning | Stop-Process -Force
    }
    Remove-Item -LiteralPath $stopPath -Force -ErrorAction SilentlyContinue
}

Write-Host "Daily spot flow stopped." -ForegroundColor Green
