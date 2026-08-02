# Feedback Recovery

If feedback starts, do this in order:

1. Turn down the Fosi amplifier.
2. Mute the SM58 in Voicemeeter.
3. Stop speaking into the mic.
4. Lower or disable the SM58 route to A1.
5. Confirm WhatsApp caller audio is not routed to B2.
6. Resume with one person testing remotely.

## Most Likely Causes

### Mic Too Loud In Ceiling Speakers

The SM58 is directional, but ceiling speakers can still bleed into the microphone. For this room, the mic should go to Zoom/WhatsApp, OBS, and REAPER, not loudly to A1 ceiling speakers. Use `Hear Self` for A2 headphone monitoring only.

### WhatsApp Caller Sent Back To WhatsApp

This creates an echo loop. WhatsApp caller audio should go to A1 and B1 only.

### Windows App Bypassing Voicemeeter

If WhatsApp or a music app outputs directly to the Focusrite, Voicemeeter cannot control the mix-minus routing. Keep app audio inside the Voicemeeter routing plan.

### OBS Capturing Extra Desktop Audio

OBS should record the controlled B1 mix. Extra Desktop Audio can double the sound or record unexpected sources.

## Safer Live Practice

Use this operating mode for prayer meetings:

- Ceiling speakers: remote callers and music.
- WhatsApp: SM58 and optional music.
- OBS: full B1 recording mix.
- SM58 to ceiling speakers: off.
- SM58 local monitoring: A2 headphones only.
- If people in the room must hear the SM58, use the Stream Deck `Room Mic` button. It routes SM58 to the ceiling at a very low gain with no gate/compressor. If it still sounds delayed, echoing, or shaky, stop using software PA and move the room mic feed to a hardware/direct-monitor path.
