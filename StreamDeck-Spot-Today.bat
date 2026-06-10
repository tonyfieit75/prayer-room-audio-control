@echo off
set "LOG=%LOCALAPPDATA%\PrayerRoomAudioControl\streamdeck-spots.log"
echo [%date% %time%] Spot Today button pressed >> "%LOG%"
start "Prayer Room Spot Today" /min powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%~dp0scripts\Start-DailySpot.ps1" -Day Today
echo [%date% %time%] Spot Today button launched >> "%LOG%"
