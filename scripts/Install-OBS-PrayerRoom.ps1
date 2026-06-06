$ErrorActionPreference = "Stop"
. "$PSScriptRoot\prayer-room.config.ps1"

function Get-AudioCaptureEndpointIdByName {
    param([string] $FriendlyName)

    $captureRoot = "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\MMDevices\Audio\Capture"
    $endpoint = Get-ChildItem $captureRoot | ForEach-Object {
        $propertiesPath = Join-Path $_.PSPath "Properties"
        $properties = Get-ItemProperty -Path $propertiesPath -ErrorAction SilentlyContinue
        [PSCustomObject]@{
            Id = $_.PSChildName
            Name = $properties.'{a45c254e-df1c-4efd-8020-67d146a850e0},2'
        }
    } | Where-Object { $_.Name -eq $FriendlyName } | Select-Object -First 1

    if (-not $endpoint) {
        throw "Could not find capture endpoint named '$FriendlyName'. Run Check-PrayerRoom.ps1 and confirm Voicemeeter is installed."
    }

    "{0.0.1.00000000}.$($endpoint.Id)"
}

function New-GuidString {
    ([guid]::NewGuid()).ToString()
}

$obsRoot = Join-Path $env:APPDATA "obs-studio"
$profileDir = Join-Path $obsRoot "basic\profiles\$($PrayerRoomConfig.ObsProfile)"
$sceneFile = Join-Path $obsRoot "basic\scenes\$($PrayerRoomConfig.ObsCollection).json"
$recordingDir = Join-Path $env:USERPROFILE "Videos\Prayer Room Recordings"

New-Item -ItemType Directory -Force -Path $profileDir | Out-Null
New-Item -ItemType Directory -Force -Path (Split-Path $sceneFile) | Out-Null
New-Item -ItemType Directory -Force -Path $recordingDir | Out-Null

$b1DeviceId = Get-AudioCaptureEndpointIdByName "Voicemeeter Out B1"

$basicIni = @"
[General]
Name=$($PrayerRoomConfig.ObsProfile)

[Output]
Mode=Simple
FilenameFormatting=%CCYY-%MM-%DD %hh-%mm-%ss Prayer Room
DelayEnable=false
DelaySec=20
DelayPreserve=true
Reconnect=true
RetryDelay=2
MaxRetries=25
BindIP=default
IPFamily=IPv4+IPv6
NewSocketLoopEnable=false
LowLatencyEnable=false

[SimpleOutput]
FilePath=$($recordingDir.Replace('\', '\\'))
RecFormat2=mkv
VBitrate=2500
ABitrate=160
UseAdvanced=false
Preset=veryfast
NVENCPreset2=p5
RecQuality=Stream
RecRB=false
RecRBTime=20
RecRBSize=512
RecRBPrefix=Replay
StreamAudioEncoder=aac
RecAudioEncoder=aac
RecTracks=1
StreamEncoder=x264
RecEncoder=x264

[AdvOut]
RecType=Standard
RecFilePath=$($recordingDir.Replace('\', '\\'))
RecFormat2=mkv
RecTracks=1
RecEncoder=none
Track1Bitrate=160
RecAudioEncoder=ffmpeg_aac

[Video]
BaseCX=1920
BaseCY=1080
OutputCX=1280
OutputCY=720
FPSType=0
FPSCommon=30
FPSInt=30
FPSNum=30
FPSDen=1
ScaleType=bicubic
ColorFormat=NV12
ColorSpace=709
ColorRange=Partial
SdrWhiteLevel=300
HdrNominalPeakLevel=1000

[Audio]
SampleRate=48000
ChannelSetup=Stereo
MeterDecayRate=23.53
PeakMeterType=0
"@

Set-Content -LiteralPath (Join-Path $profileDir "basic.ini") -Value $basicIni -Encoding UTF8

$sceneUuid = New-GuidString
$presenterUuid = New-GuidString
$audioUuid = New-GuidString
$textUuid = New-GuidString

function New-PrayerRoomObsAudioFilters {
    @(
        [ordered]@{
            prev_ver = 520093699
            name = "Prayer Room Gentle Compressor"
            uuid = New-GuidString
            id = "compressor_filter"
            versioned_id = "compressor_filter"
            settings = [ordered]@{
                ratio = 2.5
                threshold = -18.0
                attack_time = 6
                release_time = 120
                output_gain = 0.0
            }
            mixers = 0
            sync = 0
            flags = 0
            volume = 1.0
            balance = 0.5
            enabled = $true
            muted = $false
            hotkeys = @{}
            deinterlace_mode = 0
            deinterlace_field_order = 0
            monitoring_type = 0
            private_settings = @{}
        },
        [ordered]@{
            prev_ver = 520093699
            name = "Prayer Room Safety Limiter"
            uuid = New-GuidString
            id = "limiter_filter"
            versioned_id = "limiter_filter"
            settings = [ordered]@{
                threshold = -2.0
                release_time = 60
            }
            mixers = 0
            sync = 0
            flags = 0
            volume = 1.0
            balance = 0.5
            enabled = $true
            muted = $false
            hotkeys = @{}
            deinterlace_mode = 0
            deinterlace_field_order = 0
            monitoring_type = 0
            private_settings = @{}
        }
    )
}

$hasPresenterImage = -not [string]::IsNullOrWhiteSpace($PrayerRoomConfig.PresenterImagePath) -and
    (Test-Path -LiteralPath $PrayerRoomConfig.PresenterImagePath)

$sceneCollection = [ordered]@{
    current_scene = "Prayer Room"
    current_program_scene = "Prayer Room"
    scene_order = @(@{ name = "Prayer Room" })
    name = $PrayerRoomConfig.ObsCollection
    sources = @(
        [ordered]@{
            prev_ver = 520093699
            name = "Prayer Room"
            uuid = $sceneUuid
            id = "scene"
            versioned_id = "scene"
            settings = [ordered]@{
                id_counter = 3
                custom_size = $false
                items = @(
                    [ordered]@{
                        name = "Presenter Welcome Image"
                        source_uuid = $presenterUuid
                        visible = $hasPresenterImage
                        locked = $false
                        rot = 0.0
                        align = 5
                        bounds_type = 0
                        bounds_align = 0
                        bounds_crop = $false
                        crop_left = 0
                        crop_top = 0
                        crop_right = 0
                        crop_bottom = 0
                        id = 1
                        group_item_backup = $false
                        pos = @{ x = 130.0; y = 0.0 }
                        scale = @{ x = 1.253; y = 1.253 }
                        bounds = @{ x = 0.0; y = 0.0 }
                        scale_filter = "lanczos"
                        blend_method = "default"
                        blend_type = "normal"
                        show_transition = @{ duration = 0 }
                        hide_transition = @{ duration = 0 }
                        private_settings = @{}
                    },
                    [ordered]@{
                        name = "Voicemeeter B1 Recording Mix"
                        source_uuid = $audioUuid
                        visible = $true
                        locked = $false
                        rot = 0.0
                        align = 5
                        bounds_type = 0
                        bounds_align = 0
                        bounds_crop = $false
                        crop_left = 0
                        crop_top = 0
                        crop_right = 0
                        crop_bottom = 0
                        id = 2
                        group_item_backup = $false
                        pos = @{ x = 0.0; y = 0.0 }
                        scale = @{ x = 1.0; y = 1.0 }
                        bounds = @{ x = 0.0; y = 0.0 }
                        scale_filter = "disable"
                        blend_method = "default"
                        blend_type = "normal"
                        show_transition = @{ duration = 0 }
                        hide_transition = @{ duration = 0 }
                        private_settings = @{}
                    },
                    [ordered]@{
                        name = "Prayer Room Label"
                        source_uuid = $textUuid
                        visible = -not $hasPresenterImage
                        locked = $false
                        rot = 0.0
                        align = 5
                        bounds_type = 0
                        bounds_align = 0
                        bounds_crop = $false
                        crop_left = 0
                        crop_top = 0
                        crop_right = 0
                        crop_bottom = 0
                        id = 3
                        group_item_backup = $false
                        pos = @{ x = 60.0; y = 60.0 }
                        scale = @{ x = 1.0; y = 1.0 }
                        bounds = @{ x = 0.0; y = 0.0 }
                        scale_filter = "disable"
                        blend_method = "default"
                        blend_type = "normal"
                        show_transition = @{ duration = 0 }
                        hide_transition = @{ duration = 0 }
                        private_settings = @{}
                    }
                )
            }
            mixers = 0
            sync = 0
            flags = 0
            volume = 1.0
            balance = 0.5
            enabled = $true
            muted = $false
            hotkeys = @{}
            deinterlace_mode = 0
            deinterlace_field_order = 0
            monitoring_type = 0
            private_settings = @{}
        },
        [ordered]@{
            prev_ver = 520093699
            name = "Presenter Welcome Image"
            uuid = $presenterUuid
            id = "image_source"
            versioned_id = "image_source"
            settings = @{ file = $PrayerRoomConfig.PresenterImagePath }
            mixers = 0
            sync = 0
            flags = 0
            volume = 1.0
            balance = 0.5
            enabled = $hasPresenterImage
            muted = $false
            hotkeys = @{}
            deinterlace_mode = 0
            deinterlace_field_order = 0
            monitoring_type = 0
            private_settings = @{}
            filters = New-PrayerRoomObsAudioFilters
        },
        [ordered]@{
            prev_ver = 520093699
            name = "Voicemeeter B1 Recording Mix"
            uuid = $audioUuid
            id = "wasapi_input_capture"
            versioned_id = "wasapi_input_capture"
            settings = @{ device_id = $b1DeviceId }
            mixers = 1
            sync = 0
            flags = 2
            volume = 1.0
            balance = 0.5
            enabled = $true
            muted = $false
            hotkeys = @{}
            deinterlace_mode = 0
            deinterlace_field_order = 0
            monitoring_type = 0
            private_settings = @{}
        },
        [ordered]@{
            prev_ver = 520093699
            name = "Prayer Room Label"
            uuid = $textUuid
            id = "text_gdiplus_v3"
            versioned_id = "text_gdiplus_v3"
            settings = [ordered]@{
                text = "Le Cri du Soir - Prayer Room"
                font = @{ face = "Arial"; size = 48; style = "Bold"; flags = 1 }
                color = 4294967295
                bk_color = 0
                outline = $true
                outline_size = 3
                outline_color = 4278190080
            }
            mixers = 0
            sync = 0
            flags = 0
            volume = 1.0
            balance = 0.5
            enabled = $true
            muted = $false
            hotkeys = @{}
            deinterlace_mode = 0
            deinterlace_field_order = 0
            monitoring_type = 0
            private_settings = @{}
        }
    )
    groups = @()
    quick_transitions = @(
        @{ name = "Cut"; duration = 300; hotkeys = @(); id = 1; fade_to_black = $false }
        @{ name = "Fade"; duration = 300; hotkeys = @(); id = 2; fade_to_black = $false }
    )
    transitions = @()
    saved_projectors = @()
    current_transition = "Fade"
    transition_duration = 300
    preview_locked = $false
    scaling_enabled = $false
    scaling_level = 0
    scaling_off_x = 0.0
    scaling_off_y = 0.0
    "virtual-camera" = @{ type2 = 3 }
    modules = @{}
    resolution = @{ x = 1920; y = 1080 }
}

$sceneCollection | ConvertTo-Json -Depth 20 | Set-Content -LiteralPath $sceneFile -Encoding UTF8

Write-Host "Installed OBS Prayer Room profile: $profileDir" -ForegroundColor Green
Write-Host "Installed OBS Prayer Room scene collection: $sceneFile" -ForegroundColor Green
Write-Host "Recording folder: $recordingDir"
Write-Host "OBS audio source uses: Voicemeeter Out B1 ($b1DeviceId)"
