# Mac Stream Deck Setup

Use the Stream Deck app to create a Le Cri Du Soir profile with buttons that run the Mac `.command` scripts.

## Required Buttons

| Button | Stream Deck action | File |
| --- | --- | --- |
| Start Room | Open | `scripts/macos/Start-LeCriDuSoir-Mac.command` |
| Check Room | Open | `scripts/macos/Check-LeCriDuSoir-Mac.command` |
| Presenter Today | Open | `scripts/macos/Start-Today-Presenter-Camera.command` |
| Music On | Open | `scripts/macos/Start-BackgroundMusic.command` |
| Music Off | Open | `scripts/macos/Stop-BackgroundMusic.command` |

## Presenter Buttons

For the normal service, use `Presenter Today`. It chooses the weekday presenter automatically:

| Day | Presenter script |
| --- | --- |
| Lundi | `scripts/macos/Start-Lundi-Presenter-Camera.command` |
| Mardi | `scripts/macos/Start-Mardi-Presenter-Camera.command` |
| Mercredi | `scripts/macos/Start-Mercredi-Presenter-Camera.command` |
| Jeudi | `scripts/macos/Start-Jeudi-Presenter-Camera.command` |
| Vendredi | `scripts/macos/Start-Vendredi-Presenter-Camera.command` |

Each presenter script sets the OBS `Presenter Welcome Image` source, opens OBS, and starts OBS Virtual Camera for Zoom.

## Background Music Folder

Put background music files here:

```text
/Users/tonyfieit/Music/Le Cri Du Soir/Background
```

Supported file types:

- `.mp3`
- `.wav`
- `.m4a`
- `.aac`

When `Music On` is pressed, VLC opens the files in that folder. Loopback is already configured so VLC goes to:

- `LC Service Send`, so Zoom hears the music

OBS is currently using the direct `Scarlett 4i4 USB` mic input for stability. Add music and Zoom return to OBS later as separate tested sources.

## Suggested Later Buttons

Add these after the first live sound check passes:

| Button | Purpose |
| --- | --- |
| OBS Start | Start OBS recording through OBS WebSocket |
| OBS Stop | Stop OBS recording through OBS WebSocket |
| REAPER Rec | Start REAPER backup recording |
| REAPER Stop | Stop REAPER backup recording |
| Panic Safe | Stop VLC and mute/disable service audio manually |

## First Test

Before adding more buttons, test:

1. Start Room
2. Zoom mic: `LC Service Send`
3. Zoom speaker: `LC Zoom Return`
4. Zoom camera: `OBS Virtual Camera`
5. Start OBS recording
6. Press Presenter Today
7. Confirm Zoom shows the correct weekday presenter image
8. Press Music On
9. Confirm the remote Zoom tester hears the SM58 and VLC music
10. Confirm OBS records the SM58 clearly
11. Press Music Off
