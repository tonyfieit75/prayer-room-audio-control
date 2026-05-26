# Codex Handoff

## Project

Prayer Room Audio Control

This workspace configures a Windows prayer/conference audio setup using:

- OBS Studio
- Voicemeeter Potato
- Focusrite Scarlett
- Shure SM58 microphone
- WhatsApp
- Fosi amplifier
- Polk Audio RC80i in-ceiling speakers

## Goal

Create a clean two-way prayer/conference system:

- WhatsApp callers hear the SM58 mic and optional music.
- The room hears WhatsApp callers and optional music.
- OBS records the full mix.
- Feedback and caller echo are avoided.

## Safe Routing Rule

WhatsApp callers must never be routed back into the WhatsApp microphone send.

Recommended routing:

| Source | A1 Room Speakers | B1 OBS Recording | B2 WhatsApp Send |
| --- | --- | --- | --- |
| SM58 mic | Off or very low | On | On |
| WhatsApp/music | On | On | Off |

## Important Files

- `README.md`
- `Check-PrayerRoom.bat`
- `Install-PrayerRoom-Automation.bat`
- `Start-PrayerRoom.bat`
- `Stop-PrayerRoom.bat`
- `scripts/prayer-room.config.ps1`
- `scripts/Check-PrayerRoom.ps1`
- `scripts/Install-OBS-PrayerRoom.ps1`
- `scripts/Apply-Voicemeeter-PrayerRoom.ps1`
- `scripts/Install-PrayerRoom-Automation.ps1`
- `docs/audio-routing-checklist.md`
- `docs/feedback-recovery.md`
- `alexa/alexa-setup.md`
- `alexa/triggercmd-command-template.json`

## Current Known Machine Checks

On the target audio computer, `Check-PrayerRoom.bat` reported:

- Voicemeeter Potato found at `C:\Program Files (x86)\VB\Voicemeeter\voicemeeter8x64.exe`
- OBS Studio found at `C:\Program Files\obs-studio\bin\64bit\obs64.exe`
- Old WhatsApp Desktop path missing at `%LOCALAPPDATA%\WhatsApp\WhatsApp.exe`
- WhatsApp Microsoft Store app configured as `5319275A.WhatsAppDesktop_cv1g1gvanyjgm!App`

This is acceptable. The startup script is configured to launch the Microsoft Store WhatsApp app.

## What Has Been Automated

The workspace contains scripts to:

- Create an OBS profile named `Prayer Room`
- Create an OBS scene collection named `Prayer Room`
- Capture `Voicemeeter Out B1` as the OBS recording mix
- Create a recording folder under `Videos\Prayer Room Recordings`
- Apply safe Voicemeeter routing through `VoicemeeterRemote64.dll`
- Start Voicemeeter, OBS, and WhatsApp

## Next Step On A New Computer

From the project folder:

```powershell
Check-PrayerRoom.bat
Install-PrayerRoom-Automation.bat
Start-PrayerRoom.bat
```

Then verify manually in Voicemeeter:

- A1 hardware output is the Focusrite Scarlett output feeding the Fosi amplifier.
- Strip 0 is the SM58/Focusrite mic.
- WhatsApp caller audio is not routed to B2.
- SM58 is not loudly routed to A1 ceiling speakers.

## Alexa Integration

Best simple path:

```text
Alexa routine -> TRIGGERcmd -> Start-PrayerRoom.bat
```

On each computer, TRIGGERcmd must point to the local path for:

```text
Start-PrayerRoom.bat
Stop-PrayerRoom.bat
```

Do not use Alexa for live mute/unmute until the basic audio routing has been tested several times.

## Alexa Virtual Moderator Testing

The project now includes:

- `alexa/virtual-moderator-testing-plan.md`

The design is:

```text
Alexa command
  -> TRIGGERcmd
  -> Windows script
  -> play spoken announcement through Voicemeeter
  -> WhatsApp members hear the instruction
```

Alexa should not try to directly mute WhatsApp members. It should provide structure:

- begin worship
- begin meditation
- begin group prayer
- end group prayer
- closing prayer

Next implementation on the real audio computer should create test scripts such as:

- `Begin-Worship.bat`
- `Begin-Meditation.bat`
- `Begin-GroupPrayer.bat`
- `End-GroupPrayer.bat`
- `Begin-ClosingPrayer.bat`

First test can use Windows text-to-speech announcements before recording polished audio prompts.

## Codex Continuation Prompt

When opening this project on another computer, tell Codex:

```text
Read CODEX_HANDOFF.md and continue this prayer-room-audio-control project from the current machine.
```
