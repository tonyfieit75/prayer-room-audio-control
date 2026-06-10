@echo off
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%~dp0scripts\Set-PrayerRoomMode.ps1" -Mode MusicHigh
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%~dp0scripts\Start-MusicToWhatsApp.ps1" -Track 2 -StopExisting -NoRecoverAfterExit
