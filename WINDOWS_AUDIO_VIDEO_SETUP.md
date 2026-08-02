# Le Cri Du Soir Windows Audio/Video Setup

This document records what the current Windows production setup actually does so it can be rebuilt on Mac. It is based on the current repo, PowerShell scripts, OBS config, REAPER project, Stream Deck profile manifests, and Windows device inventory collected on 2026-06-11.

## 1. Purpose

This setup runs and records the Le Cri Du Soir remote prayer service.

Service schedule:

- Monday-Friday
- 8:00 PM-9:30 PM Central Time

Normal service apps:

- Voicemeeter Potato: live audio router/mixer
- OBS Studio: video/presenter recording
- Zoom Workplace: transition target for the live service room
- WhatsApp Desktop: group communication/backstage/backup call path
- VLC media player: music, tracks, spots, and announcements
- REAPER: backup audio recorder
- Elgato Stream Deck: physical control surface for scripts/actions

Current branch context:

- Git branch: `zoom-service-transition`
- Goal of this branch: test Zoom while keeping WhatsApp available until the transition is complete.

## 2. Hardware

Known hardware from Windows inventory, scripts, and screenshots:

- PC: HP Laptop 15-fd0xxx
- OS: Microsoft Windows 11 Home, version 10.0.26200, build 26200
- Audio interface: Focusrite USB Audio
- Microphone path: SM58 microphone through Focusrite `Analogue 1 + 2 (Focusrite USB Audio)`
- Wireless mic receiver seen in setup screenshots: Shure BLX88 receiver
- Headphones: `Headphone (Realtek(R) Audio)` plus OneOdio wired over-ear headphones used by the host
- Room/ceiling speaker path: `Speakers (Focusrite USB Audio)`
- Camera: `HP True Vision HD Camera`
- Stream Deck: Elgato Stream Deck app/device present; exact hardware model should be confirmed by host
- MIDI controllers or foot pedals: none used by the current automation; Windows sees `Focusrite USB MIDI`
- Internet connection type: not discoverable from repo/scripts; host should confirm Wi-Fi vs Ethernet

## 3. Windows Audio Devices

Installed audio/camera devices are exported in:

```text
exports\windows-production-setup\system\audio-camera-devices.txt
```

Important devices:

- Physical input: `Analogue 1 + 2 (Focusrite USB Audio)`
- Physical output: `Speakers (Focusrite USB Audio)`
- Headphone output: `Headphone (Realtek(R) Audio)`
- Built-in mic: `Microphone Array (Intel Smart Sound Technology for Digital Microphones)`
- Camera: `HP True Vision HD Camera`

Voicemeeter devices:

- `Voicemeeter Input (VB-Audio Voicemeeter VAIO)`
- `Voicemeeter AUX Input (VB-Audio Voicemeeter VAIO)`
- `Voicemeeter VAIO3 Input (VB-Audio Voicemeeter VAIO)`
- `Voicemeeter In 1` through `Voicemeeter In 5`
- `Voicemeeter Out A1` through `Voicemeeter Out A5`
- `Voicemeeter Out B1`
- `Voicemeeter Out B2`
- `Voicemeeter Out B3`

VB-Cable devices installed:

- `CABLE Input (VB-Audio Virtual Cable)`
- `CABLE Output (VB-Audio Virtual Cable)`
- `CABLE In 16ch (VB-Audio Virtual Cable)`
- `CABLE-A Input (VB-Audio Cable A)`
- `CABLE-A Output (VB-Audio Cable A)`
- `CABLE-B Input (VB-Audio Cable B)`
- `CABLE-B Output (VB-Audio Cable B)`

Scripted Windows communication defaults:

- Communication speaker/output: `CABLE-A Input (VB-Audio Cable A)`
- Communication microphone/input: `Voicemeeter Out B2 (VB-Audio Voicemeeter VAIO)`

Zoom-specific scripted defaults:

- Zoom speaker/output: `CABLE-A Input (VB-Audio Cable A)`
- Zoom microphone/input: `Voicemeeter Out B2 (VB-Audio Voicemeeter VAIO)`

OBS audio setting:

- OBS sample rate: 48000 Hz
- OBS channel setup: Stereo

Voicemeeter sample rate/buffer:

- Screenshot history showed Voicemeeter running at 44.1 kHz and 48 kHz at different times.
- Current exact Voicemeeter buffer/sample-rate setting was not exported as a native Voicemeeter settings file; verify manually before migration.

## 4. Voicemeeter Potato Routing

Main automation file:

```text
scripts\Apply-Voicemeeter-PrayerRoom.ps1
```

Exported copy:

```text
exports\windows-production-setup\voicemeeter\Apply-Voicemeeter-PrayerRoom.ps1
```

Hardware input strips:

| Strip | Label | Device | Purpose | Routing |
| --- | --- | --- | --- | --- |
| Strip 0 | `1 MIC -> OBS+WA` | `Analogue 1 + 2 (Focusrite USB Audio)` | SM58 microphone | A1 off, B1 on, B2 on, B3 on |
| Strip 1 | `2 ZOOM/WA -> ROOM` | `CABLE-A Output (VB-Audio Cable A)` | Zoom/WhatsApp caller return | A1 on, B1 on, B2 off, B3 off |
| Strip 2 | `3 MUSIC -> ALL` | `CABLE-B Output (VB-Audio Cable B)` | VLC/music/browser/spots return | A1 on, B1 on, B2 on, B3 off |
| Strip 3 | unused | none configured | spare | off/default |
| Strip 4 | unused | none configured | spare | off/default |

Virtual input strips:

| Strip | Label | Purpose | Routing |
| --- | --- | --- | --- |
| Strip 5 | `6 PC AUDIO -> ROOM+OBS` | normal computer/Voicemeeter input audio | A1 on, B1 on, B2 off, B3 off |
| Strip 6 | `7 AUX -> ROOM+OBS` | AUX/secondary virtual input | A1 on, B1 on, B2 off, B3 off |
| Strip 7 | unused / guard | not intentionally used | keep out of sends unless needed |

Hardware outputs:

| Bus | Label | Destination |
| --- | --- | --- |
| A1 | `A1 ROOM SPEAKERS` | `Speakers (Focusrite USB Audio)` for ceiling/room speakers, or switched to `Headphone (Realtek(R) Audio)` by Stream Deck |
| A2 | unused | no production route |
| A3 | unused | no production route |
| A4 | unused | no production route |
| A5 | unused | no production route |

Virtual outputs:

| Bus | Label | Feeds |
| --- | --- | --- |
| B1 | `B1 OBS REC` | OBS recording mix and REAPER final-mix backup |
| B2 | `B2 ZOOM/WA SEND` | Zoom or WhatsApp microphone/program send |
| B3 | `B3 MIC BACKUP` | REAPER SM58 mic-only backup |

Important gain/processing values:

- SM58 strip gain: `+9 dB`
- SM58 compressor: `2.0`
- SM58 mono: on
- Music normal gain: `-12 dB`
- Music high gain: `-6 dB`
- PC audio strip gain: `-6 dB`
- AUX strip gain: `-6 dB`
- Caller return strip gain: `0 dB`
- Bus gains: `0 dB`
- Recorder/cassette safety: A1-A5 off, B1 on, B2/B3 off

Special modes/macros are implemented through PowerShell scripts rather than Voicemeeter macro buttons:

- `TalkLive`: mic live, music lowered to `-24 dB`
- `MusicOn`: music to A1/B1/B2 at normal music gain
- `MusicHigh`: music to A1/B1/B2 at high music gain
- `MusicLow`: music to A1/B1/B2 at `-24 dB`
- `MusicOff`: music muted and removed from B2
- `MicMute`: SM58 removed from B1/B2/B3
- `MicLive`: SM58 restored to B1/B2/B3
- `CallerMute`: caller removed from A1/B1/B2
- `CallerLive`: caller to A1/B1, never B2
- `PanicSafe`: room speaker muted, mic muted, music muted, B2 protected
- `RoomMicOn`: SM58 to A1 ceiling speakers at very low PA-safe gain with no gate/compressor, while keeping OBS/Zoom/backup sends live
- `RoomMicOff`: SM58 removed from A1 ceiling speakers and normal service mic gain restored
- `SelfMonitorOn`: SM58 to A2 headphones only for fasting/prayer monitoring, while keeping OBS/Zoom/backup sends live
- `SelfMonitorOff`: SM58 removed from local headphone monitor, while keeping OBS/Zoom/backup sends live

Echo/feedback rule:

- Caller return audio must never go back to B2.
- SM58 should normally not go to A1/ceiling speakers during live service.
- If the host needs to hear the SM58, use A2 headphones. Sending SM58 to A1 ceiling speakers can create feedback.

## 5. Reaper

App:

- REAPER 7.74
- Path: `C:\Program Files\REAPER (x64)\reaper.exe`

Project:

```text
programs\reaper-backup\Prayer Room REAPER Backup.rpp
```

Exported snapshot:

```text
exports\windows-production-setup\reaper\Prayer Room REAPER Backup.rpp
```

Recording folder:

```text
C:\Users\tonyf\Videos\Prayer Room Recordings\REAPER Backups
```

REAPER project generation script:

```text
scripts\Start-ReaperBackup.ps1
```

Recording start/stop automation:

- Start: `scripts\Start-ReaperRecording.ps1`
- Stop: `scripts\Stop-ReaperRecording.ps1`

Track list:

| Track | Name | Input number in generated RPP | Purpose |
| --- | --- | --- | --- |
| 1 | `1 FINAL MIX - Voicemeeter B1` | `REC 5 ...` | backup of the same final mix OBS records |
| 2 | `2 SM58 MIC ONLY - Voicemeeter B3` | `REC 7 ...` | isolated SM58 mic backup for repair/mixing |

Inputs:

- Current generator comment says Voicemeeter Virtual ASIO exposes eight inputs.
- B1 final mix is assigned to input number `5`.
- B3 mic-only backup is assigned to input number `7`.

Plugins:

- No VST/JS plugin names were found in the current `.rpp`.
- Cleanup/MP3 conversion after REAPER stop is done by ffmpeg, not by REAPER plugins.

REAPER stop conversion:

- New `.wav` files are converted to MP3 using ffmpeg.
- Filter chain: `highpass=f=80,lowpass=f=14000,loudnorm=I=-16:TP=-1.5:LRA=11`
- MP3 bitrate: `160k`
- MP3 output folder: `C:\Users\tonyf\Videos\Prayer Room Recordings\REAPER Backups\MP3`

Actions/shortcuts:

- Start recording uses REAPER command ID `1013` (`Transport: Record`)
- Stop recording uses REAPER command ID `1016` (`Transport: Stop`)
- The scripts send these directly to the REAPER window.

Open item to verify:

- The generated project notes say master send is disabled, but the current generated track template contains `MAINSEND 1 0`. Confirm whether live monitoring is disabled by REAPER device/output settings before relying on this on Mac.

## 6. OBS

App:

- OBS Studio 32.1.2
- Path: `C:\Program Files\obs-studio\bin\64bit\obs64.exe`

OBS profile:

- `Prayer Room`

OBS scene collection:

- `Prayer Room`

OBS scene list:

- `Prayer Room`

Profile export:

```text
exports\windows-production-setup\obs\profile-Prayer Room\basic.ini
```

Scene export:

```text
exports\windows-production-setup\obs\scenes\Prayer Room.json
```

Scene sources:

| Source | Type | Notes |
| --- | --- | --- |
| `Presenter Welcome Image` | image source | visible; uses `assets\presenter-le-cri-du-soir-zoom.png` |
| `Voicemeeter B1 Recording Mix` | WASAPI input capture | visible; device id maps to Voicemeeter B1 |
| `Prayer Room Label` | text source | hidden when presenter image exists |

Recording settings:

- Output mode: Simple
- Recording path: `C:\Users\tonyf\Videos\Prayer Room Recordings`
- Recording format: `mkv`
- Recording filename format: `%CCYY-%MM-%DD %hh-%mm-%ss Prayer Room`
- Encoder: x264
- Video bitrate: `2500`
- Audio bitrate: `160`
- Recording track: track 1
- Canvas/base resolution: 1920x1080
- Output/scaled resolution: 1280x720
- FPS: 30
- Audio sample rate: 48000 Hz
- Channel setup: Stereo

Streaming destination/settings:

- No active production streaming destination was found in the `Prayer Room` profile export.
- Current setup is primarily recording, not streaming.

Virtual camera:

- OBS scene collection contains a virtual camera config entry.
- Current scripts do not automatically start OBS Virtual Camera.
- Older Zoom screenshot showed `OBS Virtual Camera` as a possible camera choice, but current Zoom camera choice should be verified manually.

Hotkeys:

- No custom OBS hotkeys were found in the scene/source export.

OBS Stream Deck control:

- `Open OBS`: refreshes the OBS Prayer Room scene with the Zoom presenter, opens OBS in the `Prayer Room` scene.
- `OBS Start`: starts OBS recording through OBS WebSocket.
- `OBS Stop`: stops OBS recording through OBS WebSocket.
- `OBS Pause`: pauses active recording.
- `OBS Resume`: resumes paused recording.

## 7. Zoom

App:

- Zoom Workplace 6.7.8.32670
- Path: `C:\Users\tonyf\AppData\Roaming\Zoom\bin\Zoom.exe`

Current intended audio settings:

- Microphone: `Voicemeeter Out B2 (VB-Audio Voicemeeter VAIO)`
- Speaker: `CABLE-A Input (VB-Audio Cable A)`
- Camera: not fully automated; expected choices are `HP True Vision HD Camera` or `OBS Virtual Camera` depending on service plan

Zoom audio routing:

```text
SM58 + music -> Voicemeeter B2 -> Zoom microphone
Zoom speaker -> CABLE-A Input -> CABLE-A Output -> Voicemeeter strip 2 -> A1 room + B1 recording
```

Zoom participant audio rules:

- Zoom participants should hear the host SM58 mic.
- Zoom participants should hear music/tracks/spots when music is routed to B2.
- Zoom participants should not hear themselves back.
- Zoom participants should not hear WhatsApp caller return unless deliberately bridged, which is not part of the safe default route.

Zoom settings to verify in the Zoom app:

- Microphone: `Same as System` or `Voicemeeter Out B2`
- Speaker: `Same as System` or `CABLE-A Input`
- Original Sound for Musicians: enable if available for music tests
- Noise suppression: disable or lower if available for music tests
- Participant video: desired off, but not confirmed as locked from screenshots
- Mute participants on entry: enabled in Zoom web settings screenshot
- Allow participants to join before host: enabled
- Waiting room: disabled
- Embed passcode in invite link for one-click join: enabled
- Only authenticated users: disabled

Scheduled meeting details:

- Topic: `Le Cri Du Soir Zoom Meeting`
- Time: Monday-Friday, 8:00 PM-9:30 PM Central
- Meeting ID/passcode are intentionally not shown on the presenter image; members should use the full join link/QR.

Whether Zoom is recorded/captured:

- OBS records the final B1 audio mix and presenter image.
- Zoom caller return is included in OBS audio through Voicemeeter strip 2 to B1.
- OBS does not currently screen-capture the Zoom window.

## 8. WhatsApp

App:

- WhatsApp Desktop / Microsoft Store app path fallback
- Configured app path: `C:\Users\tonyf\AppData\Local\WhatsApp\WhatsApp.exe`
- Microsoft Store app id fallback: `5319275A.WhatsAppDesktop_cv1g1gvanyjgm!App`
- Web fallback: `https://web.whatsapp.com/`

Group link:

```text
https://chat.whatsapp.com/HzsHWOtqC1kH4OnI6IAzrz
```

Current intended WhatsApp audio settings:

- Microphone/input: `Voicemeeter Out B2 (VB-Audio Voicemeeter VAIO)`
- Speaker/output: `CABLE-A Input (VB-Audio Cable A)`

Purpose:

- Previously used as the main live call platform.
- During Zoom transition, keep WhatsApp for announcements, prayer requests, backstage communication, and backup call testing.

Routing rules:

- WhatsApp caller audio returns through Cable A into Voicemeeter strip 2.
- WhatsApp caller audio should go to room speakers/headphones and OBS/REAPER final mix through B1.
- WhatsApp caller audio should not go back to B2, to prevent echo/feedback.
- If a WhatsApp call is used as the service room, WhatsApp hears the B2 send: host SM58 and music when enabled.
- WhatsApp should not hear itself back.
- WhatsApp should not be intentionally sent into Zoom in the safe default setup.

Known limitation:

- WhatsApp does not provide a stable scriptable way to start a group call. The Stream Deck button opens the group; the host still starts the call manually.

## 9. Stream Deck

App:

- Elgato Stream Deck 7.4.2.22730
- Path: `C:\Program Files\Elgato\StreamDeck\StreamDeck.exe`

Profile:

- Current installed profile id: `21CB0BCA-F5EB-48DC-B33D-69A104152AA1.sdProfile`
- Exported manifests: `exports\windows-production-setup\streamdeck`

Important folder/button layout:

Main page:

| Button | Purpose |
| --- | --- |
| Default Elgato buttons | Apps, Links, Tutorials, Emojis, Screen Shot, Show Desktop, media controls |
| Prayer Room 1 | normal live-service controls |
| Prayer Room 2 | safety, tracks, WhatsApp, room output |
| Fasting | private self-monitoring |
| Spots | daily spot playback |
| Recording | recording and conversion controls |
| Service | end-to-end checks and WhatsApp readiness |
| Zoom Test | Zoom migration/testing controls |

Prayer Room 1:

| Button | Action |
| --- | --- |
| Start Room | starts Voicemeeter, applies routing, opens OBS and WhatsApp |
| Fix Routing | reapplies safe Voicemeeter routing |
| Talk Live | mic live, music lowered |
| OBS Start | starts OBS recording |
| Music On | music to room/OBS/Zoom or WhatsApp send |
| Music Low | background music level |
| Music High | higher music level |
| Music Off | mutes music and removes it from B2 |
| OBS Stop | stops OBS recording |
| OBS Pause | pauses active OBS recording |
| OBS Resume | resumes OBS recording |
| Make MP3 | converts newest OBS recording to compressed MP3 |
| Pre Service | starts pre-service announcements |
| Stop Room | stops spots, stops OBS recording, closes OBS/VLC/WhatsApp/Voicemeeter |

Prayer Room 2:

| Button | Action |
| --- | --- |
| Mic Mute | removes SM58 from OBS/Zoom/WhatsApp/B3 |
| Mic Live | restores SM58 to B1/B2/B3 |
| Caller Mute | mutes Zoom/WhatsApp caller return from room/OBS |
| Caller Live | restores caller to room/OBS only |
| Panic Safe | emergency mute/safe state |
| Open Recs | opens OBS recording folder |
| WA Group | opens WhatsApp group |
| Ceiling | routes A1 to Focusrite room speakers |
| Headphones | routes A1 to Realtek headphones |
| Track 1 | plays configured track 1 through Cable B |
| Track 2 | plays configured track 2 through Cable B |
| Track 3 | plays configured track 3 through Cable B |
| Track 4 | plays configured track 4 through Cable B |
| Track 5 | plays configured track 5 through Cable B |

Recording:

| Button | Action |
| --- | --- |
| REAPER Rec | opens backup project and starts REAPER recording |
| REAPER Stop | stops REAPER and converts new WAV files to MP3 |
| OBS Start | starts OBS recording |
| OBS Stop | stops OBS recording |
| Make MP3 | converts newest OBS recording to MP3 |
| Open Recs | opens recording folder |
| YT MP3 | prompts for a YouTube URL and converts permitted audio to MP3 |
| Browser Audio | routes browser audio to Cable B/Voicemeeter |

Spots:

| Button | Action |
| --- | --- |
| Today | plays today's spot with worship background |
| Lundi | Monday spot |
| Mardi | Tuesday spot |
| Mercredi | Wednesday spot |
| Jeudi | Thursday spot |
| Vendredi | Friday spot |
| Spots Off | stops spot loop and music |
| IEP | plays `Ali-impossible-possble_v3.mp3` with same spot loop settings |

Zoom Test:

| Button | Action |
| --- | --- |
| Zoom Ready | closes Zoom, applies Voicemeeter/Windows/Zoom audio settings, launches Zoom |
| Open Zoom | opens Zoom only |
| Open OBS | refreshes OBS presenter scene and opens OBS |
| Fix Routing | reapplies safe routing |
| Full Test | runs service test |
| REAPER Rec | starts REAPER backup recording |
| REAPER Stop | stops REAPER backup recording and converts MP3s |
| OBS Start | starts OBS recording |
| OBS Stop | stops OBS recording |

Plugins required:

- Uses built-in Stream Deck `Open` actions and folder actions.
- A Zoom plugin was visible in the Stream Deck app, but the current Prayer Room buttons do not depend on it.

Icons/files:

- Folder icon source: `assets\stream-deck\prayer-room-folder.png`
- Zoom presenter: `assets\presenter-le-cri-du-soir-zoom.png`

## 10. Normal Service Workflow

Startup order:

1. Turn down room amplifier/ceiling speaker volume before starting.
2. Press `Start Room` for the WhatsApp production flow, or press `Zoom Ready` for Zoom test flow.
3. Confirm Voicemeeter opens.
4. Confirm routing is applied:
   - Strip 1 mic: B1/B2/B3 on, A1 off.
   - Strip 2 caller return: A1/B1 on, B2 off.
   - Strip 3 music: A1/B1/B2 on when music is active.
5. Confirm OBS opens with profile `Prayer Room`, scene collection `Prayer Room`, scene `Prayer Room`.
6. For Zoom migration service, press `Open OBS` in `Zoom Test` to ensure the Zoom presenter image is loaded.
7. Start Zoom manually or with `Open Zoom` / `Zoom Ready`.
8. In Zoom, verify mic/speaker before members join.
9. Start REAPER backup with `REAPER Rec` if using backup recording.
10. Start OBS recording with `OBS Start`.

Pre-service checks:

- Press `Fix Routing`.
- Speak into SM58 and confirm OBS/Voicemeeter B1 meter moves.
- Confirm Zoom remote tester hears SM58.
- Play music/track and confirm Zoom remote tester hears music.
- Confirm caller/participant return audio is heard in room/headphones and records to OBS.
- Confirm caller/participant return does not return to B2.
- Confirm `OBS Start` and `OBS Stop` work before service if not already recording.
- Confirm `REAPER Rec` and `REAPER Stop` work before service if REAPER is being used.

WhatsApp host flow:

- Press `WA Group` to open the group.
- Host starts WhatsApp group call manually if WhatsApp is being used.
- Keep host account unmuted only when WhatsApp needs to receive B2.

Zoom host flow:

- Use scheduled Zoom meeting link.
- Members should join through the full link or QR, not by typing the meeting ID.
- Participants should be muted upon entry.
- Host verifies Zoom audio devices after join:
  - Mic: B2
  - Speaker: Cable A

During service:

- Speaking: use `Talk Live` or `Mic Live`.
- Music/background: use `Music On`, `Music Low`, `Music High`, `Music Off`, or Track 1-5.
- Spots: use daily spot buttons before service; use `Spots Off` to stop.
- Private/off-record moment: use `OBS Pause`, then `OBS Resume`.
- Emergency: use `Panic Safe`.

Shutdown order:

1. Stop music/spots with `Music Off` or `Spots Off`.
2. Stop OBS recording with `OBS Stop`.
3. Stop REAPER recording with `REAPER Stop`.
4. End Zoom/WhatsApp call manually.
5. Press `Stop Room` to close OBS, VLC, WhatsApp, and Voicemeeter.
6. Turn down the room amplifier before powering down.

## 11. Routing Goals For Mac

Audio that must go to Zoom:

- SM58 host mic
- Music/tracks/spots when enabled
- Optional browser audio when intentionally routed
- Not Zoom's own return audio
- Not WhatsApp caller return by default

Audio that must go to OBS:

- Final program mix from B1 equivalent:
  - SM58
  - Zoom/WhatsApp participant/caller return
  - Music/tracks/spots/browser audio
- Presenter image/video scene

Audio that must go to WhatsApp:

- If WhatsApp is used as backup call: SM58 and music/program send through B2 equivalent
- WhatsApp should not receive its own return audio

Audio that must go to headphones/monitors:

- Participant/caller return
- Music/tracks/spots/browser audio
- SM58 only when deliberately self-monitoring

Audio that must be excluded:

- Zoom return audio must not feed Zoom microphone.
- WhatsApp return audio must not feed WhatsApp microphone.
- SM58 should not feed ceiling speakers during live service unless intentionally self-monitoring at safe levels.
- Browser/system audio should not bypass the controlled virtual cable/Voicemeeter route if it needs to be recorded or sent to Zoom.

Mix-minus needs:

- Zoom needs a mix-minus of everything except Zoom's own return.
- WhatsApp needs a mix-minus of everything except WhatsApp's own return.
- OBS/REAPER B1 equivalent should record the full program mix.
- REAPER B3 equivalent should record isolated SM58.

## 12. Files / Repos / Configs

Repo path:

```text
C:\Users\tonyf\Documents\Codex-Projects\prayer-room-audio-control
```

Branch:

```text
zoom-service-transition
```

Primary config:

```text
scripts\prayer-room.config.ps1
```

Startup/shutdown:

```text
Start-PrayerRoom.bat
Stop-PrayerRoom.bat
scripts\Start-PrayerRoom.ps1
scripts\Stop-PrayerRoom.ps1
```

OBS:

```text
exports\windows-production-setup\obs\profile-Prayer Room\basic.ini
exports\windows-production-setup\obs\scenes\Prayer Room.json
```

REAPER:

```text
programs\reaper-backup\Prayer Room REAPER Backup.rpp
exports\windows-production-setup\reaper\Prayer Room REAPER Backup.rpp
```

Stream Deck:

```text
scripts\Install-StreamDeckExtraButtons.ps1
exports\windows-production-setup\streamdeck
```

Voicemeeter:

```text
scripts\Apply-Voicemeeter-PrayerRoom.ps1
exports\windows-production-setup\voicemeeter\Apply-Voicemeeter-PrayerRoom.ps1
```

Zoom:

```text
scripts\Set-PrayerRoomZoomAudio.ps1
docs\zoom-transition.md
assets\presenter-le-cri-du-soir-zoom.png
assets\presenter-le-cri-du-soir-zoom.jpg
```

WhatsApp:

```text
scripts\Open-WhatsAppGroup.ps1
scripts\Prepare-WhatsAppServiceCall.ps1
```

Music/media:

```text
C:\Users\tonyf\Music\worship sounds.mp3
C:\Users\tonyf\Music\Prayer Room YouTube Audio\output
C:\Users\tonyf\Music\spots\daily\V3
C:\Users\tonyf\Music\output\1_worship sounds_(Instrumental).mp3
C:\Users\tonyf\Music\music\Sound_Background_Music.mp3
announcements
```

Current export bundle:

```text
exports\windows-production-setup
```

What was exported:

- OBS Prayer Room profile `basic.ini`
- OBS Prayer Room scene collection JSON
- REAPER backup `.rpp` snapshot
- Stream Deck profile/child-folder manifests
- Voicemeeter routing script
- primary prayer room config
- mode/routing scripts for Zoom and Voicemeeter
- Windows computer info
- installed audio/camera/media devices
- app version inventory

Not exported:

- Native Voicemeeter `.xml` or `.vban` settings file
- Real screenshots of Windows Sound, Zoom settings, or WhatsApp settings
- Native Stream Deck `.streamDeckProfile` export
- Full media library/audio files

## 13. Open Questions

Items Codex could not determine from repo/config:

- Exact Stream Deck hardware model. The app is installed and the profile works, but the device model should be confirmed.
- Exact Focusrite interface model. Windows reports `Focusrite USB Audio`; host should confirm Scarlett model/generation.
- Exact microphone model chain. The setup uses SM58 and screenshots showed Shure BLX88; confirm wired vs wireless SM58 chain used for production.
- Internet connection type: Wi-Fi or Ethernet.
- Current Zoom camera policy: `HP True Vision HD Camera` vs `OBS Virtual Camera`.
- Whether Zoom participant video can be administratively locked off for this meeting/account.
- Exact current Zoom noise suppression/original sound settings after manual changes.
- Exact WhatsApp in-app dropdown state after the latest restart.
- Exact Voicemeeter sample rate/buffer at the time of service.
- Whether REAPER master send should be disabled in the generated project; current notes and track template should be reconciled.
- Whether a native Voicemeeter settings file can be exported manually from Voicemeeter Potato menu for the migration package.
- Whether a native Stream Deck profile export is needed in addition to the copied manifests.

Host preference items:

- Should Zoom fully replace WhatsApp for live service immediately, or continue parallel testing for one week?
- Should OBS record Zoom video, only the presenter, or eventually a Zoom gallery/speaker view?
- Should Mac setup prioritize Loopback-only routing, REAPER-centered routing, or a hybrid Loopback + REAPER + OBS layout?
