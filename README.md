# Prayer Room Audio Control

## Current Mac production documentation

- [Home-office Farrago and Audio Hijack phase](docs/home-office-farrago-audio-hijack-phase-2026-12-18.md)
- [Upstairs Sunday Mac Audio Hijack and Farrago deployment prompt](docs/upstairs-audio-hijack-farrago-deployment-prompt.md)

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
| B3 | SM58 mic-only backup for REAPER |

## Voicemeeter Strip Legend

The green vertical "Fader Gain" text is only the volume fader label. Use the numbered strip labels instead:

| Strip | Label | Meaning | Safe routing |
| --- | --- | --- | --- |
| Stereo Input 1 | `1 MIC -> OBS+WA` | SM58 microphone | `B1` on, `B2` on, `B3` on, `A1` off |
| Stereo Input 2 | `2 CALLER -> ROOM+OBS` | WhatsApp caller from Cable A | `A1` on, `B1` on, `B2` off, `B3` off |
| Stereo Input 3 | `3 MUSIC -> ALL` | VLC/music from Cable B | `A1` on, `B1` on, `B2` on, `B3` off |
| Virtual Input 1 | `6 PC AUDIO -> ROOM+OBS` | Normal computer audio | `A1` on, `B1` on, `B2` off, `B3` off |

Recommended routing:

| Source | A1 Room | B1 OBS | B2 WhatsApp | B3 REAPER mic backup |
| --- | --- | --- | --- | --- |
| SM58 mic | Off or very low | On | On | On |
| Music/intro | On | On | Optional | Off |
| WhatsApp callers through Cable A | On | On | Off | Off |

The safest live-room setting is: ceiling speakers play remote WhatsApp callers and music, but the SM58 is not loudly amplified through the ceiling speakers.

## Current Working WhatsApp Routing

The tested Windows WhatsApp setup uses VB-Audio Cable A for caller audio:

- WhatsApp microphone/input: `Voicemeeter Out B2`
- WhatsApp speaker/output: `CABLE-A Input (VB-Audio Cable A)`
- Voicemeeter `Stereo Input 1`: SM58/Focusrite mic, `A1` off, `B1` on, `B2` on, `B3` on
- Voicemeeter `Stereo Input 2`: `CABLE-A Output (VB-Audio Cable A)`, `A1` on, `B1` on, `B2` off, `B3` off
- Voicemeeter `Stereo Input 3`: `CABLE-B Output (VB-Audio Cable B)`, `A1` on, `B1` on, `B2` on for music, `B3` off
- Voicemeeter `A1` hardware output: `Speakers (Focusrite USB Audio)`

OBS uses `C:\Users\tonyf\Downloads\presenter 2.jpg` as the presenter/welcome image in the `Prayer Room` scene.

The OBS `Voicemeeter B1 Recording Mix` source is saved with Force Mono enabled so a one-channel SM58 input records centered and clearer. The SM58 Voicemeeter strip is saved at `+9 dB` gain for stronger OBS recordings. The OBS installer also adds a gentle compressor and a safety limiter on the B1 recording source so speech stays more even and sharp peaks are caught before clipping.

For stronger post-service voice repair, use REAPER beside OBS. See `docs/reaper-backup-recording.md`. The routing script makes `B3` a mic-only SM58 feed so REAPER can capture voice separately from caller and music.

Recommended recording plan:

- OBS compressor/limiter stays active for every live service. This protects the main video recording from sharp peaks and clipping.
- REAPER should be added as the next backup layer. REAPER is not for live routing to WhatsApp; it records separate audio so the SM58 voice can be repaired after service if the OBS mix is not enough.
- Use OBS as the main recording. Use REAPER when a clean mic-only repair track is needed.

## Crash / Shutdown Recovery

If the computer restarts or OBS opens in recovery mode, use:

```powershell
Start-PrayerRoom.bat
```

The launcher starts Voicemeeter, reapplies the saved Prayer Room routing, then starts OBS and WhatsApp. OBS is launched with shutdown-check bypass and the saved `Prayer Room` profile/scene.

The launcher also sets Windows communication defaults before opening WhatsApp:

- Communication speaker: `CABLE-A Input (VB-Audio Cable A)`
- Communication microphone: `Voicemeeter Out B2 (VB-Audio Voicemeeter VAIO)`

This is intentional. If WhatsApp resets to `Default Communications Device`, it still lands on the Prayer Room routing.

At startup, the launcher closes stale OBS and WhatsApp processes before reopening them. This prevents duplicate OBS windows and keeps WhatsApp from holding an old audio session.

Do not rely on Voicemeeter reopening by itself after a crash or reboot. Always use `Start-PrayerRoom.bat` so the routing is restored:

- `Stereo Input 1`: SM58, `A1` off, `B1/B2/B3` on
- `Stereo Input 2`: Cable A caller audio, `A1/B1` on, `B2/B3` off
- Built-in Voicemeeter recorder/cassette: no room or WhatsApp send routes

The routing script waits for the Voicemeeter Remote API to be fully ready and verifies the critical routes after applying them.

Desktop shortcuts are installed for the service computer:

- `START Prayer Room`: start apps and restore routing
- `FIX Prayer Room Routing`: reapply Voicemeeter routing if the screen looks wrong
- `STOP Prayer Room`: close OBS/WhatsApp helpers
- `PRE-SERVICE Announcements`: play the 30/20/10/start announcements on the 8:00 PM Central schedule
- `START Weekend Meditation`: play the Saturday/Sunday ordered meditation program
- `TEST Announcements`: play all announcement files now

## Music And Announcements

Use Cable B for music:

- Use the `START Music to WhatsApp` desktop shortcut to open VLC with output forced to `CABLE-B Input (VB-Audio Cable B)`.
- Manual fallback in VLC: `Audio` > `Audio Device` > `CABLE-B Input (VB-Audio Cable B)`
- Voicemeeter `Stereo Input 3`: `CABLE-B Output (VB-Audio Cable B)`
- `Stereo Input 3` routes: `A1` on, `B1` on, `B2` on

This lets the room, OBS, and WhatsApp callers hear music. Keep WhatsApp caller audio on Cable A with `B2` off.

For Saturday/Sunday guided programs, put the tracks in `programs/weekend-meditation` and name them in order:

- `01-opening-music.mp3`
- `02-meditation-30min.mp3`
- `03-transition-music.mp3`
- `04-prayer-close.mp3`

Then run `Start-Weekend-Meditation.bat` or the `START Weekend Meditation` desktop shortcut. The script builds an ordered VLC playlist, sends it to Cable B, and restores Prayer Room routing after VLC exits.

For weekday spots, put the daily spot files here:

```text
C:\Users\tonyf\Music\spots\daily\V3
```

Use the Stream Deck `Spots` folder. `Today` chooses the current weekday automatically. The weekday buttons force a specific day. Each spot button launches two separate VLC instances through Cable B: the first VLC starts the worship background music, then 3 seconds later the second VLC plays the original spot file. The spot repeats 4 minutes after it stops. The script accepts either French or English day suffixes, such as `Lundi`, `Mardi`, `Mercredi`, `Thursday`, or `Friday`.

Daily spot folder, timing, and VLC levels are controlled in `scripts\prayer-room.config.ps1` with `DailySpotFolder`, `DailySpotSeconds`, `DailySpotRepeatMinutes`, `DailySpotMusicVlcVolume`, and `DailySpotSpotVlcVolume`.

Pre-recorded announcement files live in `announcements`. Use `PRE-SERVICE Announcements` to play:

- 30 minutes before service
- 20 minutes before service
- 10 minutes before service
- Service starting now

The generated announcement text is French:

- `Bonjour Le Cri du Soir. Le service de priere commencera dans trente minutes.`
- `Bonjour Le Cri du Soir. Le service de priere commencera dans vingt minutes.`
- `Bonjour Le Cri du Soir. Le service de priere commencera dans dix minutes.`
- `Bonjour Le Cri du Soir. Le service de priere commence maintenant.`

For a polished ElevenLabs welcome, use `ElevenCreative` > `Text to Speech` and paste:

```text
announcements\elevenlabs-pre-service-welcome-fr.txt
```

Export the result as MP3 or WAV and save it as one of these exact filenames:

```text
announcements\pre-service-welcome-elevenlabs.mp3
announcements\pre-service-welcome-elevenlabs.wav
```

When `PRE-SERVICE Announcements` or the Stream Deck `Pre Service` button runs, the 10-minute announcement automatically uses the ElevenLabs file if it exists. If not, it falls back to the basic generated Windows TTS announcement.

On the service computer, plugged-in Windows power settings were set to:

- Sleep after: never
- Hibernate after: never
- Turn off display after: never

## Folder Contents

- `scripts/Start-PrayerRoom.ps1` opens Voicemeeter, OBS, and WhatsApp.
- `scripts/Start-WeekendMeditation.ps1` plays the ordered weekend meditation playlist through Cable B.
- `scripts/Start-DailySpot.ps1` starts worship music and repeats the selected weekday spot.
- `scripts/Stop-DailySpot.ps1` stops the repeating weekday spot loop.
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
