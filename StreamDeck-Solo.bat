@echo off
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%~dp0scripts\Set-PrayerRoomMode.ps1" -Mode MusicOn
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%~dp0scripts\Start-MusicToWhatsApp.ps1" -Path "%USERPROFILE%\Music\output\1_worship sounds_(Instrumental).mp3" -StopExisting -NoRecoverAfterExit
