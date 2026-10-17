# Le Cri Du Soir Mac Spots System

The Stream Deck **Spots** folder starts worship background music, waits briefly, and plays a selected French announcement for 32 seconds. The announcement is repeated after a four-minute wait until **Spots Off** is pressed.

## Audio paths

- Background and spot audio are separate FFmpeg/CoreAudio processes.
- Both write directly to the Loopback device `LC Service Send`.
- Zoom microphone/program input must be `LC Service Send`.
- OBS must capture `LC Program Record`, which receives `LC Service Send` in the existing Loopback configuration.
- Zoom speaker output must remain `LC Zoom Return`. Do not add `LC Zoom Return` as a source of `LC Service Send`; that would send callers back to themselves.
- When the existing monitor mode is `headphones` or `krk`, a separate local output copy is sent to the Scarlett device. Set monitor mode to `off` to suppress local playback.

## Scripts

```text
scripts/macos/spots/Start-Spots.command lundi|mardi|mercredi|jeudi|vendredi|today|iep
scripts/macos/spots/Stop-Spots.command
scripts/macos/spots/Install-StreamDeck-Spots-Mac.command
```

The Mac currently stores the source files under `~/Documents/Music/sports/V3`. The start script also supports the requested corrected path, `~/Documents/Music/spots/V3`, and automatically uses the existing `sports` path when necessary.

## Stream Deck layout

The main page contains a **Spots** folder. Inside it are:

- Spot Today
- Lundi
- Mardi
- Mercredi
- Jeudi
- Vendredi
- IEP
- Spots Off
- Fin Service — replaces the regular session with worship music, plays the Monday good-night announcement once over it, then leaves worship playing until Spots Off

## Test

1. Set Zoom microphone to `LC Service Send` and speaker to `LC Zoom Return`.
2. Confirm OBS has `LC Program Record` as its program-audio input.
3. Press **Spot Today** on a weekday.
4. Confirm background music starts first and remains playing.
5. Confirm the spot begins shortly afterward and ends near 32 seconds.
6. Confirm the spot starts again after the four-minute wait.
7. Press **Spots Off** and confirm both audio paths stop.
8. With a remote participant, confirm they hear both sources and do not hear their own return.
