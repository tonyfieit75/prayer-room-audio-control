@echo off
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%~dp0scripts\Convert-YouTubeUrlToMp3.ps1"
if errorlevel 1 pause
