# Le Cri Du Soir Mac System 2 Setup

This document records the Mac branch setup for the expanded Le Cri Du Soir service system.

## Branch

Mac work is kept on the `mac` branch.

## Presenter Images

Presenter images are checked into the repo:

- `assets/presenters/lundi.png`
- `assets/presenters/mardi.png`
- `assets/presenters/mercredi.png`
- `assets/presenters/jeudi.png`
- `assets/presenters/vendredi.png`

The live OBS Prayer Room scene has been set to:

```text
assets/presenters/lundi.png
```

Use this script to switch the OBS image source:

```bash
scripts/macos/Set-OBS-Presenter-Day.command lundi
scripts/macos/Set-OBS-Presenter-Day.command mardi
scripts/macos/Set-OBS-Presenter-Day.command mercredi
scripts/macos/Set-OBS-Presenter-Day.command jeudi
scripts/macos/Set-OBS-Presenter-Day.command vendredi
```

## OBS

Stable OBS voice baseline is locked:

- Scene collection: `Prayer Room`
- Scene: `Prayer Room`
- Presenter source: `Presenter Welcome Image`
- Presenter image: `assets/presenters/lundi.png`
- Audio input: `Scarlett 4i4 USB`
- Mono/center: enabled
- Filter: `SM58 Gain +15 dB`
- Recording folder: `/Users/tonyfieit/Movies/Prayer Room Recordings`
- Recording format: `mkv`

Verified good recording:

```text
/Users/tonyfieit/Movies/Prayer Room Recordings/2026-06-19 23-21-25.mkv
```

Measured level:

- Average: about `-32.7 dB`
- Peak: about `-14.5 dB`
- Channels: centered/identical

## OBS Virtual Camera

OBS Virtual Camera was started for Zoom with:

```bash
scripts/macos/Start-OBS-Virtual-Camera.command
```

In Zoom, set:

```text
Camera: OBS Virtual Camera
```

## Audio Stability Rule

For the first Mac production service, keep OBS voice recording direct from `Scarlett 4i4 USB`.

Do not depend on `LC Program Record` for the main SM58 recording until Loopback hardware-input routing has passed repeated tests.

## Tomorrow Service Priority

1. Confirm OBS shows the Lundi presenter image.
2. Confirm OBS Virtual Camera is selectable in Zoom.
3. Confirm OBS `Scarlett 4i4 USB` meter moves strongly when speaking.
4. Confirm Zoom receives the SM58.
5. Confirm Zoom return is heard through the ceiling speakers.
6. Confirm VLC music reaches Zoom only when intentionally playing.
7. Confirm OBS records the SM58 clearly.
