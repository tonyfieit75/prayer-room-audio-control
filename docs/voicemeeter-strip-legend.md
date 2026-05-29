# Voicemeeter Strip Legend

Use the strip number first. The green "Fader Gain" text is only the volume fader label, not the routing purpose.

## Buses

| Button | Meaning |
| --- | --- |
| A1 | Room ceiling speakers through Focusrite |
| B1 | OBS recording mix |
| B2 | WhatsApp microphone send |

## Strips

| Voicemeeter strip | Label | What it is | Safe buttons |
| --- | --- | --- | --- |
| Stereo Input 1 | `1 MIC -> OBS+WA` | SM58 microphone | `B1` on, `B2` on, `A1` off |
| Stereo Input 2 | `2 CALLER -> ROOM+OBS` | WhatsApp caller audio from Cable A | `A1` on, `B1` on, `B2` off |
| Stereo Input 3 | `3 MUSIC -> ALL` | VLC/music from Cable B | `A1` on, `B1` on, `B2` on |
| Virtual Input 1 | `6 PC AUDIO -> ROOM+OBS` | Normal computer audio | `A1` on, `B1` on, `B2` off |

## Rule

Never turn `B2` on for the caller strip. That sends the caller back to themselves.
