@echo off
set "LOG=%LOCALAPPDATA%\PrayerRoomAudioControl\streamdeck-spots.log"
echo [%date% %time%] Spot Mercredi button pressed >> "%LOG%"
start "Prayer Room Spot Mercredi" /min powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%~dp0scripts\Start-DailySpot.ps1" -Day Mercredi
echo [%date% %time%] Spot Mercredi button launched >> "%LOG%"
