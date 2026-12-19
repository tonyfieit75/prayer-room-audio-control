# Home Office Farrago and Audio Hijack Phase

Date: 2026-12-18  
System: Home-office Le Cri Du Soir weekday production Mac

## Status

This phase is implemented and passed a controlled live test. The existing weekday service scheduler was intentionally left unchanged before the evening service.

## Validated production path

1. Scarlett microphone input enters the Audio Hijack `LC Voice Processing` session.
2. Speech Denoise and gentle compression feed `LC Processed Mic`.
3. Farrago supplies worship music, weekday spots, IEP, start-service audio, and end-service audio.
4. Audio Hijack's `LC Background Music Ducking` session lowers Farrago music while the microphone is active.
5. The combined processed microphone and ducked program feed `LC Service Send` for Zoom and `LC Program Record` for OBS/recording.
6. `LC Zoom Return` is excluded from the Zoom send to prevent return-loop echo.

## Farrago production set

- Set: `Le Cri Du Soir — Production`
- Set UUID: `4C435344-5052-4F44-5543-54494F4E0001`
- Worship loops continuously.
- Weekday, IEP, start-service, and end-service tiles use fixed UUIDs so controls remain stable when source audio is refreshed.

## Spot Today controller

The controller sends OSC to Farrago on port `7456`. Farrago trigger endpoints require an OSC integer argument of `1`; address-only UDP packets are accepted but ignored.

The working packet format is:

1. OSC address
2. Type tag `,i`
3. Big-endian integer `1`

Timing:

- Worship begins first.
- Selected weekday spot begins two seconds later.
- Spot plays for 32 seconds.
- Worship continues.
- Controller waits 208 seconds.
- The next spot therefore begins exactly 240 seconds after the prior spot began.

On Friday 2026-12-18, the controlled test recorded:

- Friday spot start: 17:58:41 CST
- Friday spot stop: 17:59:13 CST
- Exact spot duration: 32 seconds
- Worship continued after the spot.

## Stream Deck controls

The Spots folder uses official Farrago actions for direct tiles and a controller action for `Spot Today`.

- Spot Today
- Worship
- Lundi
- Mardi
- Mercredi
- Jeudi
- Vendredi
- IEP
- Start Service
- End Service
- STOP ALL

`STOP ALL` terminates the repeating controller and stops all Farrago playback.

## Startup order

Production audio applications must start in this order:

1. Loopback
2. Wait for `LC Music Input` to register
3. Audio Hijack
4. Farrago
5. Stream Deck

This prevents Audio Hijack from opening with missing virtual devices and producing repeated alert windows.

## Existing weekday automation boundary

The established `org.lecridusoir.weekday-service` LaunchAgent remains the active service scheduler:

- Monday-Friday at 7:00 PM Central: warmup, OBS/Zoom/countdown, and Spot Today
- 8:00 PM Central: stop warmup audio and perform the start-service transition

The scheduler was verified loaded and watching all weekday calendar triggers. Its prior weekday runs exited successfully. It was not modified during this Farrago validation phase to avoid introducing risk before service.

## Next integration phase

The integration is now installed. Before the 7:00 PM automation opens Zoom, `Ensure-Production-Audio.command` validates Loopback, applies stable clean-voice mode, and confirms both Audio Hijack sessions are running. It then starts Farrago Spot Today. At 8:00 PM the transition stops Farrago and plays the managed start-service tile.

Following a live voice-wobble incident, Speech Denoise and Simple Compressor were bypassed. Scarlett input 2 remains centered, ducking remains active, and `LC Service Send` receives only the combined `LC Ducked Music` path. Direct processed-mic and hardware-mic sources stay muted in the Zoom send.

## Safety rules

- Never include `LC Zoom Return` in `LC Service Send`.
- Do not enable duplicate Scarlett, Loopback, Focusrite direct-monitor, or Audio Hijack microphone monitoring paths.
- Do not edit the live scheduler immediately before service.
- Back up Loopback, Audio Hijack, Farrago, Stream Deck, OBS, and scheduler files before integration.
- Do not commit application license keys or private configuration backups.

