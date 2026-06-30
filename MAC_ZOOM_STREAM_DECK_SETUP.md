# Mac Zoom Stream Deck Setup

Use this handoff on the Mac to rebuild the current Le Cri Du Soir Zoom service controls.

The Windows setup is the source of truth. The Mac should reproduce the same behavior, even if the Mac uses different audio tools such as Loopback, BlackHole, Audio Hijack, OBS, REAPER, or native Stream Deck actions.

## Goal

Build a Stream Deck folder for Zoom service with the same layout and behavior as the current Windows `Zoom Test` folder.

Run this Mac installer to add the folder to the active Stream Deck profile:

```bash
scripts/macos/Install-StreamDeck-ZoomTest-Mac.command
```

The installer backs up the current Stream Deck profile before adding the folders. It also generates quiet launcher apps under `local-generated/streamdeck-apps` so Stream Deck buttons do not open a Terminal window for every command.

Normal service flow:

1. Press `Clean Reset` if anything is already open or confusing.
2. Press `Zoom Ready`.
3. Wait 30-45 seconds.
4. Confirm Zoom uses OBS Virtual Camera and the program audio device.
5. When service begins, stay on `Presenter`, or press `Countdown` first if you want the countdown waiting screen.
6. Use `Music Low`, `Music High`, `Music On`, or `Music Off` from `Play Room 1` for background music level.
7. Use `REAPER Rec` for the independent backup recording when needed.

Service schedule:

- Monday-Friday
- 8:00 PM - 9:30 PM Central Time

## Assets Included In This Repo

Background music:

```text
assets/zoom/background/Sound_Background_Music.mp3
```

Daily Zoom presenters:

```text
assets/zoom/presenters/lundi.png
assets/zoom/presenters/mardi.png
assets/zoom/presenters/mercredi.png
assets/zoom/presenters/jeudi.png
assets/zoom/presenters/vendredi.png
```

Countdown page:

```text
assets/zoom-countdown.html
```

The Mac setup should use these repo files directly or copy them into a stable local folder.

## Stream Deck Folder Layout

Create two folders named:

```text
Zoom Test
Play Room 1
```

Use this exact 5-column, 3-row layout:

```text
Back        | Zoom Ready | Open Zoom  | Open OBS  | VCam On
Countdown   | Presenter  | Fix Routing| OBS Start | OBS Stop
Full Test   | REAPER Rec | REAPER Stop| VCam Off  | Clean Reset
```

Recommended colors:

```text
Zoom Ready  #2d8cff
Open Zoom   #8ecae6
Open OBS    #ff595e
VCam On     #80ed99
Countdown   #00aaff
Presenter   #ffd166
Fix Routing #ffd166
OBS Start   #ff595e
OBS Stop    #ffb3c1
Full Test   #32d26f
REAPER Rec  #ff595e
REAPER Stop #80ed99
VCam Off    #ef476f
Clean Reset #ff9f1c
```

Use this exact `Play Room 1` 5-column layout:

```text
Back        | Music On   | Music Low  | Music High | Music Off
            | Phones     | KRK Mono   | Worship    |
```

`Music On` starts/restarts background music at normal service level.
`Music Low` restarts it lower for speaking.
`Music High` restarts it higher for pre-service or testing.
`Music Off` stops background music.
`Phones` sets Loopback monitoring to normal Scarlett stereo outputs for the Shure SRH440A headphones.
`KRK Mono` sums the local monitor feed to Scarlett Solo Line Output 1 / Left for one KRK monitor.
`Worship` starts/restarts `/Users/tonyfieit/Documents/Music/worship sounds.mp3` through the same service music path.

## Button Behavior To Rebuild

`Clean Reset`

- Stop Zoom.
- Stop OBS.
- Stop VLC or any media player used for service audio.
- Stop/release old background music playback.
- Leave Loopback open and quiet.
- After this, the next step is always `Zoom Ready`.

`Zoom Ready`

- Close stale Zoom, OBS, and media player processes.
- Use the existing repaired Loopback routing without closing or restarting Loopback.
- Set Zoom audio devices.
- Launch Zoom.
- Launch OBS with the Prayer Room profile/scene collection.
- Install or refresh the Zoom scenes.
- Enable local OBS WebSocket scene switching.
- Confirm OBS records `LC Program Record`.
- Confirm REAPER backup recording uses `LC Program Record`.
- Start OBS Virtual Camera.
- Switch OBS to `Zoom Presenter`.
- Start the 30-minute background music using `assets/zoom/background/Sound_Background_Music.mp3`.
- Send the MP3 directly into `LC Service Send`, `LC Program Record`, and Scarlett Solo monitoring with FFmpeg/CoreAudio. Zoom receives it as part of the microphone feed, OBS records it as part of the program mix, and the host can hear it in the Scarlett headphones.
- Keep the music safe for Zoom by lowering the audio before it reaches Zoom.
- Open Loopback only if it is not already open. Do not close or reopen Loopback when it is already running.

`Open Zoom`

- Launch Zoom only.

`Open OBS`

- Launch OBS only using the Prayer Room profile/scene collection.

`VCam On`

- Start OBS Virtual Camera.

`VCam Off`

- Stop OBS Virtual Camera.

`Countdown`

- Switch OBS live to the `Zoom Countdown` scene.
- Start or restart the 30-minute countdown.
- Start or restart quiet background music directly into `LC Service Send`, `LC Program Record`, and Scarlett Solo monitoring.

`Presenter`

- Switch OBS live to the daily presenter image.
- Pick the file by weekday:
  - Monday: `lundi.png`
  - Tuesday: `mardi.png`
  - Wednesday: `mercredi.png`
  - Thursday: `jeudi.png`
  - Friday: `vendredi.png`
- Keep background music playing, but lower it for service speaking.

`Fix Routing`

- Reapply the full prayer-room audio routing if Loopback devices drift or audio is missing.
- Mic/program should go to Zoom.
- Zoom caller return should go to room/recording, not back to Zoom.

`OBS Start`

- Start OBS recording.

`OBS Stop`

- Stop OBS recording.

`Full Test`

- Run a pre-service check that verifies apps, audio routing, OBS, REAPER, and recording paths.

`REAPER Rec`

- Configure REAPER to use `LC Program Record` as its CoreAudio input and `Scarlett Solo 4th Gen` as its output.
- Open the backup project in `~/Movies/Le Cri Du Soir REAPER Backups/Le Cri Du Soir Backup.RPP`.
- Start REAPER backup recording from the stereo `LC Program Record` input pair.
- The generated project must not include unsupported `PROJECT_SRATE` or project-level `GUID` tokens.

`REAPER Stop`

- Stop REAPER backup recording. Backup media is saved in `~/Movies/Le Cri Du Soir REAPER Backups`.

## OBS Setup

OBS should provide the video that Zoom users see.

Required camera selected in Zoom:

```text
OBS Virtual Camera
```

OBS scenes:

```text
Zoom Countdown
Zoom Presenter
```

`Zoom Countdown`:

- Browser source
- URL/file: `assets/zoom-countdown.html`
- Query string: `?minutes=30`
- Size: 1920 x 1080
- FPS: 30

`Zoom Presenter`:

- Image source
- File selected by weekday from `assets/zoom/presenters`
- Full-frame 1920 x 1080 fit/fill

Audio source for recording:

- Use `LC Program Record`.
- This is the final program/recording mix.
- It contains host mic, background music, and Zoom participant return.
- It must not feed back into the Zoom microphone.

OBS Virtual Camera:

- The virtual camera must follow the active OBS program scene.
- Do not pin OBS Virtual Camera to `Zoom Presenter`.
- When OBS changes to `Zoom Countdown`, Zoom should see `Zoom Countdown`.
- When OBS changes to `Zoom Presenter`, Zoom should see `Zoom Presenter`.

## Current Windows Zoom Settings

These are the settings we settled on for the Windows system. Use Mac equivalents.

Zoom camera:

```text
OBS Virtual Camera
```

Zoom microphone on Windows:

```text
Voicemeeter Out B2 (VB-Audio Voicemeeter VAIO)
```

Mac equivalent:

```text
Prayer Room Program Send
```

This device should contain:

- SM58/host mic
- Background music
- Any planned program audio

The Scarlett mic source is software-boosted by about `+12 dB` inside the Loopback service/program devices because the Mac test recordings were too low.

It must not contain:

- Zoom participants returning back into Zoom

Zoom speaker on Windows:

```text
CABLE-A Input (VB-Audio Cable A)
```

Mac equivalent:

```text
Zoom Return / Caller Return virtual input
```

This sends Zoom participant audio into the mixer/monitor/recording path.

Important Zoom audio settings:

```text
Original Sound for Musicians: On/available
High-fidelity music mode: On
Echo cancellation: Off if Zoom allows it
Stereo audio: On if available and stable
Noise removal/default processing: Avoid for music tests
Automatically adjust microphone volume: Off if available
Spatial audio: Off
Additional ringtone device: Off
```

Meeting settings:

```text
Mute participants upon entry: On
Waiting Room: Off for easy service entry, unless security requires it
Passcode: On
Embed passcode in invite link for one-click join: On
Only authenticated users can join: Off
Participant video: Off where available
Host video: Off by default
Participants can join before host / join anytime: On if using pre-service music
```

## Audio Routing Goal

Program send to Zoom:

```text
Host mic + background music -> Zoom microphone/program device
```

Zoom return:

```text
Zoom participant audio -> LC Zoom Return -> room/headphones + LC Program Record -> OBS/REAPER recording
```

Do not route:

```text
Zoom participant audio -> Zoom microphone/program device
```

That creates echo.

Background music:

- Use `assets/zoom/background/Sound_Background_Music.mp3`.
- Use `/Users/tonyfieit/Documents/Music/worship sounds.mp3` for the `Worship` button.
- Lower it before sending to Zoom to prevent cracking.
- Windows used 25% pre-rendered audio and then live gain control.
- Service background low level is about `-24 dB`.
- Normal/high level is `0 dB` on the player gain, after the pre-lowered file.

Local monitoring:

- Use `Phones` while the microphone is live.
- Use `KRK Mono` only for testing/playback or when the microphone is muted, because an open speaker near a live mic can cause feedback.
- KRK mono mode assumes the single KRK is connected to Scarlett Solo Line Output 1 / Left.
- If Scarlett Solo mirrors line outputs into the headphone jack, software cannot fully mute only one of those physical outputs. Use the KRK speaker volume/power as the final safety control.

## Mac Codex Prompt

On the Mac computer, give Codex this:

```text
Clone/pull the prayer-room-audio-control repo on branch zoom-service-transition.
Read MAC_ZOOM_STREAM_DECK_SETUP.md.
Rebuild the Stream Deck Zoom Test folder exactly from the button layout in that file.
Use `assets/zoom/background/Sound_Background_Music.mp3` for Zoom countdown/background music. The Mac Zoom music button sends it directly to `LC Service Send`, `LC Program Record`, and Scarlett Solo monitoring; VLC is optional for manual playback but is not required for the Zoom feed.

When the music starts, it runs headless in the background through FFmpeg and logs to `/tmp/lc-zoom-background-music-launcher.log`. `Music On`, `Music Low`, and `Music High` replace the previous music process instead of stacking players. `Music Off`, `Clean Reset`, or `Stop-BackgroundMusic.command` stops it.
Use assets/zoom/presenters/lundi.png through vendredi.png for daily presenter scenes.
Configure OBS with Zoom Countdown and Zoom Presenter scenes, start OBS Virtual Camera, and make Zoom use OBS Virtual Camera. OBS Virtual Camera must follow the active program scene so Zoom sees Countdown when OBS is on Countdown and Presenter when OBS is on Presenter.
Configure the Mac audio routing so Zoom microphone receives only the program send and Zoom speaker returns to the mixer/recording path without echo. Configure OBS and REAPER to record `LC Program Record`.
Document any Mac-specific device names you create.
```

## Files To Verify After Pulling

```text
MAC_ZOOM_STREAM_DECK_SETUP.md
assets/zoom/background/Sound_Background_Music.mp3
assets/zoom/presenters/lundi.png
assets/zoom/presenters/mardi.png
assets/zoom/presenters/mercredi.png
assets/zoom/presenters/jeudi.png
assets/zoom/presenters/vendredi.png
assets/zoom-countdown.html
```

## Notes

- Windows `.bat` and `.ps1` files are not expected to run on Mac.
- Recreate behavior, not literal Windows scripts.
- Keep the Zoom participant return out of the Zoom microphone/program send.
- Test with a real remote Zoom caller before service.
