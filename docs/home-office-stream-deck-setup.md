# Home Office Mac Stream Deck Setup

Use the Stream Deck app to create a home-office profile with buttons that run Mac `.command` files.

Do not point Stream Deck buttons to `.bat` files on this Mac. `.bat` files are Windows-only.

## Zoom Test Folder

Create a Stream Deck folder named:

```text
Zoom Test
```

Use this exact 5-column, 3-row layout from `MAC_ZOOM_STREAM_DECK_SETUP.md`:

```text
Back        | Zoom Ready | Open Zoom  | Open OBS  | VCam On
Countdown   | Presenter  | Fix Routing| OBS Start | OBS Stop
Full Test   | REAPER Rec | REAPER Stop| VCam Off  | Clean Reset
```

## Zoom Test Buttons

| Button | Stream Deck action | File |
| --- | --- | --- |
| Back | Stream Deck folder back | Built-in Stream Deck back action |
| Zoom Ready | Open | `scripts/macos/ZoomTest-Zoom-Ready.command` |
| Open Zoom | Open | `scripts/macos/ZoomTest-Open-Zoom.command` |
| Open OBS | Open | `scripts/macos/ZoomTest-Open-OBS.command` |
| VCam On | Open | `scripts/macos/ZoomTest-VCam-On.command` |
| Countdown | Open | `scripts/macos/ZoomTest-Countdown.command` |
| Presenter | Open | `scripts/macos/ZoomTest-Presenter.command` |
| Fix Routing | Open | `scripts/macos/ZoomTest-Fix-Routing.command` |
| OBS Start | Open | `scripts/macos/ZoomTest-OBS-Start.command` |
| OBS Stop | Open | `scripts/macos/ZoomTest-OBS-Stop.command` |
| Full Test | Open | `scripts/macos/ZoomTest-Full-Test.command` |
| REAPER Rec | Open | `scripts/macos/ZoomTest-REAPER-Rec.command` |
| REAPER Stop | Open | `scripts/macos/ZoomTest-REAPER-Stop.command` |
| VCam Off | Open | `scripts/macos/ZoomTest-VCam-Off.command` |
| Clean Reset | Open | `scripts/macos/ZoomTest-Clean-Reset.command` |

`Zoom Ready` starts from a known-good service state: it opens the required apps, selects the correct presenter day, starts OBS Virtual Camera, restores `Mic Live`, then starts background music at the default low level.

If OBS is already open, `Zoom Ready` does not rewrite OBS files on disk. It uses the live OBS controls instead, so OBS cannot overwrite a repair when it exits.

For stability, music is sent into `LC Service Send`. `LC Program Record` records that `LC Service Send` music/program bus, the host mic, and `LC Zoom Return`. Do not route `LC Program Record` back into itself, and do not add a second OBS scene audio source for music.

## Music Folder

Create a Stream Deck folder named:

```text
Music
```

Use this layout:

```text
Back        | April Cantik | Worship    | Music Low | Music High
            | Music On     | Music Off  | Chrome Rec | Brahy
```

| Button | Stream Deck action | File |
| --- | --- | --- |
| April Cantik | Open | `scripts/macos/ZoomTest-April-Cantik.command` |
| Worship | Open | `scripts/macos/ZoomTest-Worship.command` |
| Music Low | Open | `scripts/macos/ZoomTest-Music-Low.command` |
| Music High | Open | `scripts/macos/ZoomTest-Music-High.command` |
| Music On | Open | `scripts/macos/ZoomTest-Music-On.command` |
| Music Off | Open | `scripts/macos/ZoomTest-Music-Off.command` |
| Chrome Rec | Open | `scripts/macos/ZoomTest-Chrome-Record.command` |
| Brahy | Open | `scripts/macos/ZoomTest-Brahy.command` |

`April Cantik` plays:

```text
~/Documents/Music/April-cantik.mp3
```

`Worship` plays:

```text
~/Documents/Music/worship sounds.mp3
```

`Brahy` plays the first 23:12 extracted from:

```text
~/Movies/Le Cri Du Soir REAPER Backups/01-LC Program Record Backup-260712_1852-01.wav
```

Saved as:

```text
~/Documents/Music/Brahy.mp3
```

## Chrome / YouTube Recording

Reaper records `LC Program Record`. The `Chrome Rec` button temporarily changes the Mac system output to `LC Program Record`, monitors that recording bus through the Scarlett, opens Google Chrome, and starts Reaper recording.

The home-office Loopback configuration also keeps Google Chrome in `LC Program Record`, but keeps Chrome out of `LC Service Send`. This means Chrome/YouTube audio can be captured by OBS/Reaper without being sent to Zoom by accident.

For a browser-only recording:

1. Open the `Music` folder on Stream Deck.
2. Press `Chrome Rec`.
3. Play the YouTube audio in Google Chrome.
4. Confirm Reaper meters move before leaving it unattended.
5. Listen through the Scarlett headphones/KRK and confirm you hear the same Chrome audio Reaper is recording.
6. Press `REAPER Stop` when finished. This restores the previous Mac system output, usually `Scarlett Solo 4th Gen`, and turns off the temporary browser-recording monitor.

If Reaper meters do not move, open Loopback and check `LC Program Record`. It should contain `Google Chrome`, `Pass-Thru`, and the Scarlett Solo microphone source. Do not use this browser route for copyrighted material unless Le Cri Du Soir has permission to record and share it.

## Prayer Room Utility Buttons

These can stay in the existing Prayer Room folder:

| Button | Stream Deck action | File |
| --- | --- | --- |
| Start Home | Open | `scripts/macos/Start-HomeOffice-Mac.command` |
| Check Home | Open | `scripts/macos/Check-HomeOffice-Mac.command` |
| Configure Home | Open | `scripts/macos/Configure-HomeOffice-Mac.command` |
| Music On | Open | `scripts/macos/Start-BackgroundMusic.command` |
| Music Off | Open | `scripts/macos/Stop-BackgroundMusic.command` |
| Presenter Today | Open | `scripts/macos/Start-Today-Presenter-Camera.command` |
| Cut Clean | Open | `scripts/macos/Prepare-Meditation-Recording.command` |
| Full Clean | Open | `scripts/macos/Clean-Full-Service-Recording.command` |
| Mic Mute | Open | `scripts/macos/ZoomTest-Mic-Mute.command` |
| Mic Live | Open | `scripts/macos/ZoomTest-Mic-Live.command` |

## Play Room 1 Recording Prep Buttons

Add these buttons to the `Play Room 1` folder:

```text
Cut Clean   | Full Clean   | Mic Mute   | Mic Live
```

`Cut Clean` prompts for an OBS recording file, a meditation start time, and a meditation end time. It prefers the matching same-day REAPER backup when available, cleans the audio, and writes an upload-safe MP3 under:

```text
~/Movies/Le Cri Du Soir Home Office Recordings/Extracted
```

`Full Clean` prompts for an OBS recording file, cleans the full service, and writes a compressed upload-safe MP3 to the same `Extracted` folder.

Both buttons create Mac `.mp3` files designed for the `80 MB` upload limit by using cleaned mono MP3 audio at 64 kbps. The cleanup chain reduces rumble/noise and levels the voice; it does not remove natural prayer pauses from the middle of a meditation.

## Host Mic Mute

Do not use Zoom's mute button when the room still needs to hear VLC/program audio. Keep Zoom set to:

```text
Microphone: LC Service Send
Speaker: LC Zoom Return
```

Use Stream Deck `Mic Mute` to mute only the Scarlett Solo source inside `LC Service Send` and `LC Program Record`. Program audio can continue to Zoom, and Zoom member voices can continue to reach the OBS/Reaper recording through `LC Program Record`. In the normal path, this button does not restart Loopback and does not mute the whole Loopback device.

Use Stream Deck `Mic Live` when the host needs to speak again. This unmutes Scarlett Solo input 2 in Loopback, copies that mono mic signal to both left and right, and keeps Loopback at unity gain. The SM7dB active preamp provides the needed mic gain before the Scarlett.

If OBS shows one `LC Program Record` meter but it does not move when the host speaks, the mic is still muted or the Scarlett source gain has dropped inside Loopback. Press `Mic Live`. The command first tries the normal Loopback UI control, then restores the engine gain and 100% LC bus levels directly so OBS/Reaper do not stay silent after a restart.

## Zoom Audio Choices

For the Zoom service:

```text
Camera: OBS Virtual Camera
Microphone: LC Service Send
Speaker: LC Zoom Return
```

`LC Service Send` contains the host microphone and direct background/program music. It must not contain Zoom return audio.

Monitoring:

- Shure SRH440A headphones stay connected to the Scarlett Solo headphone output.
- `LC Zoom Return` monitors through the Scarlett Solo, so Zoom participant audio reaches the headphones.
- Keep the KRK powered off or turned down while the microphone is live.
- When the KRK is connected, use Scarlett Solo Line Output 1 / Left with a balanced 1/4-inch TRS cable.
- For a matched KRK pair, connect left to Scarlett Output 1 and right to Output 2, then press `KRK Stereo`. This changes only local monitoring; Zoom/OBS program audio remains stereo and the microphone remains centered mono.

## First Test Order

1. Press `Check Home`.
2. Confirm Scarlett Solo 4th Gen appears in macOS audio devices.
3. Press `Configure Home` once after backups are ready.
4. Press `Zoom Ready`.
5. Confirm Zoom microphone and speaker selections.
6. Speak into the SM7dB and verify Zoom receives voice.
7. Confirm Zoom camera is `OBS Virtual Camera`.
8. Press `Countdown` and verify the countdown scene fills Zoom.
9. Press `Presenter` and verify the weekday presenter fills Zoom.
10. Make a short OBS recording with `OBS Start` and `OBS Stop`.
11. Confirm the remote Zoom tester hears voice and optional music without echo.
12. Press `Mic Mute`, speak, and confirm the Zoom microphone meter stops moving while music can still pass.
13. Press `Mic Live`, speak, and confirm the Zoom microphone meter moves again.
