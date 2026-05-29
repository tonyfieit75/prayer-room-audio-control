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

On this machine on May 25, 2026:

- `scripts/Test-ScriptSyntax.ps1` passed.
- `scripts/Check-PrayerRoom.ps1` found Voicemeeter Potato and OBS Studio.
- `scripts/Install-PrayerRoom-Automation.ps1` installed the OBS `Prayer Room` profile and scene collection.
- OBS recording output was configured for `C:\Users\tonyf\Videos\Prayer Room Recordings`.
- OBS audio source was bound to `Voicemeeter Out B1`.
- Voicemeeter safe routing was applied successfully through `VoicemeeterRemote64.dll`.
- `scripts/Start-PrayerRoom.ps1` was updated to bypass the OBS shutdown-check prompt and quote OBS profile/collection/scene arguments.
- Relaunch verification showed OBS running as `Profile: Prayer Room - Scenes: Prayer Room`.

On this machine on May 26, 2026, the final working live-call routing used VB-Audio Cable A:

- WhatsApp microphone/input: `Voicemeeter Out B2`.
- WhatsApp speaker/output: `CABLE-A Input (VB-Audio Cable A)`.
- Voicemeeter `Stereo Input 1`: SM58 / Focusrite mic, `A1` off, `B1` on, `B2` on.
- Voicemeeter `Stereo Input 2`: `CABLE-A Output (VB-Audio Cable A)`, `A1` on, `B1` on, `B2` off.
- Voicemeeter `Stereo Input 3`: `CABLE-B Output (VB-Audio Cable B)`, `A1` on, `B1` on, `B2` on for music.
- Voicemeeter `A1` hardware output: `Speakers (Focusrite USB Audio)`.
- Focusrite Control outputs were set to playback-only routing:
  - Monitor Output 1: `Playback 1`
  - Monitor Output 2: `Playback 2`
  - Line Output 3: `Playback 1`
  - Line Output 4: `Playback 2`
- OBS recordings contain audio; Windows Media Player may fail with "audio playback device is currently in use". VLC played the OBS `.mkv` recordings correctly.
- OBS presenter/welcome image configured from `C:\Users\tonyf\Downloads\presenter 2.jpg`.
- OBS `Voicemeeter B1 Recording Mix` is saved with Force Mono enabled so the SM58 records centered instead of sounding weak/unclear from a one-channel stereo input. The SM58 Voicemeeter strip is saved at `+9 dB` gain for stronger OBS recordings.
- If the computer shuts down/crashes, restart from the project folder with `Start-PrayerRoom.bat`; it now starts Voicemeeter, reapplies the saved Cable A routing, then launches OBS/WhatsApp. OBS is launched with shutdown-check bypass so it should not stop on Safe Mode.
- The Voicemeeter apply script was fixed to wait for a full Remote API login (`VBVMR_Login() == 0`) and to use accepted route parameter names such as `Strip(0).B1`. It now verifies the critical SM58/Cable A routes after applying them.
- Voicemeeter strip labels now include numbered routing purposes so the green vertical "Fader Gain" text is not mistaken for the source label:
  - `1 MIC -> OBS+WA`
  - `2 CALLER -> ROOM+OBS`
  - `3 MUSIC -> ALL`
  - `6 PC AUDIO -> ROOM+OBS`
  The saved reference is `docs/voicemeeter-strip-legend.md`, and `Show-PrayerRoomLegend.ps1` prints it whenever routing is applied.
- VLC music can now be launched with `Start-Music-To-WhatsApp.bat` / `START Music to WhatsApp`. It forces VLC to `CABLE-B Input (VB-Audio Cable B)` using endpoint `{0.0.0.00000000}.{57183EF6-A67B-4FA0-ABE5-E939ACEAFF06}` so `3 MUSIC -> ALL` receives the music.
- Pre-service announcement generator now creates French WAV files and prefers an installed French Windows TTS voice when available.
- `Start-PrayerRoom.ps1` now runs `Set-PrayerRoomWindowsAudioDefaults.ps1` before opening WhatsApp. This sets Windows communication speaker to `CABLE-A Input` and communication microphone to `Voicemeeter Out B2`, so WhatsApp can reset to `Default Communications Device` without breaking call audio.
- `Start-PrayerRoom.ps1` now force-closes stale `obs64`, `WhatsApp.Root`, and `WhatsApp` processes before reopening the system, preventing duplicate OBS processes and stale WhatsApp audio sessions.
- Desktop shortcuts were created:
  - `START Prayer Room`
  - `FIX Prayer Room Routing`
  - `STOP Prayer Room`
  - `PRE-SERVICE Announcements`
  - `TEST Announcements`
- Pre-recorded announcement WAV files live in `announcements`. `Start-PreService-Announcements.bat` schedules 30/20/10/start announcements for 8:00 PM local/Central service time.
- Plugged-in Windows power settings were set to never sleep, never hibernate, and never turn off the display.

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
- Strip 0 / Stereo Input 1 is the SM58/Focusrite mic.
- Strip 1 / Stereo Input 2 is `CABLE-A Output (VB-Audio Cable A)` for WhatsApp caller audio.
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
