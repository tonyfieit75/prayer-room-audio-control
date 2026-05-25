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

    # Optional Voicemeeter preset path. Voicemeeter may still require manual load
    # depending on installed version and command-line support.
    VoicemeeterPresetPath = ""

    # Optional Voicemeeter hardware device names. Leave blank unless you know the
    # exact names shown in Voicemeeter's device menu, for example:
    # "WDM: Microphone (Focusrite USB Audio)"
    # "WDM: Speakers (Focusrite USB Audio)"
    VoicemeeterMicDevice = ""
    VoicemeeterA1Device  = ""
}
