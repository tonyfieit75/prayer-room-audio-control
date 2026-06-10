$ErrorActionPreference = "Stop"

$configDir = Join-Path $env:APPDATA "obs-studio\plugin_config\obs-websocket"
$configPath = Join-Path $configDir "config.json"

New-Item -ItemType Directory -Force -Path $configDir | Out-Null

if (Test-Path -LiteralPath $configPath) {
    $config = Get-Content -Path $configPath -Raw | ConvertFrom-Json
} else {
    $config = [pscustomobject]@{
        alerts_enabled = $false
        auth_required = $true
        first_load = $false
        server_enabled = $true
        server_password = "prayer-room"
        server_port = 4455
    }
}

$config.server_enabled = $true
if (-not $config.server_port) {
    $config | Add-Member -NotePropertyName server_port -NotePropertyValue 4455 -Force
}
if (-not $config.server_password) {
    $config | Add-Member -NotePropertyName server_password -NotePropertyValue "prayer-room" -Force
}
if ($null -eq $config.auth_required) {
    $config | Add-Member -NotePropertyName auth_required -NotePropertyValue $true -Force
}

$config | ConvertTo-Json -Depth 10 | Set-Content -Path $configPath -Encoding UTF8
Write-Host "OBS WebSocket enabled on port $($config.server_port)." -ForegroundColor Green
