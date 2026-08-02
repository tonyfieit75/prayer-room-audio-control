param(
    [string] $ProfileId = "21CB0BCA-F5EB-48DC-B33D-69A104152AA1",
    [string] $MainPageId = "EF86F1E8-A27B-4D69-ABB3-58679CD07B30",
    [string] $Page2Id = "4121C2EA-2734-4748-A622-D2A915FA1AC9",
    [string] $PrayerRoom1Id = "F9F42588-129F-4D3D-847C-F5183C3AD43A",
    [string] $PrayerRoom2Id = "6A5C8433-7C48-4B95-A425-AFA88E12D22F",
    [string] $FastingPrayerId = "B0F84F93-F8D4-4F7D-A51C-1191853830D9",
    [string] $SpotsId = "7C9C154A-612D-4C0E-96D9-0E2571B96E0B",
    [string] $RecordingId = "3486C803-2D1B-444C-8F8D-1E45CDB0833D",
    [string] $ServiceId = "E7F3B060-0E68-4FE3-B7A3-60A1E5E24E16",
    [string] $ZoomTestId = "F2A44D58-E277-4A62-A22F-39D62A863443"
)

$ErrorActionPreference = "Stop"

$projectRoot = Split-Path -Parent $PSScriptRoot
$profileRoot = Join-Path $env:APPDATA "Elgato\StreamDeck\ProfilesV3\$ProfileId.sdProfile"
$profilesRoot = Join-Path $profileRoot "Profiles"

if (-not (Test-Path -LiteralPath $profileRoot)) {
    throw "Stream Deck profile was not found: $profileRoot"
}

$backupRoot = Join-Path $env:APPDATA ("Elgato\StreamDeck\PrayerRoomBackup-" + (Get-Date -Format "yyyyMMdd-HHmmss"))
Copy-Item -LiteralPath $profileRoot -Destination $backupRoot -Recurse -Force

function New-OpenAction {
    param(
        [string] $Title,
        [string] $TitleColor,
        [string] $BatchFile
    )

    [ordered]@{
        ActionID = ([guid]::NewGuid().ToString())
        LinkedTitle = $true
        Name = "Open"
        Resources = $null
        Settings = [ordered]@{
            path = '"' + (Join-Path $projectRoot $BatchFile) + '"'
        }
        State = 0
        States = @(
            [ordered]@{
                FontFamily = ""
                FontSize = 12
                FontStyle = ""
                FontUnderline = $false
                OutlineThickness = 2
                ShowTitle = $true
                Title = $Title
                TitleAlignment = "bottom"
                TitleColor = $TitleColor
            }
        )
        UUID = "com.elgato.streamdeck.system.open"
    }
}

function New-FolderAction {
    param(
        [string] $Title,
        [string] $ChildProfileId,
        [string] $Image
    )

    [ordered]@{
        ActionID = ([guid]::NewGuid().ToString())
        LinkedTitle = $true
        Name = "Folder"
        Plugin = [ordered]@{
            Name = "Profiles"
            UUID = "com.elgato.streamdeck.profile"
            Version = "1.0"
        }
        Resources = $null
        Settings = [ordered]@{
            ProfileUUID = $ChildProfileId
        }
        State = 0
        States = @(
            [ordered]@{
                FontFamily = ""
                FontSize = 12
                FontStyle = ""
                FontUnderline = $false
                Image = $Image
                OutlineThickness = 2
                ShowTitle = $true
                Title = $Title
                TitleAlignment = "bottom"
                TitleColor = "#ffffff"
            }
        )
        UUID = "com.elgato.streamdeck.profile.openchild"
    }
}

function New-ParentAction {
    [ordered]@{
        ActionID = ([guid]::NewGuid().ToString())
        LinkedTitle = $true
        Name = "Parent Folder"
        Plugin = [ordered]@{
            Name = "Open Parent Folder"
            UUID = "com.elgato.streamdeck.profile.backtoparent"
            Version = "1.0"
        }
        Resources = $null
        Settings = [ordered]@{}
        State = 0
        States = @([ordered]@{})
        UUID = "com.elgato.streamdeck.profile.backtoparent"
    }
}

function Set-Action {
    param(
        [pscustomobject] $Actions,
        [string] $Position,
        $Action
    )

    if ($Actions.PSObject.Properties.Name -contains $Position) {
        $Actions.$Position = $Action
    } else {
        $Actions | Add-Member -NotePropertyName $Position -NotePropertyValue $Action
    }
}

function Remove-Action {
    param(
        [pscustomobject] $Actions,
        [string] $Position
    )

    if ($Actions.PSObject.Properties.Name -contains $Position) {
        $Actions.PSObject.Properties.Remove($Position)
    }
}

function Save-Json {
    param(
        $Object,
        [string] $Path
    )

    $Object | ConvertTo-Json -Depth 30 | Set-Content -LiteralPath $Path -Encoding UTF8
}

$mainManifest = Join-Path $profilesRoot "$MainPageId\manifest.json"
$mainPage = Get-Content -LiteralPath $mainManifest -Raw | ConvertFrom-Json
$mainImages = Join-Path (Split-Path -Parent $mainManifest) "Images"
New-Item -ItemType Directory -Force -Path $mainImages | Out-Null
Copy-Item -LiteralPath (Join-Path $projectRoot "assets\stream-deck\prayer-room-folder.png") -Destination (Join-Path $mainImages "PrayerRoomNice.png") -Force
$mainActions = $mainPage.Controllers[0].Actions
Set-Action $mainActions "3,0" (New-FolderAction "Prayer Room 1" $PrayerRoom1Id "Images/PrayerRoomNice.png")
Set-Action $mainActions "4,0" (New-FolderAction "Prayer Room 2" $PrayerRoom2Id "Images/PrayerRoomNice.png")
Set-Action $mainActions "3,1" (New-FolderAction "Fasting" $FastingPrayerId "Images/PrayerRoomNice.png")
Set-Action $mainActions "4,1" (New-FolderAction "Spots" $SpotsId "Images/PrayerRoomNice.png")
Set-Action $mainActions "3,2" (New-FolderAction "Recording" $RecordingId "Images/PrayerRoomNice.png")
Save-Json $mainPage $mainManifest

$prayerRoom1Manifest = Join-Path $profilesRoot "$PrayerRoom1Id\manifest.json"
$prayerRoom1 = Get-Content -LiteralPath $prayerRoom1Manifest -Raw | ConvertFrom-Json
$prayerRoom1.Controllers[0].Actions = [ordered]@{
    "0,0" = New-ParentAction
    "1,0" = New-OpenAction "Start Room" "#32d26f" "StreamDeck-Start-Room.bat"
    "2,0" = New-OpenAction "Fix Routing" "#ffd166" "StreamDeck-Fix-Routing.bat"
    "3,0" = New-OpenAction "Talk Live" "#8ecae6" "StreamDeck-Talk-Live.bat"
    "4,0" = New-OpenAction "OBS Start" "#ff595e" "StreamDeck-OBS-Start-Recording.bat"
    "0,1" = New-OpenAction "Music On" "#80ed99" "StreamDeck-Music-On.bat"
    "1,1" = New-OpenAction "Music Low" "#f4a261" "StreamDeck-Music-Low.bat"
    "2,1" = New-OpenAction "Music High" "#06d6a0" "StreamDeck-Music-High.bat"
    "3,1" = New-OpenAction "Music Off" "#ef476f" "StreamDeck-Music-Off.bat"
    "4,1" = New-OpenAction "OBS Stop" "#ffb3c1" "StreamDeck-OBS-Stop-Recording.bat"
    "0,2" = New-OpenAction "OBS Pause" "#f4a261" "StreamDeck-OBS-Pause-Recording.bat"
    "1,2" = New-OpenAction "OBS Resume" "#80ed99" "StreamDeck-OBS-Resume-Recording.bat"
    "2,2" = New-OpenAction "Make MP3" "#06d6a0" "StreamDeck-Make-MP3.bat"
    "3,2" = New-OpenAction "Pre Service" "#cdb4db" "StreamDeck-Pre-Service.bat"
    "4,2" = New-OpenAction "Stop Room" "#ff595e" "StreamDeck-Stop-Room.bat"
}
Save-Json $prayerRoom1 $prayerRoom1Manifest

$prayerRoom2Manifest = Join-Path $profilesRoot "$PrayerRoom2Id\manifest.json"
$prayerRoom2 = Get-Content -LiteralPath $prayerRoom2Manifest -Raw | ConvertFrom-Json
$prayerRoom2.Controllers[0].Actions = [ordered]@{
    "0,0" = New-ParentAction
    "1,0" = New-OpenAction "Mic Mute" "#ef476f" "StreamDeck-Mic-Mute.bat"
    "2,0" = New-OpenAction "Mic Live" "#32d26f" "StreamDeck-Mic-Live.bat"
    "3,0" = New-OpenAction "Caller Mute" "#ffd166" "StreamDeck-Caller-Mute.bat"
    "4,0" = New-OpenAction "Caller Live" "#8ecae6" "StreamDeck-Caller-Live.bat"
    "0,1" = New-OpenAction "Panic Safe" "#ff0000" "StreamDeck-Panic-Safe.bat"
    "1,1" = New-OpenAction "Open Recs" "#bde0fe" "StreamDeck-Open-Recordings.bat"
    "2,1" = New-OpenAction "WA Group" "#25D366" "StreamDeck-Open-WhatsApp-Group.bat"
    "3,1" = New-OpenAction "Ceiling" "#ffd166" "StreamDeck-Output-Ceiling.bat"
    "4,1" = New-OpenAction "Headphones" "#8ecae6" "StreamDeck-Output-Headphones.bat"
    "0,2" = New-OpenAction "Track 1" "#e9c46a" "StreamDeck-Track-1.bat"
    "1,2" = New-OpenAction "Track 2" "#f4a261" "StreamDeck-Track-2.bat"
    "2,2" = New-OpenAction "Track 3" "#90dbf4" "StreamDeck-Track-3.bat"
    "3,2" = New-OpenAction "Track 4" "#cdb4db" "StreamDeck-Track-4.bat"
    "4,2" = New-OpenAction "Track 5" "#bde0fe" "StreamDeck-Track-5.bat"
}
Save-Json $prayerRoom2 $prayerRoom2Manifest

$page2Manifest = Join-Path $profilesRoot "$Page2Id\manifest.json"
$page2 = Get-Content -LiteralPath $page2Manifest -Raw | ConvertFrom-Json
$page2Images = Join-Path (Split-Path -Parent $page2Manifest) "Images"
New-Item -ItemType Directory -Force -Path $page2Images | Out-Null
Copy-Item -LiteralPath (Join-Path $projectRoot "assets\stream-deck\prayer-room-folder.png") -Destination (Join-Path $page2Images "PrayerRoomNice.png") -Force
Set-Action $page2.Controllers[0].Actions "0,0" (New-FolderAction "Service" $ServiceId "Images/PrayerRoomNice.png")
Set-Action $page2.Controllers[0].Actions "1,0" (New-FolderAction "Zoom Test" $ZoomTestId "Images/PrayerRoomNice.png")
Save-Json $page2 $page2Manifest

$fastingDir = Join-Path $profilesRoot $FastingPrayerId
New-Item -ItemType Directory -Force -Path $fastingDir | Out-Null
$fastingManifest = Join-Path $fastingDir "manifest.json"

$fastingProfile = [ordered]@{
    Controllers = @(
        [ordered]@{
            Type = "Keypad"
            Actions = [ordered]@{
                "0,0" = New-ParentAction
                "1,0" = New-OpenAction "Headphones" "#8ecae6" "StreamDeck-Output-Headphones.bat"
                "2,0" = New-OpenAction "Hear Self" "#32d26f" "StreamDeck-Self-Monitor-On.bat"
                "3,0" = New-OpenAction "Stop Hear" "#ef476f" "StreamDeck-Self-Monitor-Off.bat"
                "4,0" = New-OpenAction "Ceiling" "#ffd166" "StreamDeck-Output-Ceiling.bat"
                "0,1" = New-OpenAction "Room Mic" "#32d26f" "StreamDeck-Room-Mic-On.bat"
                "1,1" = New-OpenAction "Room Off" "#ef476f" "StreamDeck-Room-Mic-Off.bat"
                "2,1" = New-OpenAction "Panic Safe" "#ff0000" "StreamDeck-Panic-Safe.bat"
            }
        }
    )
    Icon = ""
    Name = ""
}

Save-Json $fastingProfile $fastingManifest

$spotsDir = Join-Path $profilesRoot $SpotsId
New-Item -ItemType Directory -Force -Path $spotsDir | Out-Null
$spotsManifest = Join-Path $spotsDir "manifest.json"

$spotsProfile = [ordered]@{
    Controllers = @(
        [ordered]@{
            Type = "Keypad"
            Actions = [ordered]@{
                "0,0" = New-ParentAction
                "1,0" = New-OpenAction "Today" "#80ed99" "StreamDeck-Spot-Today.bat"
                "2,0" = New-OpenAction "Lundi" "#bde0fe" "StreamDeck-Spot-Lundi.bat"
                "3,0" = New-OpenAction "Mardi" "#cdb4db" "StreamDeck-Spot-Mardi.bat"
                "4,0" = New-OpenAction "Mercredi" "#ffd166" "StreamDeck-Spot-Mercredi.bat"
                "0,1" = New-OpenAction "Jeudi" "#90dbf4" "StreamDeck-Spot-Jeudi.bat"
                "1,1" = New-OpenAction "Vendredi" "#f4a261" "StreamDeck-Spot-Vendredi.bat"
                "2,1" = New-OpenAction "Spots Off" "#ef476f" "StreamDeck-Spots-Off.bat"
                "3,1" = New-OpenAction "IEP" "#cdb4db" "StreamDeck-Spot-IEP.bat"
            }
        }
    )
    Icon = ""
    Name = ""
}

Save-Json $spotsProfile $spotsManifest

$recordingDir = Join-Path $profilesRoot $RecordingId
New-Item -ItemType Directory -Force -Path $recordingDir | Out-Null
$recordingManifest = Join-Path $recordingDir "manifest.json"

$recordingProfile = [ordered]@{
    Controllers = @(
        [ordered]@{
            Type = "Keypad"
            Actions = [ordered]@{
                "0,0" = New-ParentAction
                "1,0" = New-OpenAction "REAPER Rec" "#ff595e" "StreamDeck-Reaper-Rec.bat"
                "2,0" = New-OpenAction "REAPER Stop" "#80ed99" "StreamDeck-Reaper-Stop.bat"
                "3,0" = New-OpenAction "OBS Start" "#ff595e" "StreamDeck-OBS-Start-Recording.bat"
                "4,0" = New-OpenAction "OBS Stop" "#ffb3c1" "StreamDeck-OBS-Stop-Recording.bat"
                "1,1" = New-OpenAction "Make MP3" "#06d6a0" "StreamDeck-Make-MP3.bat"
                "2,1" = New-OpenAction "Open Recs" "#bde0fe" "StreamDeck-Open-Recordings.bat"
                "3,1" = New-OpenAction "YT MP3" "#ff0000" "StreamDeck-YouTube-MP3.bat"
                "4,1" = New-OpenAction "Browser Audio" "#8ecae6" "StreamDeck-Browser-Audio.bat"
            }
        }
    )
    Icon = ""
    Name = ""
}

Save-Json $recordingProfile $recordingManifest

$serviceDir = Join-Path $profilesRoot $ServiceId
New-Item -ItemType Directory -Force -Path $serviceDir | Out-Null
$serviceManifest = Join-Path $serviceDir "manifest.json"

$serviceProfile = [ordered]@{
    Controllers = @(
        [ordered]@{
            Type = "Keypad"
            Actions = [ordered]@{
                "0,0" = New-ParentAction
                "1,0" = New-OpenAction "WA Ready" "#25D366" "StreamDeck-WA-Ready.bat"
                "2,0" = New-OpenAction "Full Test" "#32d26f" "StreamDeck-Service-Full-Test.bat"
                "3,0" = New-OpenAction "Check Last" "#ffd166" "StreamDeck-Check-Last-Audio.bat"
                "4,0" = New-OpenAction "WA Group" "#25D366" "StreamDeck-Open-WhatsApp-Group.bat"
                "1,1" = New-OpenAction "Fix Routing" "#ffd166" "StreamDeck-Fix-Routing.bat"
                "2,1" = New-OpenAction "REAPER Rec" "#ff595e" "StreamDeck-Reaper-Rec.bat"
                "3,1" = New-OpenAction "REAPER Stop" "#80ed99" "StreamDeck-Reaper-Stop.bat"
                "4,1" = New-OpenAction "Open Recs" "#bde0fe" "StreamDeck-Open-Recordings.bat"
            }
        }
    )
    Icon = ""
    Name = ""
}

Save-Json $serviceProfile $serviceManifest

$zoomDir = Join-Path $profilesRoot $ZoomTestId
New-Item -ItemType Directory -Force -Path $zoomDir | Out-Null
$zoomManifest = Join-Path $zoomDir "manifest.json"

$zoomProfile = [ordered]@{
    Controllers = @(
        [ordered]@{
            Type = "Keypad"
            Actions = [ordered]@{
                "0,0" = New-ParentAction
                "1,0" = New-OpenAction "Zoom Ready" "#2d8cff" "StreamDeck-Zoom-Ready.bat"
                "2,0" = New-OpenAction "Open Zoom" "#8ecae6" "StreamDeck-Open-Zoom.bat"
                "3,0" = New-OpenAction "Open OBS" "#ff595e" "StreamDeck-Open-OBS.bat"
                "4,0" = New-OpenAction "VCam On" "#80ed99" "StreamDeck-Zoom-VCam-Start.bat"
                "0,1" = New-OpenAction "Countdown" "#00aaff" "StreamDeck-Zoom-Countdown.bat"
                "1,1" = New-OpenAction "Presenter" "#ffd166" "StreamDeck-Zoom-Presenter.bat"
                "2,1" = New-OpenAction "Fix Routing" "#ffd166" "StreamDeck-Fix-Routing.bat"
                "3,1" = New-OpenAction "OBS Start" "#ff595e" "StreamDeck-OBS-Start-Recording.bat"
                "4,1" = New-OpenAction "OBS Stop" "#ffb3c1" "StreamDeck-OBS-Stop-Recording.bat"
                "0,2" = New-OpenAction "Full Test" "#32d26f" "StreamDeck-Service-Full-Test.bat"
                "1,2" = New-OpenAction "REAPER Rec" "#ff595e" "StreamDeck-Reaper-Rec.bat"
                "2,2" = New-OpenAction "REAPER Stop" "#80ed99" "StreamDeck-Reaper-Stop.bat"
                "3,2" = New-OpenAction "VCam Off" "#ef476f" "StreamDeck-Zoom-VCam-Stop.bat"
                "4,2" = New-OpenAction "Clean Reset" "#ff9f1c" "StreamDeck-Zoom-Clean-Reset.bat"
            }
        }
    )
    Icon = ""
    Name = ""
}

Save-Json $zoomProfile $zoomManifest

Write-Host "Backed up Stream Deck profile to $backupRoot" -ForegroundColor Cyan
Write-Host "Installed Prayer Room folders while preserving the default Stream Deck buttons." -ForegroundColor Green
