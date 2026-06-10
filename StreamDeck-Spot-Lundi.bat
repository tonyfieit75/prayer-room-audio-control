@echo off
set "LOG=%LOCALAPPDATA%\PrayerRoomAudioControl\streamdeck-spots.log"
echo [%date% %time%] Spot Lundi button pressed >> "%LOG%"
start "Prayer Room Spot Lundi" /min powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%~dp0scripts\Start-DailySpot.ps1" -Day Lundi
echo [%date% %time%] Spot Lundi button launched >> "%LOG%"
