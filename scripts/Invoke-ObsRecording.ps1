param(
    [ValidateSet("Start", "Stop", "Pause", "Resume", "Status")]
    [string] $Action
)

$ErrorActionPreference = "Stop"
. "$PSScriptRoot\prayer-room.config.ps1"

$configPath = Join-Path $env:APPDATA "obs-studio\plugin_config\obs-websocket\config.json"
if (-not (Test-Path -LiteralPath $configPath)) {
    & "$PSScriptRoot\Enable-ObsWebSocket.ps1"
}

$wsConfig = Get-Content -Path $configPath -Raw | ConvertFrom-Json
if (-not $wsConfig.server_enabled) {
    & "$PSScriptRoot\Enable-ObsWebSocket.ps1"
    $wsConfig = Get-Content -Path $configPath -Raw | ConvertFrom-Json
}

if (-not (Get-Process -Name "obs64" -ErrorAction SilentlyContinue)) {
    if ($Action -ne "Start") {
        throw "OBS is not running. Press Start Room or OBS Start before using OBS $Action."
    }

    $obsArgs = @(
        "--disable-shutdown-check",
        "--profile", "`"$($PrayerRoomConfig.ObsProfile)`"",
        "--collection", "`"$($PrayerRoomConfig.ObsCollection)`"",
        "--scene", "`"$($PrayerRoomConfig.ObsScene)`""
    )
    Start-Process -FilePath $PrayerRoomConfig.ObsPath -WorkingDirectory $PrayerRoomConfig.ObsWorkingDir -ArgumentList $obsArgs
    Start-Sleep -Seconds 6
}

function ConvertTo-Base64Sha256 {
    param([string] $Text)
    $bytes = [Text.Encoding]::UTF8.GetBytes($Text)
    $hash = [Security.Cryptography.SHA256]::Create().ComputeHash($bytes)
    [Convert]::ToBase64String($hash)
}

function Receive-WebSocketText {
    param([Net.WebSockets.ClientWebSocket] $Socket)
    $buffer = New-Object byte[] 8192
    $stream = New-Object System.IO.MemoryStream
    do {
        $segment = [ArraySegment[byte]]::new($buffer)
        $result = $Socket.ReceiveAsync($segment, [Threading.CancellationToken]::None).GetAwaiter().GetResult()
        if ($result.MessageType -eq [Net.WebSockets.WebSocketMessageType]::Close) {
            throw "OBS WebSocket closed the connection."
        }
        $stream.Write($buffer, 0, $result.Count)
    } while (-not $result.EndOfMessage)
    [Text.Encoding]::UTF8.GetString($stream.ToArray())
}

function Send-WebSocketJson {
    param(
        [Net.WebSockets.ClientWebSocket] $Socket,
        [object] $Payload
    )
    $json = $Payload | ConvertTo-Json -Depth 20 -Compress
    $bytes = [Text.Encoding]::UTF8.GetBytes($json)
    [void] $Socket.SendAsync([ArraySegment[byte]]::new($bytes), [Net.WebSockets.WebSocketMessageType]::Text, $true, [Threading.CancellationToken]::None).GetAwaiter().GetResult()
}

$port = if ($wsConfig.server_port) { [int] $wsConfig.server_port } else { 4455 }
$password = [string] $wsConfig.server_password
$uri = [Uri] "ws://127.0.0.1:$port"
$socket = [Net.WebSockets.ClientWebSocket]::new()

try {
    [void] $socket.ConnectAsync($uri, [Threading.CancellationToken]::None).GetAwaiter().GetResult()
    $hello = Receive-WebSocketText $socket | ConvertFrom-Json
    $identify = [ordered]@{
        op = 1
        d = [ordered]@{
            rpcVersion = 1
        }
    }

    if ($hello.d.authentication) {
        $secret = ConvertTo-Base64Sha256 ($password + $hello.d.authentication.salt)
        $auth = ConvertTo-Base64Sha256 ($secret + $hello.d.authentication.challenge)
        $identify.d.authentication = $auth
    }

    Send-WebSocketJson $socket $identify
    $identified = Receive-WebSocketText $socket | ConvertFrom-Json
    if ($identified.op -ne 2) {
        throw "OBS WebSocket did not accept the connection."
    }

    function Invoke-ObsRequest {
        param(
            [string] $RequestType,
            [object] $RequestData = $null
        )

        $requestId = [guid]::NewGuid().ToString()
        $payload = [ordered]@{
            op = 6
            d = [ordered]@{
                requestType = $RequestType
                requestId = $requestId
            }
        }

        if ($null -ne $RequestData) {
            $payload.d.requestData = $RequestData
        }

        Send-WebSocketJson $socket $payload

        while ($true) {
            $message = Receive-WebSocketText $socket | ConvertFrom-Json
            if ($message.op -eq 7 -and $message.d.requestId -eq $requestId) {
                return $message
            }
        }
    }

    $statusResponse = Invoke-ObsRequest -RequestType "GetRecordStatus"
    if (-not $statusResponse.d.requestStatus.result) {
        throw "OBS GetRecordStatus failed: $($statusResponse.d.requestStatus.comment)"
    }

    $recording = [bool] $statusResponse.d.responseData.outputActive
    $paused = [bool] $statusResponse.d.responseData.outputPaused

    if ($Action -eq "Status") {
        if ($recording -and $paused) {
            Write-Host "OBS recording status: paused." -ForegroundColor Yellow
        } elseif ($recording) {
            Write-Host "OBS recording status: recording." -ForegroundColor Green
        } else {
            Write-Host "OBS recording status: stopped." -ForegroundColor Yellow
        }
        return
    }

    if ($Action -eq "Start" -and $recording) {
        Write-Host "OBS is already recording." -ForegroundColor Yellow
        return
    }
    if ($Action -eq "Stop" -and -not $recording) {
        Write-Host "OBS is already stopped." -ForegroundColor Yellow
        return
    }
    if ($Action -eq "Pause" -and -not $recording) {
        Write-Host "OBS is not recording, so there is nothing to pause." -ForegroundColor Yellow
        return
    }
    if ($Action -eq "Pause" -and $paused) {
        Write-Host "OBS recording is already paused." -ForegroundColor Yellow
        return
    }
    if ($Action -eq "Resume" -and -not $recording) {
        Write-Host "OBS is not recording, so there is nothing to resume." -ForegroundColor Yellow
        return
    }
    if ($Action -eq "Resume" -and -not $paused) {
        Write-Host "OBS recording is already running." -ForegroundColor Yellow
        return
    }

    $requestType = switch ($Action) {
        "Start" { "StartRecord" }
        "Stop" { "StopRecord" }
        "Pause" { "PauseRecord" }
        "Resume" { "ResumeRecord" }
    }
    $response = Invoke-ObsRequest -RequestType $requestType
    if (-not $response.d.requestStatus.result) {
        throw "OBS $requestType failed: $($response.d.requestStatus.comment)"
    }

    Write-Host "OBS recording $Action completed." -ForegroundColor Green
} finally {
    $socket.Dispose()
}
