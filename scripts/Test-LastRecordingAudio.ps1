param(
    [string] $RecordingFolder = ""
)

$ErrorActionPreference = "Stop"
. "$PSScriptRoot\prayer-room.config.ps1"

if ([string]::IsNullOrWhiteSpace($RecordingFolder)) {
    $RecordingFolder = Join-Path $env:USERPROFILE "Videos\Prayer Room Recordings"
}

$projectRoot = Split-Path -Parent $PSScriptRoot
$reportDir = Join-Path $projectRoot "reports"
New-Item -ItemType Directory -Force -Path $reportDir | Out-Null
$reportPath = Join-Path $reportDir ("last-recording-audio-{0}.txt" -f (Get-Date -Format "yyyyMMdd-HHmmss"))

$ffmpeg = "C:\ffmpeg\bin\ffmpeg.exe"
if (-not (Test-Path -LiteralPath $ffmpeg)) {
    $ffmpegCommand = Get-Command ffmpeg -ErrorAction SilentlyContinue
    if (-not $ffmpegCommand) {
        throw "ffmpeg was not found. Expected C:\ffmpeg\bin\ffmpeg.exe or ffmpeg in PATH."
    }
    $ffmpeg = $ffmpegCommand.Source
}

$ffprobe = "C:\ffmpeg\bin\ffprobe.exe"
if (-not (Test-Path -LiteralPath $ffprobe)) {
    $ffprobeCommand = Get-Command ffprobe -ErrorAction SilentlyContinue
    if ($ffprobeCommand) {
        $ffprobe = $ffprobeCommand.Source
    } else {
        $ffprobe = ""
    }
}

$lines = New-Object System.Collections.Generic.List[string]
function Add-Line {
    param([string] $Text)
    $lines.Add($Text) | Out-Null
    Write-Host $Text
}

$source = Get-ChildItem -Path $RecordingFolder -File -ErrorAction Stop |
    Where-Object {
        $_.Extension -in ".mkv", ".mp4", ".mov", ".avi" -and
        $_.Name -notmatch "AUDIO-FIX|compressed audio|\.mp3$"
    } |
    Sort-Object LastWriteTime -Descending |
    Select-Object -First 1

if (-not $source) {
    throw "No OBS video recording was found in $RecordingFolder."
}

Add-Line "Prayer Room Last Recording Audio Check"
Add-Line ("Time: {0}" -f (Get-Date))
Add-Line ("File: {0}" -f $source.FullName)
Add-Line ("Size: {0:N1} MB" -f ($source.Length / 1MB))
Add-Line ""

if (-not [string]::IsNullOrWhiteSpace($ffprobe)) {
    $duration = (& $ffprobe -v error -show_entries format=duration -of default=nw=1:nk=1 $source.FullName 2>&1 | Out-String).Trim()
    if ($duration) {
        Add-Line ("Duration seconds: {0}" -f $duration)
    }
}

Add-Line ""
Add-Line "--- Loudness scan ---"
$volumeText = (& $ffmpeg -hide_banner -i $source.FullName -vn -af volumedetect -f null NUL 2>&1 | Out-String)
Add-Line $volumeText

$meanVolume = $null
$maxVolume = $null
if ($volumeText -match "mean_volume:\s*(-?\d+(\.\d+)?) dB") {
    $meanVolume = [double] $Matches[1]
}
if ($volumeText -match "max_volume:\s*(-?\d+(\.\d+)?) dB") {
    $maxVolume = [double] $Matches[1]
}

Add-Line ""
Add-Line "--- Silence scan ---"
$silenceText = (& $ffmpeg -hide_banner -i $source.FullName -vn -af "silencedetect=n=-50dB:d=8" -f null NUL 2>&1 | Out-String)
$silenceStarts = ([regex]::Matches($silenceText, "silence_start")).Count
$silenceEnds = ([regex]::Matches($silenceText, "silence_end")).Count
Add-Line ("Long silence starts detected: {0}" -f $silenceStarts)
Add-Line ("Long silence ends detected: {0}" -f $silenceEnds)

Add-Line ""
Add-Line "--- Findings ---"
if ($null -ne $maxVolume) {
    if ($maxVolume -gt -0.5) {
        Add-Line ("[WARN] Peaks are very close to clipping: max {0} dB." -f $maxVolume)
    } elseif ($maxVolume -lt -12) {
        Add-Line ("[WARN] Recording peak is low: max {0} dB. Speech may sound weak." -f $maxVolume)
    } else {
        Add-Line ("[PASS] Peak level looks usable: max {0} dB." -f $maxVolume)
    }
}

if ($null -ne $meanVolume) {
    if ($meanVolume -lt -30) {
        Add-Line ("[WARN] Average level is low: mean {0} dB. Consider raising mic gain or using REAPER compression/limiting." -f $meanVolume)
    } elseif ($meanVolume -gt -12) {
        Add-Line ("[WARN] Average level is hot: mean {0} dB. Watch for harshness or distortion." -f $meanVolume)
    } else {
        Add-Line ("[PASS] Average level is in a reasonable range: mean {0} dB." -f $meanVolume)
    }
}

if ($silenceStarts -gt 0) {
    Add-Line ("[WARN] Found {0} long silent section(s). If these were not intentional pauses, check mic mute and routing." -f $silenceStarts)
} else {
    Add-Line "[PASS] No 8-second silent sections below -50 dB were detected."
}

Add-Line ""
Add-Line "Noise note: this check can flag clipping, weak audio, and long dropouts. A detailed hiss/crackle repair still needs the original OBS file and/or REAPER backup tracks."

$lines | Set-Content -LiteralPath $reportPath -Encoding UTF8
Start-Process notepad.exe $reportPath
