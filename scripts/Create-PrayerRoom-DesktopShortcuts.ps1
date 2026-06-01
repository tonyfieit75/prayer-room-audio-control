$ErrorActionPreference = "Stop"

$projectRoot = Split-Path -Parent $PSScriptRoot
$desktop = [Environment]::GetFolderPath("Desktop")
$shell = New-Object -ComObject WScript.Shell

$shortcuts = @(
    @{
        Name = "START Prayer Room.lnk"
        Target = Join-Path $projectRoot "Start-PrayerRoom.bat"
        Description = "Start Voicemeeter, restore Prayer Room routing, open OBS and WhatsApp"
    },
    @{
        Name = "FIX Prayer Room Routing.lnk"
        Target = Join-Path $projectRoot "Fix-PrayerRoom-Routing.bat"
        Description = "Reapply saved Prayer Room Voicemeeter routing"
    },
    @{
        Name = "STOP Prayer Room.lnk"
        Target = Join-Path $projectRoot "Stop-PrayerRoom.bat"
        Description = "Stop OBS and WhatsApp helpers"
    },
    @{
        Name = "PRE-SERVICE Announcements.lnk"
        Target = Join-Path $projectRoot "Start-PreService-Announcements.bat"
        Description = "Play timed Prayer Room pre-service announcements"
    },
    @{
        Name = "START Music to WhatsApp.lnk"
        Target = Join-Path $projectRoot "Start-Music-To-WhatsApp.bat"
        Description = "Start VLC with output forced to CABLE-B for WhatsApp music"
    },
    @{
        Name = "START Weekend Meditation.lnk"
        Target = Join-Path $projectRoot "Start-Weekend-Meditation.bat"
        Description = "Play the ordered weekend meditation program through CABLE-B"
    },
    @{
        Name = "TEST Announcements.lnk"
        Target = Join-Path $projectRoot "Test-PreService-Announcements.bat"
        Description = "Play all Prayer Room announcements now for testing"
    }
)

foreach ($shortcutInfo in $shortcuts) {
    $shortcutPath = Join-Path $desktop $shortcutInfo.Name
    $shortcut = $shell.CreateShortcut($shortcutPath)
    $shortcut.TargetPath = $shortcutInfo.Target
    $shortcut.WorkingDirectory = $projectRoot
    $shortcut.Description = $shortcutInfo.Description
    $shortcut.Save()
    Write-Host "Created shortcut: $shortcutPath"
}
