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

If a recording contains only the SM58 mic, the B1 final mix and B3 mic-only
WAVs can be identical. That is not a failure by itself; B1 and B3 are carrying
the same mic signal in that moment. During a real service with VLC music, Zoom,
WhatsApp caller audio, browser audio, or other computer audio, the B1 final mix
should be different from the B3 mic-only backup.

## Why This Matters

OBS currently records one mixed audio feed. If the voice is low after music or caller peaks, the voice cannot be cleanly raised without also raising noise and room artifacts.

REAPER fixes that by recording the SM58 separately. After service, the mic-only track can be compressed, EQ'd, and blended under the OBS recording.

If the OBS recording already sounds good, publish from OBS. If the voice is low, noisy, or buried under caller/music, use the REAPER `B3` mic-only track to repair the voice.

## First Test

1. Start Prayer Room normally.
2. Press Stream Deck `Recording` > `REAPER Rec`, or run `Start-Reaper-Backup.bat` for a manual project-only launch.
3. REAPER opens `programs\reaper-backup\Prayer Room REAPER Backup.rpp`.
4. Confirm both tracks are armed.
5. Talk into the SM58 and play a little VLC music.
6. Track `1 FINAL MIX - Voicemeeter B1` should show the full service mix.
7. Track `2 SM58 MIC ONLY - Voicemeeter B3` should show only the SM58.
8. Press record in REAPER and make a 2-minute test.
9. You should not hear live monitoring while recording. That is intentional to prevent echo and feedback.
10. Stop, then press play in REAPER to hear the recorded playback.
11. Save. The audio files are saved in `C:\Users\tonyf\Videos\Prayer Room Recordings\REAPER Backups`.

If Track 2 does not show only the SM58, adjust the two input numbers in `scripts\Start-ReaperBackup.ps1`. The current starter values are `5` for B1 and `7` for B3.

## Stream Deck Recording Buttons

Use `Recording` > `REAPER Rec` to open the backup project and start recording.

Use `Recording` > `REAPER Stop` to stop REAPER, accept saved media, and convert the new WAV files to MP3. The WAV files stay in place as the clean backup source. The MP3 copies are created in `C:\Users\tonyf\Videos\Prayer Room Recordings\REAPER Backups\MP3`.

After conversion, the stop script compares the newest final-mix WAV and SM58
mic-only WAV. It prints a green message if the files are different. If they are
identical, it prints a yellow warning so you know to check whether the recording
was truly mic-only or whether B3 routing needs attention.
