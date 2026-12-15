# Upstairs Mac Simple Baseline

## Purpose

This is the first-stage Mac replacement for the existing upstairs Windows Sunday-service computer. It intentionally excludes Stream Deck, music/spots, scheduled service automation, Synergy, and automated Zoom shutdown.

## Separate systems

The Le Cri Du Soir installation consists of two independent systems:

- **Office Mac:** Le Cri Du Soir service, Monday through Friday. Its automation, music, spots, countdown, Stream Deck configuration and schedules remain on the office Mac.
- **Upstairs MacBook Neo:** Sunday sanctuary service only. It uses the Scarlett 4i4, Zoom, OBS, REAPER, Loopback, Fosi amplifier and ceiling speakers with manual operation.

Do not copy office launch agents, weekday schedules, media automation, Stream Deck profiles, Synergy configuration or office-specific Loopback files to the upstairs Mac. The shared repository is a source of documentation and selected assets, not permission to clone the complete office configuration.

The upstairs Windows computer remains available as a fallback until the Mac passes a complete 90-minute Sunday-service test and at least one supervised Sunday service.

## Confirmed hardware

- MacBook Neo 13-inch, A18 Pro, 8 GB memory, 512 GB SSD
- Focusrite Scarlett 4i4 3rd Gen
- Shure wireless SM58 microphone through a Shure BLX88 receiver
- Fosi Audio TB10D amplifier
- Polk Audio RC80i ceiling speakers

## Software

- Focusrite Control
- Loopback
- Zoom Workplace
- OBS Studio
- REAPER

All audio applications must use 48 kHz.

## Physical signal path

```text
Wireless SM58 -> Shure BLX88 -> Scarlett 4i4 input 1

Mac/Loopback -> Scarlett 4i4 stereo line output pair
             -> Fosi TB10D
             -> Polk RC80i ceiling speakers
```

The Scarlett direct-monitor/custom mix must not send input 1 directly to the ceiling speakers. The microphone is sent to Zoom and recording in software, but is excluded from the local speaker path by default.

## Loopback devices

### LC Service Send

Purpose: Zoom microphone.

Sources:

- Scarlett 4i4 input 1
- Center input 1 equally into left and right

Exclusions:

- Never include `LC Zoom Return`
- Never monitor this device to the Scarlett

### LC Zoom Return

Purpose: Zoom speaker output and local participant playback.

Configuration:

- Pass-Thru source
- Monitor to the Scarlett stereo output pair feeding the Fosi amplifier

This device must not feed `LC Service Send`.

### LC Program Record

Purpose: complete OBS and REAPER recording input.

Sources:

- Scarlett 4i4 input 1, centered
- `LC Zoom Return`, stereo

Monitoring:

- Off

This records both the host microphone and Zoom participants without returning participant audio to Zoom.

## Focusrite configuration

- Sample rate: 48 kHz
- BLX88 receiver: Scarlett input 1
- Direct monitoring of input 1 to the amplifier outputs: off
- Amplifier output pair: stereo playback only
- Phantom power: off for the BLX88 receiver unless its documentation explicitly requires otherwise
- Input gain: set from a live level check; never clip red

Do not restore the Windows `working1.ff` snapshot on the Mac. Rebuild the output mix deliberately so the microphone is not unintentionally sent to the ceiling speakers.

## Zoom

- Microphone: `LC Service Send`
- Speaker: `LC Zoom Return`
- Camera: `OBS Virtual Camera`
- Automatically adjust microphone volume: off after manual level calibration
- Spatial audio: off
- Extra ringtone device: off

Zoom's own return must never be included in `LC Service Send`.

## OBS

- Profile: `Prayer Room`
- Scene collection: `Prayer Room`
- Canvas: 1920x1080
- Output: 1280x720
- Frame rate: 30 FPS
- Encoder: Apple hardware H.264
- Recording format: MKV
- Audio sample rate: 48 kHz stereo
- Audio source: `LC Program Record`
- Audio monitoring: Monitor Off
- Virtual Camera: started manually when needed
- Recording folder: `~/Movies/Prayer Room Recordings`

Disable Desktop Audio and every unused global audio source to prevent duplicate sound.

## REAPER

- Audio system: CoreAudio
- Input device: `LC Program Record`
- Sample rate: 48 kHz
- Buffer: begin at 256 samples; use 512 if stability requires it
- One stereo track: `LC Program Record Backup`
- Track record monitoring: off
- Master/hardware monitoring: off
- Recording format: 24-bit WAV
- Recording folder: `~/Movies/Prayer Room Recordings/REAPER Backups`

REAPER is a backup recorder only. It must not route audio to the Scarlett during service.

## Manual startup

1. Connect power, Scarlett 4i4 and network.
2. Turn the Fosi amplifier down.
3. Open Focusrite Control and confirm the safe output routing.
4. Open Loopback and confirm all three devices are on.
5. Open OBS and select `Prayer Room`.
6. Open REAPER and load the backup project.
7. Open Zoom.
8. Confirm Zoom microphone, speaker and camera selections.
9. Start OBS Virtual Camera manually.
10. Perform the sound check below before raising the amplifier.

## Sound check

1. Speak into the wireless SM58 and confirm `LC Service Send` moves.
2. Confirm the OBS `LC Program Record` meter moves.
3. Confirm the REAPER backup track moves while record monitoring remains off.
4. Join Zoom from a separate remote device using headphones.
5. Confirm the remote device hears the SM58 clearly.
6. Confirm the room hears the remote participant through the ceiling speakers.
7. Confirm the remote participant does not hear their voice returned.
8. Confirm the SM58 is not locally reproduced through the ceiling speakers.
9. Make a short OBS and REAPER recording and review both after stopping.
10. Raise the Fosi amplifier gradually to the required room level.

## Manual shutdown

1. End the Zoom meeting manually for all participants.
2. Stop OBS recording.
3. Stop REAPER recording.
4. Stop OBS Virtual Camera.
5. Close Zoom, OBS and REAPER.
6. Turn down the Fosi amplifier.

## Recovery

If participants hear echo:

1. Mute the Zoom microphone temporarily.
2. Verify Zoom microphone is `LC Service Send`, not `LC Program Record`.
3. Verify `LC Zoom Return` is absent from `LC Service Send`.
4. Verify Scarlett direct monitoring is off.

If the room has no participant sound:

1. Verify Zoom speaker is `LC Zoom Return`.
2. Verify `LC Zoom Return` is monitoring to the correct Scarlett stereo output pair.
3. Verify the Scarlett output and Fosi amplifier are on and turned up safely.

If OBS or REAPER has no sound:

1. Verify its input is `LC Program Record`.
2. Verify `LC Program Record` contains the Scarlett mic and `LC Zoom Return`.
3. Do not change Zoom routing while troubleshooting the recorder.

If audio crackles or pauses:

1. Confirm every app is at 48 kHz.
2. Increase the REAPER buffer from 256 to 512.
3. Connect the Scarlett directly to the Mac instead of an unpowered hub.
4. Close non-service applications.

## Acceptance requirements

The upstairs Mac is ready to replace the upstairs Windows Sunday-service computer only after:

- A complete 90-minute test has no audio dropouts
- A remote Zoom participant hears the microphone clearly
- The room hears Zoom participants clearly
- No participant echo is present
- The microphone is not unintentionally monitored through the ceiling speakers
- OBS records the full program
- REAPER records the full program independently
- OBS Virtual Camera remains stable
- The upstairs Windows computer remains immediately available during the first supervised Sunday service

