param(
    [int] $MicTestSeconds = 8
)

$ErrorActionPreference = "Stop"
. "$PSScriptRoot\prayer-room.config.ps1"

$projectRoot = Split-Path -Parent $PSScriptRoot
$reportDir = Join-Path $projectRoot "reports"
New-Item -ItemType Directory -Force -Path $reportDir | Out-Null
$reportPath = Join-Path $reportDir ("service-test-{0}.txt" -f (Get-Date -Format "yyyyMMdd-HHmmss"))

$ffmpeg = "C:\ffmpeg\bin\ffmpeg.exe"
if (-not (Test-Path -LiteralPath $ffmpeg)) {
    $ffmpegCommand = Get-Command ffmpeg -ErrorAction SilentlyContinue
    if ($ffmpegCommand) {
        $ffmpeg = $ffmpegCommand.Source
    }
}

$lines = New-Object System.Collections.Generic.List[string]
$failures = 0
$warnings = 0

function Add-Line {
    param([string] $Text)
    $lines.Add($Text) | Out-Null
    Write-Host $Text
}

function Add-Result {
    param(
        [string] $Status,
        [string] $Name,
        [string] $Message = ""
    )

    if ($Status -eq "FAIL") { $script:failures++ }
    if ($Status -eq "WARN") { $script:warnings++ }
    if ([string]::IsNullOrWhiteSpace($Message)) {
        Add-Line ("[{0}] {1}" -f $Status, $Name)
    } else {
        Add-Line ("[{0}] {1}: {2}" -f $Status, $Name, $Message)
    }
}

function Invoke-ReportStep {
    param(
        [string] $Name,
        [scriptblock] $Script
    )

    Add-Line ""
    Add-Line ("--- {0} ---" -f $Name)
    try {
        & $Script | ForEach-Object { Add-Line ("  {0}" -f $_) }
        Add-Result "PASS" $Name
    } catch {
        Add-Result "FAIL" $Name $_.Exception.Message
    }
}

Add-Line "Prayer Room End-to-End Service Test"
Add-Line ("Time: {0}" -f (Get-Date))
Add-Line "Use this before service, not while a live service is already running."
Add-Line ""

Invoke-ReportStep "Configured app paths" {
    foreach ($item in @(
        @{ Name = "Voicemeeter"; Path = $PrayerRoomConfig.VoicemeeterPath },
        @{ Name = "OBS"; Path = $PrayerRoomConfig.ObsPath },
        @{ Name = "REAPER"; Path = $PrayerRoomConfig.ReaperPath },
        @{ Name = "VLC"; Path = $PrayerRoomConfig.VlcPath }
    )) {
        if (-not (Test-Path -LiteralPath $item.Path)) {
            throw "$($item.Name) was not found at $($item.Path)"
        }
        "{0}: {1}" -f $item.Name, $item.Path
    }
}

Invoke-ReportStep "Required audio endpoints" {
    $endpointText = (Get-PnpDevice -Class AudioEndpoint -ErrorAction Stop | Select-Object -ExpandProperty FriendlyName) -join "`n"
    foreach ($name in @(
        $PrayerRoomConfig.WhatsAppSpeakerDeviceName,
        $PrayerRoomConfig.WhatsAppMicDeviceName,
        $PrayerRoomConfig.VlcMusicOutputDeviceName,
        "CABLE-A Output",
        "CABLE-B Output",
        "Voicemeeter Out B1",
        "Voicemeeter Out B3",
        "Focusrite USB Audio"
    )) {
        if ($endpointText -notlike "*$name*") {
            throw "Missing audio endpoint: $name"
        }
        "Found: $name"
    }
}

Invoke-ReportStep "Voicemeeter routing and labels" {
    & "$PSScriptRoot\Apply-Voicemeeter-PrayerRoom.ps1"
}

Invoke-ReportStep "Windows WhatsApp communication defaults" {
    & "$PSScriptRoot\Set-PrayerRoomWindowsAudioDefaults.ps1"
}

Invoke-ReportStep "Service live modes" {
    & "$PSScriptRoot\Set-PrayerRoomMode.ps1" -Mode MicLive
    & "$PSScriptRoot\Set-PrayerRoomMode.ps1" -Mode CallerLive
}

Invoke-ReportStep "OBS WebSocket status" {
    try {
        & "$PSScriptRoot\Invoke-ObsRecording.ps1" -Action Status
    } catch {
        "OBS status failed once, starting Prayer Room system and retrying..."
        & "$PSScriptRoot\Start-PrayerRoom.ps1"
        Start-Sleep -Seconds 6
        & "$PSScriptRoot\Invoke-ObsRecording.ps1" -Action Status
    }
}

Invoke-ReportStep "OBS start and stop control" {
    $status = (& "$PSScriptRoot\Invoke-ObsRecording.ps1" -Action Status 2>&1 | Out-String)
    $status.Trim()
    if ($status -match "recording|paused") {
        "OBS is already recording; did not disturb the current recording."
        return
    }

    & "$PSScriptRoot\Invoke-ObsRecording.ps1" -Action Start
    Start-Sleep -Seconds 3
    & "$PSScriptRoot\Invoke-ObsRecording.ps1" -Action Stop
}

Invoke-ReportStep "REAPER backup start, stop, and MP3 export" {
    $startTime = Get-Date
    & "$PSScriptRoot\Start-ReaperRecording.ps1"
    Start-Sleep -Seconds 5
    & "$PSScriptRoot\Stop-ReaperRecording.ps1"

    $mp3Folder = Join-Path $PrayerRoomConfig.ReaperBackupFolder "MP3"
    $newMp3 = Get-ChildItem -LiteralPath $mp3Folder -Filter "*.mp3" -File -ErrorAction SilentlyContinue |
        Where-Object { $_.LastWriteTime -ge $startTime.AddSeconds(-10) } |
        Sort-Object LastWriteTime -Descending |
        Select-Object -First 1
    if (-not $newMp3) {
        throw "REAPER did not create a new MP3 backup during the test."
    }
    "Created: $($newMp3.FullName)"
}

if ((Test-Path -LiteralPath $ffmpeg) -and $MicTestSeconds -gt 0) {
    Add-Line ""
    Add-Line "--- Live SM58 to WhatsApp-send test ---"
    Add-Line "When prompted, speak into the SM58 until the countdown finishes."
    Read-Host "Press Enter, then speak into the SM58 for $MicTestSeconds seconds"
    try {
        $testFolder = Join-Path $env:TEMP "PrayerRoomAudioControl"
        New-Item -ItemType Directory -Force -Path $testFolder | Out-Null
        $testWav = Join-Path $testFolder ("sm58-to-b2-test-{0}.wav" -f (Get-Date -Format "yyyyMMdd-HHmmss"))
        & $ffmpeg -hide_banner -y -f dshow -t $MicTestSeconds -i ("audio={0}" -f $PrayerRoomConfig.WhatsAppMicDeviceName) -ac 1 -ar 44100 $testWav 2>&1 | ForEach-Object { Add-Line ("  {0}" -f $_) }
        if ($LASTEXITCODE -ne 0) {
            throw "ffmpeg could not record from $($PrayerRoomConfig.WhatsAppMicDeviceName)."
        }

        $volumeText = (& $ffmpeg -hide_banner -i $testWav -af volumedetect -f null NUL 2>&1 | Out-String)
        Add-Line $volumeText
        if ($volumeText -match "max_volume:\s*(-?\d+(\.\d+)?) dB") {
            $maxVolume = [double] $Matches[1]
            if ($maxVolume -lt -45) {
                Add-Result "FAIL" "Live SM58 to WhatsApp-send test" ("too quiet, max volume {0} dB" -f $maxVolume)
            } else {
                Add-Result "PASS" "Live SM58 to WhatsApp-send test" ("signal detected, max volume {0} dB" -f $maxVolume)
            }
        } else {
            Add-Result "WARN" "Live SM58 to WhatsApp-send test" "could not read max volume from ffmpeg output"
        }
    } catch {
        Add-Result "FAIL" "Live SM58 to WhatsApp-send test" $_.Exception.Message
    }
} elseif ($MicTestSeconds -le 0) {
    Add-Result "WARN" "Live SM58 to WhatsApp-send test" "skipped because MicTestSeconds was set to 0"
} else {
    Add-Result "WARN" "Live SM58 to WhatsApp-send test" "ffmpeg was not found, so live signal capture was skipped"
}

Add-Line ""
Add-Line "--- WhatsApp manual check ---"
Add-Line "The script can repair Windows defaults and Voicemeeter routing."
Add-Line "It cannot unmute the microphone icon inside the WhatsApp call window."
Add-Line "Before speaking live, make sure the WhatsApp in-call mic icon is unmuted."

Add-Line ""
Add-Line ("Summary: {0} failure(s), {1} warning(s)" -f $failures, $warnings)
if ($failures -eq 0) {
    Add-Line "SERVICE READY: technical checks passed. Do the WhatsApp in-call unmute check before going live."
} else {
    Add-Line "NOT READY: fix the failed items above before service."
}

$lines | Set-Content -LiteralPath $reportPath -Encoding UTF8
Start-Process notepad.exe $reportPath

if ($failures -gt 0) {
    exit 1
}
