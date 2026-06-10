param(
    [string] $Url = "",
    [string] $OutputFolder = "",
    [ValidateSet("Auto", "chrome", "edge", "firefox", "none")]
    [string] $CookiesBrowser = "Auto",
    [switch] $AllowPlaylist
)

$ErrorActionPreference = "Stop"

$projectRoot = Split-Path -Parent $PSScriptRoot
if ([string]::IsNullOrWhiteSpace($OutputFolder)) {
    $OutputFolder = Join-Path $env:USERPROFILE "Music\Prayer Room YouTube Audio"
}

New-Item -ItemType Directory -Force -Path $OutputFolder | Out-Null

if ([string]::IsNullOrWhiteSpace($Url)) {
    Add-Type -AssemblyName Microsoft.VisualBasic
    $Url = [Microsoft.VisualBasic.Interaction]::InputBox(
        "Paste the YouTube URL. Use only videos you own or have permission to download/use.",
        "Prayer Room - YouTube to MP3",
        ""
    )
}

if ([string]::IsNullOrWhiteSpace($Url)) {
    Write-Host "No URL entered. Nothing to convert." -ForegroundColor Yellow
    exit 0
}

$ytDlpCandidates = @(
    (Join-Path $projectRoot "programs\yt-dlp.exe"),
    "C:\Users\tonyf\AppData\Local\Packages\PythonSoftwareFoundation.Python.3.13_qbz5n2kfra8p0\LocalCache\local-packages\Python313\Scripts\yt-dlp.exe"
)

$ytDlpCommand = Get-Command yt-dlp.exe -ErrorAction SilentlyContinue
if ($ytDlpCommand) {
    $ytDlpCandidates += $ytDlpCommand.Source
}

$ytDlp = $ytDlpCandidates | Where-Object { $_ -and (Test-Path -LiteralPath $_) } | Select-Object -First 1
if (-not $ytDlp) {
    throw "yt-dlp.exe was not found. Install yt-dlp, or place yt-dlp.exe in $projectRoot\programs."
}

$ffmpeg = "C:\ffmpeg\bin\ffmpeg.exe"
if (-not (Test-Path -LiteralPath $ffmpeg)) {
    $ffmpegCommand = Get-Command ffmpeg.exe -ErrorAction SilentlyContinue
    if (-not $ffmpegCommand) {
        throw "ffmpeg.exe was not found. Expected C:\ffmpeg\bin\ffmpeg.exe or ffmpeg.exe in PATH."
    }
    $ffmpeg = $ffmpegCommand.Source
}

$existingLatest = Get-ChildItem -Path $OutputFolder -Filter "*.mp3" -File -ErrorAction SilentlyContinue |
    Sort-Object LastWriteTime -Descending |
    Select-Object -First 1

$template = Join-Path $OutputFolder "%(title).180B [%(id)s].%(ext)s"
$args = @(
    "--extract-audio",
    "--audio-format", "mp3",
    "--audio-quality", "128K",
    "--ffmpeg-location", (Split-Path -Parent $ffmpeg),
    "--output", $template,
    "--windows-filenames",
    "--restrict-filenames",
    "--no-keep-video"
)

if (-not $AllowPlaylist) {
    $args += "--no-playlist"
}

$attempts = @(
    [ordered]@{
        Label = "standard YouTube client"
        ExtraArgs = @()
    },
    [ordered]@{
        Label = "Android YouTube client"
        ExtraArgs = @("--extractor-args", "youtube:player_client=android")
    }
)

if ($CookiesBrowser -eq "Auto") {
    $attempts += [ordered]@{
        Label = "Chrome sign-in cookies"
        ExtraArgs = @("--cookies-from-browser", "chrome")
    }
    $attempts += [ordered]@{
        Label = "Edge sign-in cookies"
        ExtraArgs = @("--cookies-from-browser", "edge")
    }
    $attempts += [ordered]@{
        Label = "Firefox sign-in cookies"
        ExtraArgs = @("--cookies-from-browser", "firefox")
    }
} elseif ($CookiesBrowser -ne "none") {
    $attempts += [ordered]@{
        Label = "$CookiesBrowser sign-in cookies"
        ExtraArgs = @("--cookies-from-browser", $CookiesBrowser)
    }
}

$success = $false
$attemptErrors = @()
foreach ($attempt in $attempts) {
    $attemptArgs = @($args)
    $attemptArgs += $attempt.ExtraArgs
    Write-Host "Trying $($attempt.Label)..." -ForegroundColor Cyan

    $attemptArgs += $Url

    Write-Host "Output folder: $OutputFolder"
    Write-Host "URL: $Url"

    & $ytDlp @attemptArgs
    if ($LASTEXITCODE -eq 0) {
        $success = $true
        break
    }

    $attemptErrors += "$($attempt.Label) failed with exit code $LASTEXITCODE"
}

if (-not $success) {
    throw "YouTube MP3 conversion failed. Attempts: $($attemptErrors -join '; '). If YouTube asks for sign-in, close Chrome and Edge completely, open YouTube in one browser, confirm you are signed in, then try again."
}

$latest = Get-ChildItem -Path $OutputFolder -Filter "*.mp3" -File |
    Sort-Object LastWriteTime -Descending |
    Select-Object -First 1

if ($latest -and ((-not $existingLatest) -or ($latest.FullName -ne $existingLatest.FullName) -or ($latest.LastWriteTime -gt $existingLatest.LastWriteTime))) {
    Start-Process explorer.exe "/select,`"$($latest.FullName)`""
    Write-Host "MP3 created: $($latest.FullName)" -ForegroundColor Green
} else {
    Start-Process explorer.exe $OutputFolder
    Write-Host "Conversion finished. Opened output folder." -ForegroundColor Green
}
