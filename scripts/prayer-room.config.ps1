# Prayer Room Audio Control configuration

$PrayerRoomConfig = @{
    VoicemeeterPath = "C:\Program Files (x86)\VB\Voicemeeter\voicemeeter8x64.exe"
    ObsPath         = "C:\Program Files\obs-studio\bin\64bit\obs64.exe"
    ObsWorkingDir   = "C:\Program Files\obs-studio\bin\64bit"
    ReaperPath      = "C:\Program Files\REAPER (x64)\reaper.exe"
    ReaperBackupFolder = "$env:USERPROFILE\Videos\Prayer Room Recordings\REAPER Backups"

    # OBS command-line options. Leave recording disabled until sound-check is proven.
    ObsProfile      = "Prayer Room"
    ObsCollection   = "Prayer Room"
    ObsScene        = "Prayer Room"
    StartRecording  = $false

    # If WhatsApp Desktop is not installed here, the script tries the Microsoft Store app,
    # then falls back to WhatsApp Web.
    WhatsAppDesktopPath = "$env:LOCALAPPDATA\WhatsApp\WhatsApp.exe"
    WhatsAppAppUserModelId = "5319275A.WhatsAppDesktop_cv1g1gvanyjgm!App"
    WhatsAppWebUrl      = "https://web.whatsapp.com/"
    WhatsAppGroupUrl    = "https://chat.whatsapp.com/HzsHWOtqC1kH4OnI6IAzrz"
    ZoomPath            = "$env:APPDATA\Zoom\bin\Zoom.exe"
    ZoomMicDeviceName   = "Voicemeeter Out B2 (VB-Audio Voicemeeter VAIO)"
    ZoomMicDeviceId     = "{0.0.1.00000000}.{A46A3309-A3D5-43F3-B10D-55C16C6D6A32}"
    ZoomObsMicDeviceName = "CABLE-B Output (VB-Audio Cable B)"
    ZoomObsMicDeviceId   = "{0.0.1.00000000}.{5FCF76D9-A739-4803-85BA-1B65550CB365}"
    ZoomSpeakerDeviceName = "CABLE-A Input (VB-Audio Cable A)"
    ZoomSpeakerDeviceId = "{0.0.0.00000000}.{0607CD08-B0DC-4EF1-A4F5-B1180C153F3B}"
    ObsZoomMonitorDeviceName = "CABLE-B Input (VB-Audio Cable B)"
    ObsZoomMonitorDeviceId = "{0.0.0.00000000}.{57183EF6-A67B-4FA0-ABE5-E939ACEAFF06}"
    ObsZoomSm58DeviceName = "Analogue 1 + 2 (Focusrite USB Audio)"
    ObsZoomSm58DeviceId = "{0.0.1.00000000}.{173EF0BC-39B9-4B55-8A2A-CE893111700E}"

    # Optional music or intro file/folder. Leave blank if not used.
    IntroAudioPath = ""
    VlcPath = "C:\Program Files\VideoLAN\VLC\vlc.exe"
    MusicFolder = "$env:USERPROFILE\Music\worship sounds.mp3"
    VlcMusicOutputDeviceName = "CABLE-B Input (VB-Audio Cable B)"
    VlcMusicOutputDeviceId = "{0.0.0.00000000}.{57183EF6-A67B-4FA0-ABE5-E939ACEAFF06}"
    WhatsAppSpeakerDeviceName = "CABLE-A Input (VB-Audio Cable A)"
    WhatsAppSpeakerDeviceId = "{0.0.0.00000000}.{0607CD08-B0DC-4EF1-A4F5-B1180C153F3B}"
    WhatsAppMicDeviceName = "Voicemeeter Out B2 (VB-Audio Voicemeeter VAIO)"
    WhatsAppMicDeviceId = "{0.0.1.00000000}.{A46A3309-A3D5-43F3-B10D-55C16C6D6A32}"
    BrowserAudioDeviceName = "Voicemeeter Input (VB-Audio Voicemeeter VAIO)"
    BrowserAudioDeviceId = "{0.0.0.00000000}.{2001BF3F-94C4-45EE-AC4C-7DB8FB757C98}"

    # Optional OBS presenter/welcome image.
    PresenterImagePath = Join-Path $PSScriptRoot "..\assets\presenter-le-cri-du-soir-zoom.png"
    DailyPresenterFolder = "$env:USERPROFILE\Documents\Presenter\Presenter"
    ZoomCountdownScene = "Zoom Countdown"
    ZoomPresenterScene = "Zoom Presenter"
    ZoomCountdownMinutes = 30
    ZoomCountdownMusicFolder = "$env:USERPROFILE\Music\backgound"

    # Optional Voicemeeter preset path. Voicemeeter may still require manual load
    # depending on installed version and command-line support.
    VoicemeeterPresetPath = ""

    # Optional Voicemeeter hardware device names. Leave blank unless you know the
    # exact names shown in Voicemeeter's device menu, for example:
    # "WDM: Microphone (Focusrite USB Audio)"
    # "WDM: Speakers (Focusrite USB Audio)"
    VoicemeeterMicDevice = "Analogue 1 + 2 (Focusrite USB Audio)"
    VoicemeeterA1Device  = "Speakers (Focusrite USB Audio)"
    VoicemeeterRoomSpeakerDevice = "Speakers (Focusrite USB Audio)"
    VoicemeeterHeadphoneDevice = "Headphone (Realtek(R) Audio)"
    MicStripGain = 9
    MicStripComp = 2.0
    RoomMicStripGain = -12
    RoomMicStripComp = 0.0

    # WhatsApp caller audio return path. WhatsApp speaker/output should be set to
    # "CABLE-A Input (VB-Audio Cable A)", then Voicemeeter listens to this device.
    VoicemeeterWhatsAppReturnDevice = "CABLE-A Output (VB-Audio Cable A)"

    # Music path. Set VLC's audio output to "CABLE-B Input (VB-Audio Cable B)",
    # then Voicemeeter listens to this device and sends music to room, OBS, and WhatsApp.
    VoicemeeterMusicDevice = "CABLE-B Output (VB-Audio Cable B)"
    MusicStripGain = -12
    MusicHighStripGain = -6
    DailySpotFolder = "$env:USERPROFILE\Music\spots\daily\V3"
    DailySpotSeconds = 32
    DailySpotRepeatMinutes = 4
    DailySpotStartDelayMilliseconds = 500
    DailySpotMusicVlcVolume = 150
    DailySpotSpotVlcVolume = 200
    WeekendMeditationFolder = Join-Path $PSScriptRoot "..\programs\weekend-meditation"

    AnnouncementFolder = "$PSScriptRoot\..\announcements"

    MusicTracks = @(
        @{
            Name = "Track 1"
            Path = "$env:USERPROFILE\Music\Prayer Room YouTube Audio\output\1_Culte_Solo.mp3"
        },
        @{
            Name = "Track 2"
            Path = "$env:USERPROFILE\Music\Prayer Room YouTube Audio\output\Bishop_Solo.mp3"
        },
        @{
            Name = "Track 3"
            Path = "$env:USERPROFILE\Music\Prayer Room YouTube Audio\output\solo_3_cleaned.mp3"
        },
        @{
            Name = "Track 4"
            Path = "$env:USERPROFILE\Music\output\1_worship sounds_(Instrumental).mp3"
        },
        @{
            Name = "Track 5"
            Path = "$env:USERPROFILE\Music\music\Sound_Background_Music.mp3"
        }
    )
}
