param(
    [ValidateSet("Countdown", "Presenter", "StartVirtualCamera", "StopVirtualCamera", "Status")]
    [string] $Action = "Countdown"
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
    & "$PSScriptRoot\Open-ZoomObsPresenter.ps1"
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
    [void] $Socket.SendAsync(
        [ArraySegment[byte]]::new($bytes),
        [Net.WebSockets.WebSocketMessageType]::Text,
        $true,
        [Threading.CancellationToken]::None
    ).GetAwaiter().GetResult()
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

        for ($attempt = 1; $attempt -le 12; $attempt++) {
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
                    if ($message.d.requestStatus.result) {
                        return $message.d.responseData
                    }

                    $comment = [string] $message.d.requestStatus.comment
                    if ($comment -match "not ready|currently busy|not available" -and $attempt -lt 12) {
                        Write-Host "OBS is not ready for $RequestType yet. Retry $attempt/12..." -ForegroundColor Yellow
                        Start-Sleep -Seconds 2
                        break
                    }

                    throw "OBS $RequestType failed: $comment"
                }
            }
        }

        throw "OBS $RequestType failed because OBS did not become ready."
    }

    switch ($Action) {
        "Countdown" {
            Invoke-ObsRequest "SetCurrentProgramScene" @{ sceneName = $PrayerRoomConfig.ZoomCountdownScene } | Out-Null
            Write-Host "OBS is showing Zoom countdown." -ForegroundColor Green
        }
        "Presenter" {
            Invoke-ObsRequest "SetCurrentProgramScene" @{ sceneName = $PrayerRoomConfig.ZoomPresenterScene } | Out-Null
            Write-Host "OBS is showing the daily Zoom presenter." -ForegroundColor Green
        }
        "StartVirtualCamera" {
            $status = Invoke-ObsRequest "GetVirtualCamStatus"
            if ($status.outputActive) {
                Write-Host "OBS Virtual Camera is already running." -ForegroundColor Yellow
            } else {
                Invoke-ObsRequest "StartVirtualCam" | Out-Null
                Write-Host "OBS Virtual Camera started." -ForegroundColor Green
            }
        }
        "StopVirtualCamera" {
            $status = Invoke-ObsRequest "GetVirtualCamStatus"
            if (-not $status.outputActive) {
                Write-Host "OBS Virtual Camera is already stopped." -ForegroundColor Yellow
            } else {
                Invoke-ObsRequest "StopVirtualCam" | Out-Null
                Write-Host "OBS Virtual Camera stopped." -ForegroundColor Green
            }
        }
        "Status" {
            $scene = Invoke-ObsRequest "GetCurrentProgramScene"
            $vcam = Invoke-ObsRequest "GetVirtualCamStatus"
            Write-Host "OBS scene: $($scene.currentProgramSceneName)"
            Write-Host "OBS Virtual Camera active: $($vcam.outputActive)"
        }
    }
} finally {
    $socket.Dispose()
}
