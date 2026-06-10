@echo off
start "Prayer Room Service Test" powershell.exe -NoProfile -ExecutionPolicy Bypass -NoExit -File "%~dp0scripts\Test-PrayerRoomService.ps1"
