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

- `Zoom Ready`: closes Zoom, applies Voicemeeter routing, sets Windows communication devices for Zoom, updates Zoom local audio hints, and launches Zoom again.
- `Open Zoom`: opens Zoom only.
- `Open OBS`: refreshes the OBS Prayer Room scene with the Zoom presenter image, then opens OBS in that scene.
- `Fix Routing`: reapplies the stable Prayer Room routing.
- `Full Test`: runs the current service test.
- `REAPER Rec` / `REAPER Stop`: backup recording test.
- `OBS Start` / `OBS Stop`: OBS recording test.

Use `Open OBS` first, then `OBS Start` when you are ready to record. Use `OBS Stop` to finish the recording.

## Manual Zoom Settings To Verify

Inside a Zoom test meeting:

1. Microphone: `Same as System` or `Voicemeeter Out B2`.
2. Speaker: `Same as System` or `CABLE-A Input`.
3. Turn on `Original Sound for Musicians` if available.
4. For music tests, disable or lower Zoom noise suppression where possible.
5. Ask a remote tester to confirm they hear:
   - SM58 voice clearly.
   - Track/VLC music.
   - Browser audio if `Browser Audio` is active.

If Zoom is already open when audio settings change, press `Zoom Ready` again. It must restart Zoom so the Speaker dropdown stops using an old cached device.

## Transition Plan

For this week, keep WhatsApp as the live service platform.

Use Zoom only for testing with a small group. When Zoom passes voice, music, OBS, and REAPER tests, communicate the official switch date to the full group.
