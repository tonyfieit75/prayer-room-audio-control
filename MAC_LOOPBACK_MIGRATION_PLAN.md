# Le Cri Du Soir Mac Loopback Migration Plan

This plan translates the working Windows Voicemeeter Potato prayer-room setup to Mac.

Mac target:

- Mac: Apple M2 Pro
- macOS: Sonoma 14.6.1
- Audio router: Loopback
- Recorder/video scene: OBS Studio
- Service room: Zoom
- Communication/backup: WhatsApp
- Audio interface: Focusrite Scarlett 4i4 3rd Gen
- Microphone: Shure SM58, wired
- Amplifier: Fosi amplifier
- Room speakers: Polk RC80i ceiling speakers, wired
- Host monitoring: Focusrite headphones
- Streaming: none for now

Installed Mac software:

- OBS Studio
- VLC
- REAPER
- Zoom
- WhatsApp Mac desktop app
- Stream Deck
- Loopback

Current app paths:

- Focusrite Control: `/Applications/Focusrite Control.app`
- Loopback: `/Applications/Loopback.app`
- OBS Studio: `/Applications/OBS.app`
- Zoom: `/Applications/zoom.us.app`
- WhatsApp: `/Applications/WhatsApp.app`
- VLC: `/Applications/VLC.app`
- REAPER: `/Applications/REAPER.app`
- Stream Deck: `/Applications/Elgato Stream Deck.app`

Current hardware connection:

- SM58 connected to Scarlett 4i4
- Scarlett 4i4 connected to Mac
- Scarlett 4i4 connected to Fosi amplifier
- Fosi amplifier connected to Polk RC80i ceiling speakers
- macOS sees Scarlett 4i4 and shows SM58 signal
- Focusrite control software is installed
- Focusrite Control shows sync locked at 48 kHz

## Goal

Use Zoom as the main Le Cri Du Soir service room Monday-Friday from 8:00 PM to 9:30 PM Central, while keeping WhatsApp available for communication and backup.

OBS records the service locally. It does not stream for now.

## Important Mac Difference

Voicemeeter Potato is Windows-only. On Mac, Loopback replaces the Voicemeeter routing layer.

The Mac setup should preserve the Windows routing logic:

```text
SM58 + music -> Zoom send
Zoom return -> room/headphones + OBS recording
Zoom return -> never back into Zoom
WhatsApp return -> communication/backup path
WhatsApp return -> never back into WhatsApp
Full program mix -> OBS recording
Mic-only path -> optional REAPER backup
```

## Recommended Loopback Devices

Create these virtual devices in Loopback.

### 1. LC Service Send

This is the microphone/program feed used by Zoom and, when needed, WhatsApp.

Sources:

- Focusrite Scarlett input with SM58
- VLC or other music app when music should be heard by Zoom
- Browser audio only when intentionally used for service audio

Do not include:

- Zoom audio
- WhatsApp audio

Use this device as:

- Zoom microphone
- WhatsApp microphone only when WhatsApp is being used as the backup call/service room

### 2. LC Program Record

This is the OBS recording mix, equivalent to Voicemeeter B1.

Sources:

- Focusrite Scarlett input with SM58
- VLC/music/spots/announcements
- Zoom return audio
- WhatsApp return audio only when it is intentionally part of the service

Use this device as:

- OBS audio input source
- Optional REAPER final-mix backup input

### 3. LC Zoom Return

This captures Zoom participant audio separately.

Sources:

- Zoom

Monitors:

- Focusrite Scarlett outputs feeding the Fosi amplifier and ceiling speakers, when room playback is needed
- Headphones, when private monitoring is needed

Use this device as:

- Zoom speaker/output destination
- A source into `LC Program Record`

Do not send this device into `LC Service Send`.

### 4. LC WhatsApp Return

This captures WhatsApp caller audio separately for communication and backup.

Sources:

- WhatsApp

Monitors:

- Headphones by default
- Focusrite Scarlett room output only when WhatsApp needs to be heard in the room

Use this device as:

- WhatsApp speaker/output destination
- A source into `LC Program Record` only when WhatsApp is part of the service recording

Do not send this device into `LC Service Send`.

### 5. LC Mic Backup

This is optional but recommended if REAPER will continue to record a clean mic-only backup.

Sources:

- Focusrite Scarlett input with SM58 only

Use this device as:

- REAPER mic-only backup input

Do not include:

- Zoom
- WhatsApp
- Music
- Browser audio

## App Settings

### Focusrite Software

The Scarlett 4i4 3rd Gen is visible to macOS, passing SM58 signal, and Focusrite control software is installed.

Use the Focusrite control software to confirm:

- sample rate is 48 kHz
- outputs 1/2 feed the Fosi amplifier path
- headphone monitoring is available
- direct monitoring is not creating an unwanted second copy of the mic
- firmware is current, if the app offers an update

For the live service, avoid uncontrolled direct monitoring to the ceiling speakers.

### Zoom

Set Zoom audio devices:

| Setting | Device |
| --- | --- |
| Microphone | `LC Service Send` |
| Speaker | `LC Zoom Return` |

Recommended Zoom audio settings:

- Enable Original Sound for Musicians if music quality is important.
- Turn noise suppression down or off for music tests.
- Mute participants on entry.
- Keep participant audio out of `LC Service Send` to prevent echo.

Zoom video:

- Use OBS Virtual Camera.
- OBS should provide the presenter/service visual to Zoom.

### WhatsApp

Use the WhatsApp Mac desktop app as communication and backup.

Set WhatsApp audio devices:

| Setting | Device |
| --- | --- |
| Microphone | `LC Service Send` only when WhatsApp needs service audio |
| Speaker | `LC WhatsApp Return` |

Safe default:

- WhatsApp audio should go to headphones for backstage communication.
- WhatsApp audio should not go into Zoom by default.
- WhatsApp audio should not be sent back into WhatsApp.

### OBS

OBS is recording only for now.

Use the stable direct mic source first:

| Source | Device |
| --- | --- |
| `Scarlett 4i4 USB` | `Scarlett 4i4 USB` |

Do not make the SM58 depend on Loopback for the first production service. The direct Scarlett path has been verified and is the stable baseline. Add Zoom return and music as separate recording sources only after the live Zoom room is stable.

Locked OBS voice baseline:

- Audio input: `Scarlett 4i4 USB`
- Mono/center enabled on the source
- Gain filter: `SM58 Gain +15 dB`
- Verified recording: `2026-06-19 23-21-25.mkv`
- Verified level: average about `-32.7 dB`, peak about `-14.5 dB`

Recommended OBS settings:

- Recording format: `mkv`
- Audio sample rate: 48 kHz
- Base canvas: 1920x1080
- Output: 1280x720
- FPS: 30
- Use the existing presenter image for the `Prayer Room` scene.
- Keep Desktop Audio disabled unless there is a specific reason to enable it.

Do not stream yet.

### REAPER

Use REAPER as a backup recorder, not the main live router at first.

Recommended tracks:

| Track | Input | Purpose |
| --- | --- | --- |
| `1 FINAL MIX - LC Program Record` | `LC Program Record` | backup of OBS recording audio |
| `2 SM58 MIC ONLY - LC Mic Backup` | `LC Mic Backup` or direct Focusrite input | clean mic repair track |

If REAPER causes monitoring confusion, disable REAPER live monitoring and let Loopback handle routing.

### VLC / Music

Use VLC or the existing preferred music app for tracks, spots, and announcements.

For service audio, add VLC as a source in:

- `LC Service Send`, when Zoom should hear the music
- `LC Program Record`, when OBS should record the music
- Room/headphone monitor, when the host should hear the music

## Room Speakers And Headphones

The Fosi amplifier and Polk RC80i ceiling speakers should receive controlled room audio from the Focusrite Scarlett outputs.

Safe default:

- Zoom return: allowed to room speakers/headphones
- Music: allowed to room speakers/headphones
- SM58: not sent loudly to ceiling speakers during service
- Host monitoring: Focusrite headphones

The SM58 should only be sent to room speakers for deliberate self-monitoring or testing at low volume. This prevents feedback.

Current physical wiring:

- SM58 into Scarlett 4i4 input 1
- Scarlett 4i4 outputs 1/2 to Fosi amplifier
- Fosi amplifier to Polk RC80i ceiling speakers
- Host headphones connected to the Scarlett headphone output

## Stream Deck Button Mapping

Keep the Windows button meanings, but implement them with Mac apps and Loopback/OBS controls.

| Button | Mac behavior |
| --- | --- |
| Start Room | Open Loopback, OBS, Zoom, WhatsApp |
| Fix Routing | Reopen/check Loopback devices and app audio selections |
| Talk Live | Mic live, music lowered |
| Music On | Music to Zoom, OBS, and room |
| Music Low | Music to Zoom/OBS/room at background level |
| Music High | Music raised for listening |
| Music Off | Stop or mute music source |
| Mic Mute | Mute/remove SM58 from `LC Service Send` and `LC Program Record` |
| Mic Live | Restore SM58 to service send and recording |
| Caller Mute | Mute Zoom return from room/OBS |
| Caller Live | Restore Zoom return to room/OBS, never to Zoom send |
| Panic Safe | Mute room output, mic send, music send |
| OBS Start | Start OBS recording |
| OBS Stop | Stop OBS recording |
| OBS Pause | Pause OBS recording |
| OBS Resume | Resume OBS recording |
| REAPER Rec | Start REAPER backup recording |
| REAPER Stop | Stop REAPER backup recording |
| WA Group | Open WhatsApp group |
| Open Zoom | Open Zoom |
| Open OBS | Open OBS Prayer Room scene |

## Mac Helper Scripts

Initial helper scripts live in:

```text
scripts/macos/Check-LeCriDuSoir-Mac.command
scripts/macos/Start-LeCriDuSoir-Mac.command
```

`Check-LeCriDuSoir-Mac.command` checks which service apps are visible to macOS command-line discovery and prints the manual confirmations still required.

`Start-LeCriDuSoir-Mac.command` opens the service apps it can find:

- Focusrite Control
- Loopback
- OBS Studio
- Zoom
- WhatsApp
- VLC
- REAPER
- Stream Deck

Current command-line discovery originally saw:

- Focusrite Control
- Zoom
- VLC

Loopback was initially found running from:

```text
/Users/tonyfieit/Downloads/Loopback.app
```

It has been moved to:

```text
/Applications/Loopback.app
```

Loopback preference paths were updated to point to the `/Applications` copy. The helper scripts also check Downloads and `~/Library/Application Support` as fallbacks.

These scripts do not yet create Loopback devices or change Zoom/OBS/WhatsApp audio dropdowns. Those settings may require one-time manual setup inside each app because macOS and the apps protect microphone, audio capture, and automation permissions.

Loopback devices have been created and configured for Zoom routing:

- `LC Service Send`: Scarlett 4i4 input 1, centered to both left and right channels
- `LC Service Send`: VLC background music source
- `LC Zoom Return`: pass-thru device for Zoom speaker/output
- `LC WhatsApp Return`: pass-thru device for WhatsApp speaker/output

Readiness check now detects all required service apps in `/Applications`.

OBS has been configured on macOS:

- Profile: `Prayer Room`
- Scene collection: `Prayer Room`
- Scene: `Prayer Room`
- Presenter images: `assets/presenters/lundi.png` through `assets/presenters/vendredi.png`
- Weekday presenter launcher: `scripts/macos/Start-Today-Presenter-Camera.command`
- Audio input: `Scarlett 4i4 USB`
- Audio source mode: mono/center
- Audio filter: `SM58 Gain +15 dB`
- Recording path: `/Users/tonyfieit/Movies/Prayer Room Recordings`
- Recording format: `mkv`
- Streaming: not configured

Remaining one-time app dropdown choices:

- Zoom microphone: `LC Service Send`
- Zoom speaker: `LC Zoom Return`
- Zoom camera: `OBS Virtual Camera`
- WhatsApp microphone: muted or `LC Service Send` only when WhatsApp needs service audio
- WhatsApp speaker: `LC WhatsApp Return`

Background music:

- Folder: `/Users/tonyfieit/Music/Le Cri Du Soir/Background`
- Start script: `scripts/macos/Start-BackgroundMusic.command`
- Stop script: `scripts/macos/Stop-BackgroundMusic.command`
- Stream Deck setup notes: `docs/mac-stream-deck-setup.md`

## Pre-Service Sound Check

Before the first full service on Mac:

1. Turn the Fosi amplifier low.
2. Open Loopback and confirm all `LC` devices are present.
3. Open OBS and confirm the `Scarlett 4i4 USB` meter moves when speaking into the SM58.
4. Join a Zoom test meeting from another device.
5. Confirm the remote Zoom tester hears the SM58.
6. Play music and confirm the remote Zoom tester hears music only when music is intentionally enabled.
7. Ask the remote tester to speak.
8. Confirm their Zoom audio is heard in headphones or ceiling speakers.
9. Confirm OBS records the SM58.
10. Confirm the remote tester does not hear their own voice echoed back.
11. Open WhatsApp and confirm it can still be used for communication.
12. Confirm WhatsApp audio does not leak into Zoom unless intentionally bridged.
13. Start and stop an OBS recording.
14. Play the OBS recording in VLC and confirm the SM58 is recorded clearly.

## Safe Service Defaults

Use these as the normal state:

- Zoom microphone: `LC Service Send`
- Zoom speaker: `LC Zoom Return`
- Zoom camera: `OBS Virtual Camera`
- OBS audio: `Scarlett 4i4 USB`
- WhatsApp speaker: `LC WhatsApp Return`
- WhatsApp microphone: muted or `LC Service Send` only when needed
- SM58 to ceiling speakers: off
- Zoom return to Zoom send: off
- WhatsApp return to WhatsApp send: off
- Streaming: off

## Open Items

- Confirm macOS sees Scarlett 4i4 inputs and outputs.
- Confirm Focusrite control software is set to 48 kHz and outputs 1/2 feed the room path.
- Confirm Loopback has permission to capture Zoom, WhatsApp, VLC, and OBS as needed.
- Confirm whether REAPER backup recording is required immediately for the first Mac test.
