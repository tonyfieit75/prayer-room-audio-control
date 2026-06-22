# Zoom Service Transition

This branch is for testing Zoom while the stable `main` branch remains the WhatsApp production setup.

## Goal

Use Zoom as the main service room while keeping WhatsApp as the announcement, prayer request, and backup communication channel.

## Audio Routing For Test

Zoom uses the same Voicemeeter send/return pattern as the WhatsApp setup:

```text
SM58 + music -> Voicemeeter B2 -> Zoom microphone
Zoom speaker -> CABLE-A Input -> CABLE-A Output -> Voicemeeter strip 2 ZOOM/WA -> ROOM
Final mix -> B1 -> OBS + REAPER final mix
SM58 backup -> B3 -> REAPER mic-only backup
```

## Stream Deck

On page 2, open `Zoom Test`.

Buttons:

- `Zoom Ready`: clean daily Zoom start. It closes stale Zoom/OBS/VLC processes, releases old Voicemeeter recorder playback, applies Voicemeeter routing, sets Windows communication devices for Zoom, launches Zoom, starts OBS Virtual Camera on the countdown scene, and starts the quieter countdown music.
- `Open Zoom`: opens Zoom only.
- `Open OBS`: refreshes the OBS Prayer Room scene with the Zoom presenter image, then opens OBS in that scene.
- `Zoom Countdown`: restarts only the Zoom countdown scene and the quieter countdown music.
- `Zoom Presenter`: switches OBS Virtual Camera to today's full-screen presenter and stops countdown music.
- `Fix Routing`: reapplies the stable Prayer Room routing.
- `Full Test`: runs the current service test.
- `REAPER Rec` / `REAPER Stop`: backup recording test.
- `OBS Start` / `OBS Stop`: OBS recording test.

Use `Open OBS` first, then `OBS Start` when you are ready to record. Use `OBS Stop` to finish the recording.

## Manual Zoom Settings To Verify

Inside a Zoom test meeting:

1. Microphone: `Same as System` or `Voicemeeter Out B2`.
2. Speaker: `Same as System` or `CABLE-A Input`.
3. Microphone mode: `Original sound for musicians`.
4. High-fidelity music mode: on.
5. Echo cancellation: off for countdown/music tests.
6. Windows audio enhancements / signal processing: off if Zoom exposes those advanced options.
7. If music crackles, confirm `Zoom Ready` was used after the quieter countdown update.
8. If your own Zoom preview shows reversed text, turn off Zoom `Mirror my video`. Do not flip OBS unless a remote viewer also sees reversed text.
9. Ask a remote tester to confirm they hear:
   - SM58 voice clearly.
   - Track/VLC music.
   - Browser audio if `Browser Audio` is active.

If Zoom is already open when audio settings change, press `Zoom Ready` again. It must restart Zoom so the Speaker dropdown stops using an old cached device.

## Transition Plan

Zoom is now the intended live service platform. Keep WhatsApp as backup communication only.
