@echo off
powershell.exe -NoProfile -ExecutionPolicy Bypass -Command "& { . '%~dp0scripts\prayer-room.config.ps1'; Start-Process -FilePath $PrayerRoomConfig.ZoomPath }"
