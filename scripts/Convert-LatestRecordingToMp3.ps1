param(
    [string] $RecordingFolder = "",
    [int] $BitrateKbps = 96
)

$ErrorActionPreference = "Stop"

if ([string]::IsNullOrWhiteSpace($RecordingFolder)) {
    $RecordingFolder = Join-Path $env:USERPROFILE "Videos\Prayer Room Recordings"
}

if (-not (Test-Path -LiteralPath $RecordingFolder)) {
    throw "Recording folder was not found: $RecordingFolder"
}

$ffmpeg = "C:\ffmpeg\bin\ffmpeg.exe"
if (-not (Test-Path -LiteralPath $ffmpeg)) {
    $ffmpegCommand = Get-Command ffmpeg -ErrorAction SilentlyContinue
    if (-not $ffmpegCommand) {
        throw "ffmpeg was not found. Expected C:\ffmpeg\bin\ffmpeg.exe or ffmpeg in PATH."
    }
    $ffmpeg = $ffmpegCommand.Source
}

$source = Get-ChildItem -Path $RecordingFolder -File |
    Where-Object {
        $_.Extension -in ".mkv", ".mp4", ".mov", ".avi" -and
        $_.Name -notmatch "AUDIO-FIX|compressed audio|\.mp3$"
    } |
    Sort-Object LastWriteTime -Descending |
    Select-Object -First 1

if (-not $source) {
    throw "No OBS video recording was found in $RecordingFolder."
}

$output = Join-Path $RecordingFolder ("{0} - compressed audio.mp3" -f $source.BaseName)

Write-Host "Converting latest OBS recording to MP3:" -ForegroundColor Cyan
Write-Host $source.FullName
Write-Host "Output:"
Write-Host $output

$audioFilter = "highpass=f=80,lowpass=f=14000,acompressor=threshold=-18dB:ratio=2.5:attack=10:release=120,loudnorm=I=-16:TP=-1.5:LRA=11"
$args = @(
    "-hide_banner",
    "-y",
    "-i", $source.FullName,
    "-vn",
    "-map", "0:a:0",
    "-ac", "1",
    "-ar", "44100",
    "-b:a", ("{0}k" -f $BitrateKbps),
    "-af", $audioFilter,
    $output
)

& $ffmpeg @args
if ($LASTEXITCODE -ne 0) {
    throw "ffmpeg failed with exit code $LASTEXITCODE"
}

Start-Process explorer.exe "/select,`"$output`""
Write-Host "MP3 created successfully." -ForegroundColor Green
