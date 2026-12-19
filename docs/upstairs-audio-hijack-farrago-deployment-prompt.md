# Upstairs Sunday Mac: Audio Hijack and Farrago Deployment Prompt

Use the following prompt with Codex on the upstairs MacBook Neo.

---

You are configuring the separate upstairs sanctuary MacBook Neo system for Sunday services. This is not the home-office Le Cri Du Soir weekday system.

## Existing upstairs system

- MacBook Neo
- Scarlett 4i4 3rd Gen at 48 kHz
- Wireless SM58 microphone receiver connected to Scarlett
- Fosi TB10D amplifier
- Installed ceiling speakers
- Licensed Loopback
- Zoom
- OBS with OBS Virtual Camera
- REAPER backup recording
- Audio Hijack
- Farrago
- No Stream Deck upstairs yet
- Windows remains the fallback

Existing virtual devices:

- `LC Service Send`: Scarlett microphone input centered
- `LC Zoom Return`: Zoom participant return in stereo
- `LC Program Record`: local microphone plus Zoom return
- Scarlett Mix A: playback 1-2 plus local microphone at approximately -18 dB for requested ceiling-speaker amplification

## Goal

Implement a stable Audio Hijack and Farrago system for Sunday services. Music must lower smoothly while the local speaker talks and recover smoothly afterward.

## Required work

1. Audit and document the current signal flow before changing anything.
2. Create timestamped backups of Loopback, Audio Hijack, Farrago, Focusrite Control, OBS, Zoom, and REAPER configuration.
3. Create a Farrago set named `Sanctuary Sunday Service` with worship, opening, announcement/conference, start-service, end-service, and emergency Stop All tiles.
4. There is no Stream Deck. Configure Farrago operation with clearly documented keyboard shortcuts. Do not install Stream Deck actions.
5. Build processed microphone audio: wireless microphone/Scarlett input -> appropriate speech noise reduction -> gentle compression -> processed microphone virtual output.
6. Build music ducking: Farrago -> Ducking controlled by the local processed microphone -> program-music output.
7. Tune ducking for normal speech. Music must lower rather than mute, engage smoothly, recover smoothly, and avoid pumping, clipping, or distortion.
8. Build the final Zoom send from the processed local microphone plus ducked Farrago program.
9. Never route `LC Zoom Return` or participant audio into the Zoom microphone/send.
10. Feed the intended mix to ceiling speakers while preventing multiple microphone-monitor paths, delayed self-monitoring, doubled voice, echo, and feedback.
11. OBS and REAPER must capture processed local microphone, program audio, and Zoom participant return. Preserve isolated sources where practical.
12. Keep Zoom configured with the final sanctuary service-send device as microphone, `LC Zoom Return` as speaker, and OBS Virtual Camera as camera.
13. Do not modify the home-office Mac or its Monday-Friday 7:00 PM automation.
14. Do not perform disruptive testing while the home-office service is active. The upstairs Mac may join the same meeting as a participant and then be promoted to co-host.

## Implementation sequence

1. Audit current state.
2. Create backups.
3. Present the proposed final routing for approval.
4. Configure Farrago.
5. Configure processed microphone audio.
6. Configure ducking.
7. Configure Loopback program, Zoom-send, and recording paths.
8. Verify ceiling-speaker routing at low volume.
9. Verify OBS and REAPER.
10. Run a controlled two-device Zoom test.
11. Run a 90-minute stability test.
12. Save final presets and recovery documentation.

## Acceptance criteria

- Wireless microphone is clear and does not clip.
- Background noise is controlled without damaging speech.
- Worship music is clean and stereo where appropriate.
- Music lowers during normal speech and returns smoothly.
- Remote participants hear microphone and music.
- Remote voices never return to Zoom.
- No echo, delayed self-monitoring, or doubled voice exists.
- Ceiling speakers reproduce the intended mix clearly.
- OBS records the complete program.
- REAPER records the backup successfully.
- Emergency Stop All immediately stops Farrago playback.
- The system completes a 90-minute test without interruption.

Make one routing change at a time and verify meters after every change. Never delete working configurations or overwrite fallback presets. If sound disappears, echo appears, or stability declines, restore the last working backup before continuing.

Before making changes, report the discovered signal flow and exact proposed routing. Wait for approval, then implement and document the final configuration, backup locations, and recovery procedure.

