@echo off
powershell.exe -ExecutionPolicy Bypass -File "%~dp0scripts\Start-PreServiceAnnouncements.ps1" -ServiceTime "20:00"
pause
