@echo off
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%~dp0scripts\Invoke-ObsZoomVideo.ps1" -Action StartVirtualCamera
