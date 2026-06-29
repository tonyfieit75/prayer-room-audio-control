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

## Zoom Audio Choices

For the Zoom service:

```text
Camera: OBS Virtual Camera
Microphone: LC Service Send
Speaker: LC Zoom Return
```

`LC Service Send` contains the host microphone and VLC background music. It must not contain Zoom return audio.

Monitoring:

- Shure SRH440A headphones stay connected to the Scarlett Solo headphone output.
- `LC Zoom Return` monitors through the Scarlett Solo, so Zoom participant audio reaches the headphones.
- Keep the KRK powered off or turned down while the microphone is live.
- When the KRK is connected, use Scarlett Solo Line Output 1 / Left with a balanced 1/4-inch TRS cable.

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
