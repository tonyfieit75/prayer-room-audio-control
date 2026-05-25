# Prayer Room Audio Control

This workspace is for a Windows prayer/conference setup using:

- OBS Studio
- Voicemeeter Potato
- Focusrite Scarlett
- Shure SM58
- WhatsApp
- Fosi amplifier
- Polk RC80i ceiling speakers

The main goal is clean two-way audio without feedback.

## Best Recommendation

Use Voicemeeter Potato as the audio router and OBS as the recorder. Keep one strict rule:

> WhatsApp callers must never be routed back into the WhatsApp microphone feed.

Recommended buses:

| Bus | Purpose |
| --- | --- |
| A1 | Room speakers through Focusrite Output 1/2 |
| B1 | OBS recording mix |
| B2 | WhatsApp microphone send |

Recommended routing:

| Source | A1 Room | B1 OBS | B2 WhatsApp |
| --- | --- | --- | --- |
| SM58 mic | Off or very low | On | On |
| Music/intro | On | On | Optional |
| WhatsApp callers | On | On | Off |

The safest live-room setting is: ceiling speakers play remote WhatsApp callers and music, but the SM58 is not loudly amplified through the ceiling speakers.

## Folder Contents

- `scripts/Start-PrayerRoom.ps1` opens Voicemeeter, OBS, and WhatsApp.
- `scripts/Install-PrayerRoom-Automation.ps1` installs the OBS profile/scene and applies safe Voicemeeter routing.
- `scripts/Stop-PrayerRoom.ps1` stops OBS recording if configured and closes the session apps.
- `scripts/Check-PrayerRoom.ps1` checks whether key programs are found.
- `scripts/prayer-room.config.ps1` is the editable configuration file.
- `docs/audio-routing-checklist.md` is the sound-check and routing guide.
- `docs/feedback-recovery.md` is what to do if feedback starts.
- `alexa/alexa-setup.md` explains the recommended Alexa integrations.
- `alexa/triggercmd-command-template.json` gives a TRIGGERcmd command template.

## First Run

1. Open `scripts/prayer-room.config.ps1`.
2. Confirm the OBS and Voicemeeter paths.
3. Run `scripts/Check-PrayerRoom.ps1`.
4. Run `Install-PrayerRoom-Automation.bat`.
5. Open Voicemeeter and confirm A1 is your Focusrite Scarlett output.
6. Run `Start-PrayerRoom.bat`.
7. Start a test WhatsApp call with one person before using the room live.

## Important

Do not turn on strong mic monitoring to the ceiling speakers. That is the most likely cause of feedback and caller echo.
