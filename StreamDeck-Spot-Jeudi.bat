@echo off
set "LOG=%LOCALAPPDATA%\PrayerRoomAudioControl\streamdeck-spots.log"
echo [%date% %time%] Spot Jeudi button pressed >> "%LOG%"
start "Prayer Room Spot Jeudi" /min powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%~dp0scripts\Start-DailySpot.ps1" -Day Jeudi
echo [%date% %time%] Spot Jeudi button launched >> "%LOG%"
