@echo off
set "LOG=%LOCALAPPDATA%\PrayerRoomAudioControl\streamdeck-spots.log"
echo [%date% %time%] Spot Vendredi button pressed >> "%LOG%"
start "Prayer Room Spot Vendredi" /min powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%~dp0scripts\Start-DailySpot.ps1" -Day Vendredi
echo [%date% %time%] Spot Vendredi button launched >> "%LOG%"
