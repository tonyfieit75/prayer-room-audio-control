# REAPER Backup Recording

Use REAPER as a backup audio recorder beside OBS. OBS remains the main video recorder. REAPER should not feed WhatsApp live audio.

OBS is the first layer of protection because its B1 recording source has the Prayer Room compressor and limiter. REAPER is the second layer: it gives a separate mic-only track for repair when the mixed OBS recording cannot isolate the SM58 voice.

## Recommended Tracks

| Track | Input | Purpose |
| --- | --- | --- |
| 1 Final Mix Backup | `Voicemeeter Out B1` | Same mix OBS records: mic, caller, music |
| 2 SM58 Mic Only | `Voicemeeter Out B3` | Clean mic-only track for repair, EQ, compression, and voice clarity |

## Voicemeeter Routing

The Prayer Room routing script sends:

- SM58 mic to `B1`, `B2`, and `B3`
- WhatsApp caller to `A1` and `B1`, never `B2` or `B3`
- VLC music to `A1`, `B1`, and `B2`, never `B3`

This makes `B3` a safe mic-only backup feed.

## Why This Matters

OBS currently records one mixed audio feed. If the voice is low after music or caller peaks, the voice cannot be cleanly raised without also raising noise and room artifacts.

REAPER fixes that by recording the SM58 separately. After service, the mic-only track can be compressed, EQ'd, and blended under the OBS recording.

If the OBS recording already sounds good, publish from OBS. If the voice is low, noisy, or buried under caller/music, use the REAPER `B3` mic-only track to repair the voice.

## First Test

1. Start Prayer Room normally.
2. Open REAPER.
3. Create two tracks.
4. Set Track 1 input to `Voicemeeter Out B1`.
5. Set Track 2 input to `Voicemeeter Out B3`.
6. Arm both tracks and record a 2-minute test with voice, caller, and VLC music.
7. Confirm Track 2 contains only the SM58 mic.
