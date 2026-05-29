$ErrorActionPreference = "Stop"
. "$PSScriptRoot\prayer-room.config.ps1"

$announcementFolder = $PrayerRoomConfig.AnnouncementFolder
New-Item -ItemType Directory -Force -Path $announcementFolder | Out-Null

Add-Type -AssemblyName System.Speech

function Select-FrenchVoiceIfAvailable {
    param([System.Speech.Synthesis.SpeechSynthesizer] $Speaker)

    $frenchVoice = $Speaker.GetInstalledVoices() |
        Where-Object {
            $_.Enabled -and (
                $_.VoiceInfo.Culture.Name -like "fr*" -or
                $_.VoiceInfo.Name -like "*French*" -or
                $_.VoiceInfo.Name -like "*France*"
            )
        } |
        Select-Object -First 1

    if ($null -ne $frenchVoice) {
        $Speaker.SelectVoice($frenchVoice.VoiceInfo.Name)
        return $frenchVoice.VoiceInfo.Name
    }

    return $Speaker.Voice.Name
}

$announcements = @(
    @{
        File = "service-starts-in-30-minutes.wav"
        Text = "Bonjour Le Cri du Soir. Le service de priere commencera dans trente minutes."
    },
    @{
        File = "service-starts-in-20-minutes.wav"
        Text = "Bonjour Le Cri du Soir. Le service de priere commencera dans vingt minutes."
    },
    @{
        File = "service-starts-in-10-minutes.wav"
        Text = "Bonjour Le Cri du Soir. Le service de priere commencera dans dix minutes."
    },
    @{
        File = "service-starts-now.wav"
        Text = "Bonjour Le Cri du Soir. Le service de priere commence maintenant."
    }
)

function New-RecorderIdleFile {
    param([string] $Path)

    $speaker = New-Object System.Speech.Synthesis.SpeechSynthesizer
    try {
        $speaker.Volume = 1
        $speaker.SetOutputToWaveFile($Path)
        $speaker.Speak("pause")
        Write-Host "Created recorder idle file: $Path"
    } finally {
        $speaker.Dispose()
    }
}

$idlePath = Join-Path $announcementFolder "recorder-idle-valid.wav"
$idleFile = Get-Item -LiteralPath $idlePath -ErrorAction SilentlyContinue
if ($null -eq $idleFile -or $idleFile.Length -lt 10000) {
    New-RecorderIdleFile -Path $idlePath
}

foreach ($announcement in $announcements) {
    $path = Join-Path $announcementFolder $announcement.File
    $tempPath = Join-Path $announcementFolder "$($announcement.File).tmp"
    $speaker = New-Object System.Speech.Synthesis.SpeechSynthesizer
    try {
        $voiceName = Select-FrenchVoiceIfAvailable -Speaker $speaker
        $speaker.Rate = -1
        $speaker.Volume = 100
        $speaker.SetOutputToWaveFile($tempPath)
        $speaker.Speak($announcement.Text)
        $speaker.SetOutputToNull()
        Remove-Item -LiteralPath $path -Force -ErrorAction SilentlyContinue
        Move-Item -LiteralPath $tempPath -Destination $path -Force
        Write-Host "Created announcement: $path"
        Write-Host "Voice used: $voiceName"
    } finally {
        $speaker.Dispose()
        Remove-Item -LiteralPath $tempPath -Force -ErrorAction SilentlyContinue
    }
}
