$ErrorActionPreference = "Stop"

$recordingFolder = Join-Path $env:USERPROFILE "Videos\Prayer Room Recordings"
New-Item -ItemType Directory -Force -Path $recordingFolder | Out-Null
Start-Process explorer.exe $recordingFolder
Write-Host "Opened Prayer Room recording folder." -ForegroundColor Green
