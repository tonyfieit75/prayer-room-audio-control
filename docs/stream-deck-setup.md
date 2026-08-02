# Stream Deck Setup

Use the Stream Deck as the physical control panel for the Prayer Room. The first version uses Stream Deck buttons that run project `.bat` files.

## Profile

Create a Stream Deck profile named:

```text
Prayer Room
```

## Main Page

The main Stream Deck page keeps the default Elgato buttons and adds five Prayer Room folders:

| Button label | Purpose |
| --- | --- |
| Apps / Links / Tutorials / Emojis / Screen Shot / Show Desktop / media controls | Original Stream Deck default buttons |
| Prayer Room 1 | Normal live-service controls |
| Prayer Room 2 | Safety, tracks, WhatsApp group, recordings, and room output controls |
| Fasting | Private/non-service SM58 self-monitoring controls |
| Spots | Weekday spot buttons with worship music underneath |
| Recording | REAPER and OBS recording controls |

The duplicate `WA Group`, `Ceiling`, and `Headphones` buttons are not on the main page. They live in `Prayer Room 2`.

## Prayer Room 1

Use this folder for the normal live-service flow.

| Button label | File to open | Purpose |
| --- | --- | --- |
| Start Room | `C:\Users\tonyf\Documents\Codex-Projects\prayer-room-audio-control\StreamDeck-Start-Room.bat` | Starts Voicemeeter, restores routing, opens OBS and WhatsApp |
| Fix Routing | `C:\Users\tonyf\Documents\Codex-Projects\prayer-room-audio-control\StreamDeck-Fix-Routing.bat` | Reapplies the safe Prayer Room routing |
| Talk Live | `C:\Users\tonyf\Documents\Codex-Projects\prayer-room-audio-control\StreamDeck-Talk-Live.bat` | Keeps mic live and lowers music |
| OBS Start | `C:\Users\tonyf\Documents\Codex-Projects\prayer-room-audio-control\StreamDeck-OBS-Start-Recording.bat` | Starts OBS recording through OBS WebSocket |
| OBS Stop | `C:\Users\tonyf\Documents\Codex-Projects\prayer-room-audio-control\StreamDeck-OBS-Stop-Recording.bat` | Stops OBS recording through OBS WebSocket |
| Music On | `C:\Users\tonyf\Documents\Codex-Projects\prayer-room-audio-control\StreamDeck-Music-On.bat` | Starts the new background music from `C:\Users\tonyf\Music\backgound` through the Voicemeeter recorder, not VLC |
| Music Low | `C:\Users\tonyf\Documents\Codex-Projects\prayer-room-audio-control\StreamDeck-Music-Low.bat` | Lowers music for background worship |
| Music High | `C:\Users\tonyf\Documents\Codex-Projects\prayer-room-audio-control\StreamDeck-Music-High.bat` | Raises music for listening |
| Music Off | `C:\Users\tonyf\Documents\Codex-Projects\prayer-room-audio-control\StreamDeck-Music-Off.bat` | Mutes music, removes it from WhatsApp send, stops the repeating daily spot loop, and keeps the SM58 live |
| OBS Pause | `C:\Users\tonyf\Documents\Codex-Projects\prayer-room-audio-control\StreamDeck-OBS-Pause-Recording.bat` | Pauses the active OBS recording |
| OBS Resume | `C:\Users\tonyf\Documents\Codex-Projects\prayer-room-audio-control\StreamDeck-OBS-Resume-Recording.bat` | Resumes the paused OBS recording |
| Make MP3 | `C:\Users\tonyf\Documents\Codex-Projects\prayer-room-audio-control\StreamDeck-Make-MP3.bat` | Converts the newest OBS recording into a smaller MP3 audio file |

### Prayer Room 1 Layout

Top row:

```text
Back | Start Room | Fix Routing | Talk Live | OBS Start
```

Second row:

```text
Music On | Music Low | Music High | Music Off | OBS Stop
```

Bottom row:

```text
OBS Pause | OBS Resume | Make MP3 | Pre-Service | Stop Room
```

## Prayer Room 2

Use this folder for safety controls, tracks, WhatsApp group access, recordings, and room output.

| Button label | File to open | Purpose |
| --- | --- | --- |
| Mic Mute | `C:\Users\tonyf\Documents\Codex-Projects\prayer-room-audio-control\StreamDeck-Mic-Mute.bat` | Removes SM58 from OBS, WhatsApp, and mic backup |
| Mic Live | `C:\Users\tonyf\Documents\Codex-Projects\prayer-room-audio-control\StreamDeck-Mic-Live.bat` | Restores SM58 to OBS, WhatsApp, and mic backup |
| Caller Mute | `C:\Users\tonyf\Documents\Codex-Projects\prayer-room-audio-control\StreamDeck-Caller-Mute.bat` | Mutes WhatsApp caller from room and OBS |
| Caller Live | `C:\Users\tonyf\Documents\Codex-Projects\prayer-room-audio-control\StreamDeck-Caller-Live.bat` | Restores WhatsApp caller to room and OBS while keeping caller out of WhatsApp send |
| Panic Safe | `C:\Users\tonyf\Documents\Codex-Projects\prayer-room-audio-control\StreamDeck-Panic-Safe.bat` | Emergency safe state: mute room speaker, mic, and music, and protect WhatsApp send |
| Open Recs | `C:\Users\tonyf\Documents\Codex-Projects\prayer-room-audio-control\StreamDeck-Open-Recordings.bat` | Opens the OBS recording folder |
| WA Group | `C:\Users\tonyf\Documents\Codex-Projects\prayer-room-audio-control\StreamDeck-Open-WhatsApp-Group.bat` | Opens the WhatsApp Desktop client with the group invite code |
| Ceiling | `C:\Users\tonyf\Documents\Codex-Projects\prayer-room-audio-control\StreamDeck-Output-Ceiling.bat` | Sends A1 room output to the Focusrite/ceiling speaker path |
| Headphones | `C:\Users\tonyf\Documents\Codex-Projects\prayer-room-audio-control\StreamDeck-Output-Headphones.bat` | Sends A1 room output to the wired Realtek headphone path |
| Track 1 | `C:\Users\tonyf\Documents\Codex-Projects\prayer-room-audio-control\StreamDeck-Track-1.bat` | Starts configured music track 1 |
| Track 2 | `C:\Users\tonyf\Documents\Codex-Projects\prayer-room-audio-control\StreamDeck-Track-2.bat` | Starts configured music track 2 |
| Track 3 | `C:\Users\tonyf\Documents\Codex-Projects\prayer-room-audio-control\StreamDeck-Track-3.bat` | Starts configured music track 3 |
| Track 4 | `C:\Users\tonyf\Documents\Codex-Projects\prayer-room-audio-control\StreamDeck-Track-4.bat` | Starts configured music track 4 |
| Track 5 | `C:\Users\tonyf\Documents\Codex-Projects\prayer-room-audio-control\StreamDeck-Track-5.bat` | Starts configured music track 5 |

### Prayer Room 2 Layout

Top row:

```text
Back | Mic Mute | Mic Live | Caller Mute | Caller Live
```

Second row:

```text
Panic Safe | Open Recs | WA Group | Ceiling | Headphones
```

Bottom row:

```text
Track 1 | Track 2 | Track 3 | Track 4 | Track 5
```

## Recording

Use this folder for REAPER and OBS recording controls.

| Button label | File to open | Purpose |
| --- | --- | --- |
| REAPER Rec | `C:\Users\tonyf\Documents\Codex-Projects\prayer-room-audio-control\StreamDeck-Reaper-Rec.bat` | Opens the REAPER backup project and starts recording |
| REAPER Stop | `C:\Users\tonyf\Documents\Codex-Projects\prayer-room-audio-control\StreamDeck-Reaper-Stop.bat` | Stops REAPER recording, accepts saved media, and converts the new WAV files to MP3 |
| OBS Start | `C:\Users\tonyf\Documents\Codex-Projects\prayer-room-audio-control\StreamDeck-OBS-Start-Recording.bat` | Starts OBS recording |
| OBS Stop | `C:\Users\tonyf\Documents\Codex-Projects\prayer-room-audio-control\StreamDeck-OBS-Stop-Recording.bat` | Stops OBS recording |
| Open OBS | `C:\Users\tonyf\Documents\Codex-Projects\prayer-room-audio-control\StreamDeck-Open-OBS.bat` | Opens OBS with the Zoom presenter scene ready |
| Make MP3 | `C:\Users\tonyf\Documents\Codex-Projects\prayer-room-audio-control\StreamDeck-Make-MP3.bat` | Converts the newest OBS recording to MP3 |
| Open Recs | `C:\Users\tonyf\Documents\Codex-Projects\prayer-room-audio-control\StreamDeck-Open-Recordings.bat` | Opens the recording folder |
| YT MP3 | `C:\Users\tonyf\Documents\Codex-Projects\prayer-room-audio-control\StreamDeck-YouTube-MP3.bat` | Prompts for a YouTube URL and converts permitted audio to MP3 |
| Browser Audio | `C:\Users\tonyf\Documents\Codex-Projects\prayer-room-audio-control\StreamDeck-Browser-Audio.bat` | Routes Chrome/Edge/default playback to CABLE-B Input for OBS and REAPER final-mix recording |

### Recording Layout

Top row:

```text
Back | REAPER Rec | REAPER Stop | OBS Start | OBS Stop
```

Second row:

```text
Empty | Make MP3 | Open Recs | YT MP3 | Browser Audio
```

`Browser Audio` does four things:

1. Reapplies the safe Prayer Room Voicemeeter routing.
2. Turns `Music On` so strip `3 MUSIC -> ALL` sends audio to `A1`, `B1`, and `B2`.
3. Restores caller audio to the room and OBS.
4. Sets Windows normal playback to `CABLE-B Input (VB-Audio Cable B)`.

Browser audio path:

```text
Chrome/Edge -> CABLE-B Input -> Voicemeeter strip 3 MUSIC -> ALL -> A1/B1/B2
```

If Chrome or Edge was already open and does not move strip `3 MUSIC -> ALL`, close and reopen the browser.

## Zoom Test / Zoom Service

Use the Zoom folder for the live Zoom service flow.

| Button label | File to open | Purpose |
| --- | --- | --- |
| Zoom Ready | `C:\Users\tonyf\Documents\Codex-Projects\prayer-room-audio-control\StreamDeck-Zoom-Ready.bat` | Clean daily start: closes stale Zoom/OBS/VLC, reapplies routing, launches Zoom, starts OBS Virtual Camera countdown, and starts quieter countdown music |
| Zoom Countdown | `C:\Users\tonyf\Documents\Codex-Projects\prayer-room-audio-control\StreamDeck-Zoom-Countdown.bat` | Restarts the countdown scene and quieter background music |
| Zoom Presenter | `C:\Users\tonyf\Documents\Codex-Projects\prayer-room-audio-control\StreamDeck-Zoom-Presenter.bat` | Switches OBS Virtual Camera to today's presenter and lowers countdown/background music |
| Open Zoom | `C:\Users\tonyf\Documents\Codex-Projects\prayer-room-audio-control\StreamDeck-Open-Zoom.bat` | Opens Zoom only |
| Open OBS | `C:\Users\tonyf\Documents\Codex-Projects\prayer-room-audio-control\StreamDeck-Open-OBS.bat` | Opens OBS on the Zoom countdown/presenter setup |

`Zoom Ready` uses the daily presenter image automatically. Required presenter files live in:

```text
C:\Users\tonyf\Documents\Presenter\Presenter
```

Expected weekday images:

```text
lundi.png
mardi.png
mercredi.png
jeudi.png
vendredi.png
```

The countdown background music is rendered into a quieter 30-minute WAV at 25% volume before Voicemeeter sends it to Zoom. This prevents the loud cracking that happened when Zoom received a near-clipping B2 feed.

REAPER WAV files are saved in:

```text
C:\Users\tonyf\Videos\Prayer Room Recordings\REAPER Backups
```

REAPER MP3 files are saved in:

```text
C:\Users\tonyf\Videos\Prayer Room Recordings\REAPER Backups\MP3
```

## Fasting

Use this separate folder when you want to hear the SM58 locally for personal fasting/prayer or a service sound-check. The `Hear Self` button now sends the SM58 to headphones only, not to the ceiling speakers.

| Button label | File to open | Purpose |
| --- | --- | --- |
| Headphones | `C:\Users\tonyf\Documents\Codex-Projects\prayer-room-audio-control\StreamDeck-Output-Headphones.bat` | Sends the main room output to the wired headphones if you want to monitor everything privately |
| Hear Self | `C:\Users\tonyf\Documents\Codex-Projects\prayer-room-audio-control\StreamDeck-Self-Monitor-On.bat` | Routes SM58 to A2 headphones only and keeps OBS/Zoom/backup sends live |
| Stop Hear | `C:\Users\tonyf\Documents\Codex-Projects\prayer-room-audio-control\StreamDeck-Self-Monitor-Off.bat` | Removes SM58 from the local headphone monitor and keeps OBS/Zoom/backup sends live |
| Ceiling | `C:\Users\tonyf\Documents\Codex-Projects\prayer-room-audio-control\StreamDeck-Output-Ceiling.bat` | Sends A1 back to the Focusrite/ceiling speaker path |
| Room Mic | `C:\Users\tonyf\Documents\Codex-Projects\prayer-room-audio-control\StreamDeck-Room-Mic-On.bat` | Sends SM58 to ceiling speakers at very low PA-safe gain with no gate/compressor and keeps OBS/Zoom/backup sends live |
| Room Off | `C:\Users\tonyf\Documents\Codex-Projects\prayer-room-audio-control\StreamDeck-Room-Mic-Off.bat` | Removes SM58 from ceiling speakers and restores normal service mic gain |
| Panic Safe | `C:\Users\tonyf\Documents\Codex-Projects\prayer-room-audio-control\StreamDeck-Panic-Safe.bat` | Emergency safe state |

Do not route the SM58 to ceiling speakers for normal use. That creates a feedback loop because the mic hears the ceiling speakers, then Voicemeeter sends that sound back out again.

Use `Room Mic` only when people physically in the room need to hear the SM58 from the ceiling. Keep phones/tablets in the room muted or disconnected from Zoom audio, stand under/behind the ceiling speaker pattern as much as possible, and press `Room Off` if feedback, delay, or crunchy sound starts. If speech still sounds delayed or shaky, the room needs a hardware/direct-monitor PA path instead of Voicemeeter.

## Spots

Use this folder for daily service spots. Each day button launches two separate VLC instances through `CABLE-B Input`: one for the worship background music, then one for the original spot file from `C:\Users\tonyf\Music\spots\daily\V3`. Background music starts first. About half a second later, the spot starts. The spot is stopped after 32 seconds and then repeats 4 minutes after it stops. Spot and music buttons also assert the SM58 live route so the mic is not accidentally left out of OBS, WhatsApp, or the REAPER mic backup.

| Button label | File to open | Purpose |
| --- | --- | --- |
| Today | `C:\Users\tonyf\Documents\Codex-Projects\prayer-room-audio-control\StreamDeck-Spot-Today.bat` | Uses today's weekday and finds the matching spot file |
| Lundi | `C:\Users\tonyf\Documents\Codex-Projects\prayer-room-audio-control\StreamDeck-Spot-Lundi.bat` | Plays the Monday spot |
| Mardi | `C:\Users\tonyf\Documents\Codex-Projects\prayer-room-audio-control\StreamDeck-Spot-Mardi.bat` | Plays the Tuesday spot |
| Mercredi | `C:\Users\tonyf\Documents\Codex-Projects\prayer-room-audio-control\StreamDeck-Spot-Mercredi.bat` | Plays the Wednesday spot |
| Jeudi | `C:\Users\tonyf\Documents\Codex-Projects\prayer-room-audio-control\StreamDeck-Spot-Jeudi.bat` | Plays the Thursday spot |
| Vendredi | `C:\Users\tonyf\Documents\Codex-Projects\prayer-room-audio-control\StreamDeck-Spot-Vendredi.bat` | Plays the Friday spot |
| Spots Off | `C:\Users\tonyf\Documents\Codex-Projects\prayer-room-audio-control\StreamDeck-Spots-Off.bat` | Stops the repeating spot loop and turns music off |
| IEP | `C:\Users\tonyf\Documents\Codex-Projects\prayer-room-audio-control\StreamDeck-Spot-IEP.bat` | Plays `Ali-impossible-possble_v3.mp3` with the same worship background and repeat settings |

Spot files live here:

```text
C:\Users\tonyf\Music\spots\daily\V3
```

The script accepts French or English weekday suffixes, so names ending in `Lundi`, `Mardi`, `Mercredi`, `Thursday`, or `Friday` are all valid.

The daily spot timing and spot volume are configured in `scripts\prayer-room.config.ps1`:

```powershell
DailySpotFolder = "$env:USERPROFILE\Music\spots\daily\V3"
DailySpotSeconds = 32
DailySpotRepeatMinutes = 4
DailySpotStartDelayMilliseconds = 500
DailySpotMusicVlcVolume = 150
DailySpotSpotVlcVolume = 200
```

Lower `DailySpotMusicVlcVolume` if the background music is too loud. Lower `DailySpotSpotVlcVolume` if the spot voice is too loud.

## Music Tracks

The four track buttons are configured in `scripts\prayer-room.config.ps1` under `MusicTracks`.

Current defaults:

| Button | File |
| --- | --- |
| Track 1 | `C:\Users\tonyf\Music\Prayer Room YouTube Audio\output\1_Culte_Solo.mp3` |
| Track 2 | `C:\Users\tonyf\Music\Prayer Room YouTube Audio\output\Bishop_Solo.mp3` |
| Track 3 | `C:\Users\tonyf\Music\Prayer Room YouTube Audio\output\solo_3_cleaned.mp3` |
| Track 4 | `C:\Users\tonyf\Music\output\1_worship sounds_(Instrumental).mp3` |
| Track 5 | `C:\Users\tonyf\Music\music\Sound_Background_Music.mp3` |

## OBS Recording

`Start Room` enables OBS WebSocket before opening OBS. Use:

- `Open OBS` in the Zoom folder to open OBS with the Zoom presenter image.
- `OBS Start` to begin recording.
- `OBS Stop` to end recording.
- `OBS Pause` to temporarily stop recording into the current file.
- `OBS Resume` to continue the same recording file after a pause.

If OBS was already open before the WebSocket setting was enabled, press `Start Room` once to restart OBS cleanly, then use the OBS buttons.

Use OBS pause/resume only for short private/off-record moments. The paused section is not written into the recording file.

## MP3 Conversion

Use `Make MP3` after OBS recording has stopped. It finds the newest video recording in `C:\Users\tonyf\Videos\Prayer Room Recordings`, extracts the first audio track, makes it mono, applies light cleanup/loudness leveling, and writes a smaller file named:

```text
<recording name> - compressed audio.mp3
```

The folder opens with the finished MP3 selected.

## YouTube MP3 Prep

Use `YT MP3` in `Recording` only for videos you own or have permission to download/use. The button prompts for a YouTube URL, extracts one video by default, converts it to MP3, and saves it here:

```text
C:\Users\tonyf\Music\Prayer Room YouTube Audio
```

If the URL contains a playlist, the button still downloads only the selected video. This prevents accidentally downloading a whole playlist.

Long videos can take several minutes. For example, a 4-hour video may download first and then spend additional time converting to MP3. Future conversions use 128 kbps MP3 to keep long files smaller.

## WhatsApp Group

The `WA Group` button opens the WhatsApp Desktop client using the group invite code configured as `WhatsAppGroupUrl` in `scripts\prayer-room.config.ps1`. WhatsApp does not provide a stable one-command way to start a group call, so use this button to open the group, then press the call icon in WhatsApp.

## Room Output

`Prayer Room 2` and `Fasting` include:

- `Ceiling`: sets Voicemeeter A1 to `Speakers (Focusrite USB Audio)`.
- `Headphones`: sets Voicemeeter A1 to `Headphone (Realtek(R) Audio)`.

This changes only what you hear in the room/headphones. It does not change the OBS recording mix or the WhatsApp send.

## Safe First Test

1. Press `Start Room`.
2. Confirm OBS and WhatsApp open.
3. Press `Fix Routing`.
4. In Voicemeeter, confirm:
   - `1 MIC -> OBS+WA`: `B1`, `B2`, and `B3` on, `A1` off
   - `2 CALLER -> ROOM+OBS`: `A1` and `B1` on, `B2` off
   - `3 MUSIC -> ALL`: `A1`, `B1`, and `B2` on
5. Press `Music On`, `Music Low`, `Music High`, and `Music Off` while watching the Voicemeeter recorder section. `Music On` should not launch VLC.
6. Press `Track 1` through `Track 5`; each track button should close the previous VLC playback and start its configured track through `CABLE-B Input`.
8. Press `OBS Start`, confirm OBS shows recording time moving, then press `OBS Stop`.
9. Test `OBS Pause` and `OBS Resume` during a short recording before using them in service.
10. Test `Mic Mute` and `Mic Live` with OBS meters visible before using them during service.

## Rule

The Stream Deck does not replace Voicemeeter. It triggers the project scripts that control Voicemeeter safely.
