param(
    [ValidateSet("Today", "Lundi", "Mardi", "Mercredi", "Jeudi", "Vendredi")]
    [string] $Day = "Today",
    [int] $CountdownMinutes = 10
)

$ErrorActionPreference = "Stop"
. "$PSScriptRoot\prayer-room.config.ps1"

function New-GuidString {
    ([guid]::NewGuid()).ToString()
}

function Get-ServiceDayName {
    param([string] $RequestedDay)

    if ($RequestedDay -ne "Today") {
        return $RequestedDay.ToLowerInvariant()
    }

    switch ((Get-Date).DayOfWeek) {
        "Monday" { "lundi" }
        "Tuesday" { "mardi" }
        "Wednesday" { "mercredi" }
        "Thursday" { "jeudi" }
        "Friday" { "vendredi" }
        default { "lundi" }
    }
}

function New-SceneItem {
    param(
        [string] $Name,
        [string] $SourceUuid,
        [int] $Id
    )

    [ordered]@{
        name = $Name
        source_uuid = $SourceUuid
        visible = $true
        locked = $false
        rot = 0.0
        align = 5
        bounds_type = 2
        bounds_align = 5
        bounds_crop = $false
        crop_left = 0
        crop_top = 0
        crop_right = 0
        crop_bottom = 0
        id = $Id
        group_item_backup = $false
        pos = @{ x = 0.0; y = 0.0 }
        scale = @{ x = 1.0; y = 1.0 }
        bounds = @{ x = 1920.0; y = 1080.0 }
        scale_filter = "lanczos"
        blend_method = "default"
        blend_type = "normal"
        show_transition = @{ duration = 0 }
        hide_transition = @{ duration = 0 }
        private_settings = @{}
    }
}

function New-ObsScene {
    param(
        [string] $Name,
        [string] $SceneUuid,
        [array] $Items
    )

    [ordered]@{
        prev_ver = 520093699
        name = $Name
        uuid = $SceneUuid
        id = "scene"
        versioned_id = "scene"
        settings = [ordered]@{
            id_counter = $Items.Count
            custom_size = $false
            items = $Items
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
}

$sceneFile = Join-Path $env:APPDATA "obs-studio\basic\scenes\$($PrayerRoomConfig.ObsCollection).json"
if (-not (Test-Path -LiteralPath $sceneFile)) {
    & "$PSScriptRoot\Install-OBS-PrayerRoom.ps1"
}

$serviceDay = Get-ServiceDayName -RequestedDay $Day
$presenterPath = Join-Path $PrayerRoomConfig.DailyPresenterFolder "$serviceDay.png"
if (-not (Test-Path -LiteralPath $presenterPath)) {
    throw "Daily Zoom presenter was not found: $presenterPath"
}

$countdownPath = Join-Path (Split-Path -Parent $PSScriptRoot) "assets\zoom-countdown.html"
if (-not (Test-Path -LiteralPath $countdownPath)) {
    throw "Zoom countdown HTML was not found: $countdownPath"
}

$sceneCollection = Get-Content -LiteralPath $sceneFile -Raw | ConvertFrom-Json
$audioSource = $sceneCollection.sources | Where-Object { $_.name -eq "Voicemeeter B1 Recording Mix" } | Select-Object -First 1
if (-not $audioSource) {
    throw "Could not find OBS audio source 'Voicemeeter B1 Recording Mix'."
}

$removeNames = @(
    $PrayerRoomConfig.ZoomCountdownScene,
    $PrayerRoomConfig.ZoomPresenterScene,
    "Zoom Countdown Browser",
    "Zoom Daily Presenter Image"
)
$sceneCollection.sources = @($sceneCollection.sources | Where-Object { $removeNames -notcontains $_.name })
$sceneCollection.scene_order = @($sceneCollection.scene_order | Where-Object { $removeNames -notcontains $_.name })

$countdownSceneUuid = New-GuidString
$presenterSceneUuid = New-GuidString
$countdownSourceUuid = New-GuidString
$presenterSourceUuid = New-GuidString

$countdownUrl = [Uri]::new($countdownPath).AbsoluteUri + "?minutes=$CountdownMinutes"

$countdownSource = [ordered]@{
    prev_ver = 520093699
    name = "Zoom Countdown Browser"
    uuid = $countdownSourceUuid
    id = "browser_source"
    versioned_id = "browser_source"
    settings = [ordered]@{
        url = $countdownUrl
        width = 1920
        height = 1080
        fps = 30
        reroute_audio = $false
        restart_when_active = $true
        shutdown = $true
        css = ""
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

$presenterSource = [ordered]@{
    prev_ver = 520093699
    name = "Zoom Daily Presenter Image"
    uuid = $presenterSourceUuid
    id = "image_source"
    versioned_id = "image_source"
    settings = @{ file = $presenterPath }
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

$countdownScene = New-ObsScene `
    -Name $PrayerRoomConfig.ZoomCountdownScene `
    -SceneUuid $countdownSceneUuid `
    -Items @(
        (New-SceneItem -Name "Zoom Countdown Browser" -SourceUuid $countdownSourceUuid -Id 1),
        (New-SceneItem -Name "Voicemeeter B1 Recording Mix" -SourceUuid $audioSource.uuid -Id 2)
    )

$presenterScene = New-ObsScene `
    -Name $PrayerRoomConfig.ZoomPresenterScene `
    -SceneUuid $presenterSceneUuid `
    -Items @(
        (New-SceneItem -Name "Zoom Daily Presenter Image" -SourceUuid $presenterSourceUuid -Id 1),
        (New-SceneItem -Name "Voicemeeter B1 Recording Mix" -SourceUuid $audioSource.uuid -Id 2)
    )

$sceneCollection.sources += @($countdownSource, $presenterSource, $countdownScene, $presenterScene)
$sceneCollection.scene_order += @(
    @{ name = $PrayerRoomConfig.ZoomCountdownScene },
    @{ name = $PrayerRoomConfig.ZoomPresenterScene }
)
$sceneCollection.current_scene = $PrayerRoomConfig.ZoomCountdownScene
$sceneCollection.current_program_scene = $PrayerRoomConfig.ZoomCountdownScene
$sceneCollection."virtual-camera" = @{ type2 = 3 }

$sceneCollection | ConvertTo-Json -Depth 30 | Set-Content -LiteralPath $sceneFile -Encoding UTF8

Write-Host "Installed OBS Zoom scenes." -ForegroundColor Green
Write-Host "Countdown scene: $($PrayerRoomConfig.ZoomCountdownScene)"
Write-Host "Presenter scene: $($PrayerRoomConfig.ZoomPresenterScene)"
Write-Host "Presenter day: $serviceDay"
Write-Host "Presenter file: $presenterPath"
