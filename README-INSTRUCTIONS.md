# Prayer Room Pre-Service Instructions

Use this checklist before every Le Cri du Soir service.

For rebuilding the Zoom Stream Deck folder on a Mac, see `MAC_ZOOM_STREAM_DECK_SETUP.md`.

## 1. Hardware Check

1. Make sure the Focusrite is connected before opening the Prayer Room system.
2. Make sure the SM58 receiver is on and showing the mic channels.
3. Keep the Stream Deck connected.
4. If using headphones, confirm whether you want `Ceiling` or `Headphones` before the call starts.

## 2. Start The Prayer Room System

### Zoom service path

For the current Zoom service workflow:

1. Open the Stream Deck `Zoom Test` / Zoom folder.
2. If anything is already open or confusing, press `Clean Reset` first.
3. Press `Zoom Ready`.
4. Wait 30-45 seconds for Zoom, Voicemeeter, OBS Virtual Camera, and the countdown music to finish loading.
5. In Zoom, verify:
   - Microphone: `Voicemeeter Out B2`
   - Speaker: `CABLE-A Input`
   - Camera: `OBS Virtual Camera`
   - Microphone mode: `Original sound for musicians`
   - High-fidelity music mode: on
   - Echo cancellation: off
6. When service begins, press `Zoom Presenter`.
   - This switches Zoom to the presenter and keeps the background music low.
   - Press `Music Low`, `Music High`, or `Music Off` during service as needed.

`Zoom Ready` is the clean daily start. It closes stale Zoom/OBS/VLC processes, releases old Voicemeeter recorder playback, reapplies the safe routing, launches Zoom, starts OBS Virtual Camera, shows the countdown, and starts the quieter 30-minute background music. The countdown music is pre-lowered before Zoom receives it to prevent cracking.

For Zoom countdown music, the Stream Deck music buttons now control the Voicemeeter recorder player:

- `Music Low`: lowers the background music under speaking.
- `Music High`: raises the background music for listening.
- `Music On`: returns the background music to normal level.
- `Music Off`: removes the background music from the room, OBS, and Zoom send.

`Clean Reset` is the panic/reset button. It closes Zoom, OBS, VLC, and old recorder playback, then leaves Voicemeeter quiet and ready. After `Clean Reset`, press `Zoom Ready` once.

The presenter image is selected automatically by weekday from:

```text
C:\Users\tonyf\Documents\Presenter\Presenter
```

Expected files:

```text
lundi.png
mardi.png
mercredi.png
jeudi.png
vendredi.png
```

If your own Zoom preview shows the countdown backward, turn off Zoom `Mirror my video`. Do not flip OBS unless a remote viewer also sees backward text.

### WhatsApp legacy path

On Stream Deck:

1. Open `Prayer Room 1`.
2. Press `Start Room`.
3. Wait for Voicemeeter, OBS, WhatsApp, and the routing scripts to finish loading.
4. Press `Fix Routing` once if anything looks wrong.

Expected routing:

- `1 MIC -> OBS+WA`: `B1`, `B2`, and `B3` on. `A1` off.
- `2 CALLER -> ROOM+OBS`: `A1` and `B1` on. `B2` off.
- `3 MUSIC -> ALL`: `A1`, `B1`, and `B2` on.
- OBS records `Voicemeeter Out B1`.
- WhatsApp mic uses `Voicemeeter Out B2`.
- WhatsApp speaker uses `CABLE-A Input`.

## 3. Run The Full Service Test

On Stream Deck:

1. Go to page 2.
2. Open `Service`.
3. Press `Full Test`.
4. When the test asks, speak clearly into the SM58 until the countdown finishes.
5. Read the Notepad report.

You want the report to say:

```text
SERVICE READY
```

The test checks:

- Required audio devices are present.
- Voicemeeter routing is correct.
- Windows communication defaults are set for WhatsApp.
- OBS WebSocket is working.
- OBS start/stop recording works.
- REAPER backup start/stop works and exports MP3.
- SM58 signal reaches the WhatsApp send path.

Reports are saved locally under:

```text
C:\Users\tonyf\Documents\Codex-Projects\prayer-room-audio-control\reports
```

## 4. Prepare WhatsApp

On Stream Deck, inside `Service`:

1. Press `WA Ready`.
2. Press `WA Group`.
3. Start the group call manually in the WhatsApp Windows app.
4. In the WhatsApp call window, make sure the microphone icon is not muted.

Important: the scripts can fix Windows audio devices and Voicemeeter routing, but they cannot unmute the microphone button inside the WhatsApp call window. If WhatsApp itself is muted, callers will hear silence.

## 5. Start Recording

Recommended before the live service begins:

1. Press `REAPER Rec` for backup audio.
2. Press `OBS Start` for the main video recording.
3. Speak one sentence and ask a caller to confirm they hear you.
4. Confirm OBS audio meters move.
5. Confirm REAPER is recording.

## 6. Music And Spots

For service music:

- `Music On`: starts the new background music from `C:\Users\tonyf\Music\backgound` through the Voicemeeter recorder, not VLC.
- `Music Low`: lower music under speaking.
- `Music High`: raise music for listening.
- `Music Off`: stop sending music and keep mic live.
- `Track 5`: plays `C:\Users\tonyf\Music\music\Sound_Background_Music.mp3`.

For daily spots:

1. Open `Spots`.
2. Use `Today` or the day-specific button.
3. Use `Spots Off` when finished.

If switching tracks feels slow, wait for VLC to finish launching the next track before speaking over it. The `Music On` background button is separate from Track 1-5 and does not use VLC.

## 7. During Service

Use these buttons when needed:

- `Talk Live`: mic live, music lowered.
- `Mic Mute`: removes SM58 from OBS, WhatsApp, and REAPER backup.
- `Mic Live`: restores SM58 to OBS, WhatsApp, and REAPER backup.
- `Caller Mute`: removes caller from room and OBS.
- `Caller Live`: restores caller to room and OBS, but not back to WhatsApp.
- `Panic Safe`: emergency mute for room speaker, mic, and music.
- `OBS Pause`: pause OBS recording.
- `OBS Resume`: resume OBS recording.

## 8. After Service

1. Press `OBS Stop`.
2. Press `REAPER Stop`.
3. Press `Make MP3` if you need a compressed OBS audio file.
4. Press `Check Last` in the `Service` folder to review the latest OBS recording for weak levels, clipping, and long silent sections.
5. Press `Stop Room` when everything is saved.

## 9. Browser Audio Recording

Use this when you want Chrome or Edge audio to be recorded by OBS and REAPER.

When you press `Browser Audio`, it:

1. Reapplies the safe Prayer Room Voicemeeter routing.
2. Turns `Music On` so strip `3 MUSIC -> ALL` sends audio to `A1`, `B1`, and `B2`.
3. Restores caller audio to the room and OBS.
4. Changes Windows normal playback output to `CABLE-B Input (VB-Audio Cable B)`.

Audio path:

```text
Chrome/Edge -> CABLE-B Input -> Voicemeeter strip 3 MUSIC -> ALL -> A1/B1/B2
```

That means browser audio should be heard in the room/headphones, recorded by OBS, recorded by the REAPER final mix, and sent to WhatsApp callers.

On Stream Deck:

1. Open `Recording`.
2. Press `Browser Audio`.
3. Close and reopen Chrome or Edge if it was already open and does not show in Voicemeeter.
4. Play the browser audio.

Expected behavior:

- Browser audio should move strip `3 MUSIC -> ALL`.
- OBS records it through `B1`.
- REAPER final mix records it through `B1`.
- The mic-only REAPER backup remains SM58-only through `B3`.

If the browser still bypasses Voicemeeter, open Windows Volume Mixer and set Chrome/Edge output to `Default` or `CABLE-B Input`.

## 10. If Something Fails

If callers cannot hear you:

1. Press `WA Ready`.
2. Press `Mic Live`.
3. Check the WhatsApp call mic icon is unmuted.
4. In WhatsApp settings, use `Default Communications Device` or `Voicemeeter Out B2` for microphone.

If you cannot hear callers:

1. Press `Fix Routing`.
2. Press `Caller Live`.
3. In WhatsApp settings, use `Default Communications Device` or `CABLE-A Input` for speaker.

If OBS buttons fail:

1. Close OBS.
2. Press `Start Room`.
3. Run `Full Test` again.

If REAPER buttons fail:

1. Press `REAPER Stop` once.
2. Press `REAPER Rec` again.
3. Run `Full Test` before service.

If the report says `NOT READY`, do not start the service until the failed item is fixed.
