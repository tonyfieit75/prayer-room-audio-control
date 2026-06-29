$ErrorActionPreference = "Stop"

$scripts = @(
    "Install-OBS-PrayerRoom.ps1",
    "Apply-Voicemeeter-PrayerRoom.ps1",
    "Set-PrayerRoomWindowsAudioDefaults.ps1",
    "Install-PrayerRoom-Automation.ps1",
    "Start-PrayerRoom.ps1",
    "Check-PrayerRoom.ps1",
    "Stop-PrayerRoom.ps1",
    "New-PrayerRoomAnnouncements.ps1",
    "Play-PrayerRoomAnnouncement.ps1",
    "Release-VoicemeeterRecorder.ps1",
    "Start-PreServiceAnnouncements.ps1",
    "Start-ZoomServiceClean.ps1",
    "Start-ZoomCountdown.ps1",
    "Start-ZoomBackgroundMusic.ps1",
    "Start-MusicToWhatsApp.ps1",
    "Start-DailySpot.ps1",
    "Stop-DailySpot.ps1",
    "Start-WeekendMeditation.ps1",
    "Start-ReaperBackup.ps1",
    "Start-ReaperRecording.ps1",
    "Stop-ReaperRecording.ps1",
    "Create-PrayerRoom-DesktopShortcuts.ps1",
    "Debug-VoicemeeterState.ps1",
    "Show-PrayerRoomLegend.ps1",
    "Test-VoicemeeterB3.ps1",
    "Convert-LatestRecordingToMp3.ps1",
    "Convert-YouTubeUrlToMp3.ps1",
    "Enable-ObsWebSocket.ps1",
    "Invoke-ObsRecording.ps1",
    "Invoke-ObsZoomVideo.ps1",
    "Show-ZoomPresenter.ps1",
    "Open-ZoomObsPresenter.ps1",
    "Install-OBS-ZoomScenes.ps1",
    "Install-OBS-ZoomDirectAudio.ps1",
    "Open-RecordingsFolder.ps1",
    "Open-WhatsAppGroup.ps1",
    "Install-StreamDeckExtraButtons.ps1",
    "Set-PrayerRoomMode.ps1",
    "Set-PrayerRoomOutput.ps1",
    "Set-PrayerRoomZoomAudio.ps1",
    "Clear-ZoomSession.ps1"
)

foreach ($script in $scripts) {
    $path = Join-Path $PSScriptRoot $script
    $tokens = $null
    $errors = $null
    [System.Management.Automation.Language.Parser]::ParseFile($path, [ref] $tokens, [ref] $errors) | Out-Null
    if ($errors) {
        Write-Host "Syntax errors in $script" -ForegroundColor Red
        $errors | Format-List *
        exit 1
    }
}

Write-Host "All Prayer Room scripts parsed successfully."
