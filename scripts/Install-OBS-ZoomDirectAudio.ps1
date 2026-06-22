$ErrorActionPreference = "Stop"
. "$PSScriptRoot\prayer-room.config.ps1"

$obsProfile = Join-Path $env:APPDATA "obs-studio\basic\profiles\$($PrayerRoomConfig.ObsProfile)\basic.ini"
$sceneFile = Join-Path $env:APPDATA "obs-studio\basic\scenes\$($PrayerRoomConfig.ObsCollection).json"

if (-not (Test-Path -LiteralPath $obsProfile)) {
    throw "OBS profile was not found: $obsProfile"
}
if (-not (Test-Path -LiteralPath $sceneFile)) {
    throw "OBS scene collection was not found: $sceneFile"
}

$musicFile = Get-ChildItem -LiteralPath $PrayerRoomConfig.ZoomCountdownMusicFolder -File -ErrorAction Stop |
    Where-Object { $_.Extension -in ".mp3", ".wav", ".m4a", ".aac", ".flac" } |
    Sort-Object Name |
    Select-Object -First 1
if (-not $musicFile) {
    throw "No countdown music file found in $($PrayerRoomConfig.ZoomCountdownMusicFolder)"
}

$ini = Get-Content -LiteralPath $obsProfile -Raw
if ($ini -notmatch "(?m)^\[Audio\]") {
    $ini += "`r`n[Audio]`r`n"
}
if ($ini -match "(?m)^MonitoringDeviceId=") {
    $ini = $ini -replace "(?m)^MonitoringDeviceId=.*$", "MonitoringDeviceId=$($PrayerRoomConfig.ObsZoomMonitorDeviceId)"
} else {
    $ini = $ini -replace "(?m)^\[Audio\]\s*", "[Audio]`r`nMonitoringDeviceId=$($PrayerRoomConfig.ObsZoomMonitorDeviceId)`r`n"
}
if ($ini -match "(?m)^MonitoringDeviceName=") {
    $ini = $ini -replace "(?m)^MonitoringDeviceName=.*$", "MonitoringDeviceName=$($PrayerRoomConfig.ObsZoomMonitorDeviceName)"
} else {
    $ini = $ini -replace "(?m)^\[Audio\]\s*", "[Audio]`r`nMonitoringDeviceName=$($PrayerRoomConfig.ObsZoomMonitorDeviceName)`r`n"
}
Set-Content -LiteralPath $obsProfile -Value $ini -Encoding ASCII

$scene = Get-Content -LiteralPath $sceneFile -Raw | ConvertFrom-Json

function New-ObsSource {
    param(
        [string] $Name,
        [string] $Id,
        [hashtable] $Settings,
        [int] $Mixers,
        [double] $Volume,
        [int] $MonitoringType
    )

    [ordered]@{
        prev_ver = 536936450
        name = $Name
        uuid = ([guid]::NewGuid().ToString())
        id = $Id
        versioned_id = $Id
        settings = $Settings
        mixers = $Mixers
        sync = 0
        flags = 0
        volume = $Volume
        balance = 0.5
        enabled = $true
        muted = $false
        hotkeys = [ordered]@{}
        deinterlace_mode = 0
        deinterlace_field_order = 0
        monitoring_type = $MonitoringType
        private_settings = [ordered]@{}
    }
}

function Ensure-Source {
    param($NewSource)

    $existing = $scene.sources | Where-Object { $_.name -eq $NewSource.name } | Select-Object -First 1
    if ($existing) {
        $existing.id = $NewSource.id
        $existing.versioned_id = $NewSource.versioned_id
        $existing.settings = $NewSource.settings
        $existing.mixers = $NewSource.mixers
        $existing.volume = $NewSource.volume
        $existing.monitoring_type = $NewSource.monitoring_type
        return $existing
    }

    $scene.sources += $NewSource
    return $NewSource
}

function Ensure-SceneItem {
    param(
        [string] $SceneName,
        $Source
    )

    $sceneSource = $scene.sources | Where-Object { $_.name -eq $SceneName -and $_.id -eq "scene" } | Select-Object -First 1
    if (-not $sceneSource) {
        throw "OBS scene not found: $SceneName"
    }

    $items = @($sceneSource.settings.items)
    if ($items | Where-Object { $_.name -eq $Source.name }) {
        return
    }

    $maxId = 0
    foreach ($item in $items) {
        if ($item.id -gt $maxId) { $maxId = [int] $item.id }
    }

    $sceneSource.settings.id_counter = [Math]::Max([int] $sceneSource.settings.id_counter, $maxId + 1)
    $sceneSource.settings.items += [ordered]@{
        name = $Source.name
        source_uuid = $Source.uuid
        visible = $true
        locked = $true
        rot = 0
        align = 5
        bounds_type = 0
        bounds_align = 0
        bounds_crop = $false
        crop_left = 0
        crop_top = 0
        crop_right = 0
        crop_bottom = 0
        id = $maxId + 1
        group_item_backup = $false
        pos = [ordered]@{ x = 0; y = 0 }
        scale = [ordered]@{ x = 1; y = 1 }
        bounds = [ordered]@{ x = 0; y = 0 }
        scale_filter = "disable"
        blend_method = "default"
        blend_type = "normal"
        show_transition = [ordered]@{ duration = 0 }
        hide_transition = [ordered]@{ duration = 0 }
        private_settings = [ordered]@{}
    }
}

$musicSource = Ensure-Source (New-ObsSource `
    -Name "Zoom OBS Countdown Music" `
    -Id "ffmpeg_source" `
    -Settings @{ local_file = $musicFile.FullName; looping = $true; restart_on_activate = $true } `
    -Mixers 1 `
    -Volume 0.45 `
    -MonitoringType 2)

$micSource = Ensure-Source (New-ObsSource `
    -Name "Zoom OBS SM58 Send" `
    -Id "wasapi_input_capture" `
    -Settings @{ device_id = $PrayerRoomConfig.ObsZoomSm58DeviceId } `
    -Mixers 0 `
    -Volume 1.0 `
    -MonitoringType 1)

Ensure-SceneItem -SceneName $PrayerRoomConfig.ZoomCountdownScene -Source $musicSource
Ensure-SceneItem -SceneName $PrayerRoomConfig.ZoomCountdownScene -Source $micSource
Ensure-SceneItem -SceneName $PrayerRoomConfig.ZoomPresenterScene -Source $micSource

$scene | ConvertTo-Json -Depth 30 | Set-Content -LiteralPath $sceneFile -Encoding UTF8

Write-Host "OBS Zoom direct audio installed." -ForegroundColor Green
Write-Host "OBS monitoring device: $($PrayerRoomConfig.ObsZoomMonitorDeviceName)"
Write-Host "Zoom microphone should be: $($PrayerRoomConfig.ZoomObsMicDeviceName)"
Write-Host "Countdown music source: $($musicFile.FullName)"
