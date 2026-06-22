param(
    [switch] $NoLaunch
)

$ErrorActionPreference = "Stop"
. "$PSScriptRoot\prayer-room.config.ps1"

if (-not (Test-Path -LiteralPath $PrayerRoomConfig.ReaperPath)) {
    throw "REAPER was not found at $($PrayerRoomConfig.ReaperPath)"
}

$projectFolder = Join-Path $PSScriptRoot "..\programs\reaper-backup"
$recordingFolder = $PrayerRoomConfig.ReaperBackupFolder
$projectPath = Join-Path $projectFolder "Prayer Room REAPER Backup.rpp"

New-Item -ItemType Directory -Force -Path $projectFolder | Out-Null
New-Item -ItemType Directory -Force -Path $recordingFolder | Out-Null

function New-ReaperGuid {
    return "{" + ([guid]::NewGuid().ToString().ToUpperInvariant()) + "}"
}

function New-ReaperTrack {
    param(
        [string] $Name,
        [int] $InputNumber,
        [string] $Color
    )

    $trackId = New-ReaperGuid
    @"
  <TRACK $trackId
    NAME "$Name"
    PEAKCOL $Color
    BEAT -1
    AUTOMODE 0
    PANLAWFLAGS 3
    VOLPAN 1 0 -1 -1 1
    MUTESOLO 0 0 0
    IPHASE 0
    PLAYOFFS 0 1
    ISBUS 0 0
    BUSCOMP 0 0 0 0 0
    SHOWINMIX 1 0.6667 0.5 1 0.5 0 0 0
    FIXEDLANES 9 0 0 0 0
    SEL 0
    REC $InputNumber 1 0 0 0 0 0 0
    VU 64
    TRACKHEIGHT 0 0 0 0 0 0 0
    INQ 0 0 0 0.5 100 0 0 100
    NCHAN 2
    FX 1
    TRACKID $trackId
    PERF 0
    MIDIOUT -1
    MAINSEND 1 0
  >
"@
}

$projectTime = [int][double]::Parse((Get-Date -UFormat %s), [Globalization.CultureInfo]::InvariantCulture)
$recordingFolderForRpp = $recordingFolder -replace "\\", "\\"

# Voicemeeter Virtual ASIO exposes eight inputs in REAPER on this machine.
# Current starter mapping: B1 final mix = 5, B3 mic-only backup = 7.
# If only the SM58 is active, the B1 and B3 WAVs can be identical because both
# buses are carrying the same mic. They should diverge as soon as music, Zoom,
# WhatsApp caller audio, or computer audio is present on B1.
# If the meter test shows the wrong channels, adjust only these two values.
$finalMixInput = 5
$micOnlyInput = 7

$track1 = New-ReaperTrack -Name "1 FINAL MIX - Voicemeeter B1" -InputNumber $finalMixInput -Color "16576"
$track2 = New-ReaperTrack -Name "2 SM58 MIC ONLY - Voicemeeter B3" -InputNumber $micOnlyInput -Color "255"

$project = @"
<REAPER_PROJECT 0.1 "7.40/win64" $projectTime
  <NOTES 0 2
    |Prayer Room REAPER backup
    |Track 1 should meter the final OBS-style mix from Voicemeeter B1.
    |Track 2 should meter only the SM58 mic backup from Voicemeeter B3.
    |REAPER master send is disabled on both tracks to avoid live feedback.
  >
  RIPPLE 0 0
  GROUPOVERRIDE 0 0 0
  AUTOXFADE 129
  ENVATTACH 3
  POOLEDENVATTACH 0
  MIXERUIFLAGS 11 48
  ENVFADESZ10 40
  PEAKGAIN 1
  FEEDBACK 0
  PANLAW 1
  PROJOFFS 0 0 0
  MAXPROJLEN 0 0
  GRID 3199 8 1 8 1 0 0 0
  TIMEMODE 1 5 -1 30 0 0 -1
  VIDEO_CONFIG 0 0 65792
  PANMODE 3
  PANLAWFLAGS 3
  CURSOR 0
  ZOOM 100 7470 0
  VZOOMEX 6 0
  USE_REC_CFG 0
  RECMODE 1
  SMPTESYNC 0 30 100 40 1000 300 0 0 1 0 0
  LOOP 0
  LOOPGRAN 0 4
  RECORD_PATH "$recordingFolderForRpp" ""
  <RECORD_CFG
    ZXZhdxgAAQ==
  >
  <APPLYFX_CFG
  >
  RENDER_FILE ""
  RENDER_PATTERN ""
  RENDER_FMT 0 2 0
  RENDER_1X 0
  RENDER_RANGE 1 0 0 0 1000
  RENDER_RESAMPLE 3 0 1
  RENDER_ADDTOPROJ 0
  RENDER_STEMS 0
  RENDER_DITHER 0
  TIMELOCKMODE 1
  TEMPOENVLOCKMODE 1
  ITEMMIX 1
  DEFPITCHMODE 589824 0
  TAKELANE 1
  SAMPLERATE 48000 1 0
  <RENDER_CFG
    ZXZhdxgAAQ==
  >
  LOCK 1
  GLOBAL_AUTO -1
  TEMPO 120 4 4 0
  PLAYRATE 1 0 0.25 4
  SELECTION 0 0
  SELECTION2 0 0
  MASTERAUTOMODE 0
  MASTERTRACKHEIGHT 0 0
  MASTERPEAKCOL 16576
  MASTERMUTESOLO 0
  MASTERTRACKVIEW 0 0.6667 0.5 0.5 0 0 0 0 0 0 0 0 0 0
  MASTERHWOUT 0 0 1 0 0 0 0 -1
  MASTER_NCH 2 2
  MASTER_VOLUME 1 0 -1 -1 1
  MASTER_PANMODE 3
  MASTER_PANLAWFLAGS 3
  MASTER_FX 1
  MASTER_SEL 0
$track1
$track2
>
"@

try {
    Set-Content -LiteralPath $projectPath -Value $project -Encoding ASCII
} catch {
    if (Test-Path -LiteralPath $projectPath) {
        Write-Host "REAPER project is already open or locked. Reusing the existing project file." -ForegroundColor Yellow
    } else {
        throw
    }
}

Write-Host "Prepared REAPER backup project:" -ForegroundColor Cyan
Write-Host $projectPath
Write-Host "Recordings will be saved in:" -ForegroundColor Cyan
Write-Host $recordingFolder
Write-Host "Track 1 input number: $finalMixInput"
Write-Host "Track 2 input number: $micOnlyInput"

if (-not $NoLaunch) {
    Start-Process -FilePath $PrayerRoomConfig.ReaperPath -ArgumentList ('"{0}"' -f $projectPath)
}
