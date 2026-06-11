$ErrorActionPreference = "Stop"

Write-Host ""
Write-Host "Prayer Room Voicemeeter Legend" -ForegroundColor Cyan
Write-Host "--------------------------------"
Write-Host "A1 = Room ceiling speakers through Focusrite"
Write-Host "B1 = OBS recording mix"
Write-Host "B2 = Zoom/WhatsApp microphone send"
Write-Host "B3 = SM58 mic-only backup for REAPER"
Write-Host ""
Write-Host "Strip 1: 1 MIC -> OBS+WA" -ForegroundColor Yellow
Write-Host "  SM58 mic. Keep A1 off. B1, B2, and B3 on."
Write-Host "Strip 2: 2 ZOOM/WA -> ROOM" -ForegroundColor Yellow
Write-Host "  Zoom/WhatsApp caller from Cable A. A1 and B1 on. B2 must stay off."
Write-Host "Strip 3: 3 MUSIC -> ALL" -ForegroundColor Yellow
Write-Host "  VLC/music from Cable B. A1, B1, and B2 on."
Write-Host "Strip 6: 6 PC AUDIO -> ROOM+OBS" -ForegroundColor Yellow
Write-Host "  Normal computer audio. A1 and B1 on. B2 off."
Write-Host ""
Write-Host "Red flag: if the caller strip has B2 on, the caller can hear themselves back." -ForegroundColor Red
Write-Host ""
