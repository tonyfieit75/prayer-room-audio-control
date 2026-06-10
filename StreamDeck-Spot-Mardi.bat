@echo off
set "LOG=%LOCALAPPDATA%\PrayerRoomAudioControl\streamdeck-spots.log"
echo [%date% %time%] Spot Mardi button pressed >> "%LOG%"
start "Prayer Room Spot Mardi" /min powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%~dp0scripts\Start-DailySpot.ps1" -Day Mardi
echo [%date% %time%] Spot Mardi button launched >> "%LOG%"
