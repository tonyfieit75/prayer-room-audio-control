# Prayer Room Audio Control configuration

$PrayerRoomConfig = @{
    VoicemeeterPath = "C:\Program Files (x86)\VB\Voicemeeter\voicemeeter8x64.exe"
    ObsPath         = "C:\Program Files\obs-studio\bin\64bit\obs64.exe"
    ObsWorkingDir   = "C:\Program Files\obs-studio\bin\64bit"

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

    # Optional music or intro file/folder. Leave blank if not used.
    IntroAudioPath = ""
    VlcPath = "C:\Program Files\VideoLAN\VLC\vlc.exe"
    MusicFolder = ""
    VlcMusicOutputDeviceName = "CABLE-B Input (VB-Audio Cable B)"
    VlcMusicOutputDeviceId = "{0.0.0.00000000}.{57183EF6-A67B-4FA0-ABE5-E939ACEAFF06}"
    WhatsAppSpeakerDeviceName = "CABLE-A Input (VB-Audio Cable A)"
    WhatsAppSpeakerDeviceId = "{0.0.0.00000000}.{0607CD08-B0DC-4EF1-A4F5-B1180C153F3B}"
    WhatsAppMicDeviceName = "Voicemeeter Out B2 (VB-Audio Voicemeeter VAIO)"
    WhatsAppMicDeviceId = "{0.0.1.00000000}.{A46A3309-A3D5-43F3-B10D-55C16C6D6A32}"

    # Optional OBS presenter/welcome image.
    PresenterImagePath = Join-Path $PSScriptRoot "..\assets\presenter-le-cri-du-soir.png"

    # Optional Voicemeeter preset path. Voicemeeter may still require manual load
    # depending on installed version and command-line support.
    VoicemeeterPresetPath = ""

    # Optional Voicemeeter hardware device names. Leave blank unless you know the
    # exact names shown in Voicemeeter's device menu, for example:
    # "WDM: Microphone (Focusrite USB Audio)"
    # "WDM: Speakers (Focusrite USB Audio)"
    VoicemeeterMicDevice = "Analogue 1 + 2 (Focusrite USB Audio)"
    VoicemeeterA1Device  = "Speakers (Focusrite USB Audio)"
    MicStripGain = 9
    MicStripComp = 2.0

    # WhatsApp caller audio return path. WhatsApp speaker/output should be set to
    # "CABLE-A Input (VB-Audio Cable A)", then Voicemeeter listens to this device.
    VoicemeeterWhatsAppReturnDevice = "CABLE-A Output (VB-Audio Cable A)"

    # Music path. Set VLC's audio output to "CABLE-B Input (VB-Audio Cable B)",
    # then Voicemeeter listens to this device and sends music to room, OBS, and WhatsApp.
    VoicemeeterMusicDevice = "CABLE-B Output (VB-Audio Cable B)"
    MusicStripGain = -12
    WeekendMeditationFolder = Join-Path $PSScriptRoot "..\programs\weekend-meditation"

    AnnouncementFolder = "$PSScriptRoot\..\announcements"
}
