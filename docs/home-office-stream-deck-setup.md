# Home Office Mac Stream Deck Setup

Use the Stream Deck app to create a home-office profile with buttons that run Mac `.command` files.

Do not point Stream Deck buttons to `.bat` files on this Mac. `.bat` files are Windows-only.

## Required Buttons

| Button | Stream Deck action | File |
| --- | --- | --- |
| Start Home | Open | `scripts/macos/Start-HomeOffice-Mac.command` |
| Check Home | Open | `scripts/macos/Check-HomeOffice-Mac.command` |
| Configure Home | Open | `scripts/macos/Configure-HomeOffice-Mac.command` |
| Music On | Open | `scripts/macos/Start-BackgroundMusic.command` |
| Music Off | Open | `scripts/macos/Stop-BackgroundMusic.command` |
| Presenter Today | Open | `scripts/macos/Start-Today-Presenter-Camera.command` |

## Audio Buttons To Add After Testing

| Button | Purpose |
| --- | --- |
| Zoom Voice | Use Scarlett Solo directly as Zoom microphone |
| Zoom Music | Use `LCS Zoom Mic + Program` as Zoom microphone |
| KRK Monitor | Enable mono playback/editing monitor only when mic is not live |
| REAPER Rec | Start backup recording |
| REAPER Stop | Stop backup recording |
| Panic Safe | Stop VLC, mute the KRK, and keep Zoom return out of the mic feed |

## First Test Order

1. Press `Check Home`.
2. Confirm Scarlett Solo 4th Gen appears in macOS audio devices.
3. Press `Configure Home` once after backups are ready.
4. Press `Start Home`.
5. Confirm Zoom microphone and speaker selections.
6. Speak into the SM7dB and verify Zoom receives voice.
7. Make a short OBS recording.
8. Play VLC music only after voice is clean.
9. Confirm the remote Zoom tester hears voice and optional music without echo.
10. Turn the KRK on only for playback/editing after the microphone is muted.
