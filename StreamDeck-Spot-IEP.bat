@echo off
set "LOG=%LOCALAPPDATA%\PrayerRoomAudioControl\streamdeck-spots.log"
echo [%date% %time%] Spot IEP button pressed >> "%LOG%"
start "Prayer Room Spot IEP" /min powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%~dp0scripts\Start-DailySpot.ps1" -Day IEP
echo [%date% %time%] Spot IEP button launched >> "%LOG%"
