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

The live OBS Prayer Room scene can be set to any weekday presenter:

```bash
scripts/macos/Start-Lundi-Presenter-Camera.command
scripts/macos/Start-Mardi-Presenter-Camera.command
scripts/macos/Start-Mercredi-Presenter-Camera.command
scripts/macos/Start-Jeudi-Presenter-Camera.command
scripts/macos/Start-Vendredi-Presenter-Camera.command
```

For normal service setup, use:

```bash
scripts/macos/Start-Today-Presenter-Camera.command
```

It chooses the weekday presenter, opens OBS, and starts OBS Virtual Camera for Zoom. On Saturday or Sunday, it defaults to `lundi`.

Lower-level script to switch only the OBS image source:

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
- Presenter images: `assets/presenters/lundi.png` through `assets/presenters/vendredi.png`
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

OBS Virtual Camera is started for Zoom by the presenter camera scripts. It can also be started directly with:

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

1. Run `scripts/macos/Start-Today-Presenter-Camera.command`.
2. Confirm OBS shows the correct weekday presenter image.
3. Confirm OBS Virtual Camera is selectable in Zoom.
4. Confirm OBS `Scarlett 4i4 USB` meter moves strongly when speaking.
5. Confirm Zoom receives the SM58.
6. Confirm Zoom return is heard through the ceiling speakers.
7. Confirm VLC music reaches Zoom only when intentionally playing.
8. Confirm OBS records the SM58 clearly.
