# Audio Routing Checklist

## Windows Sound Settings

Set Windows default output to a Voicemeeter input, not directly to Focusrite, when you want system/music audio controlled by Voicemeeter.

Recommended WhatsApp settings:

| WhatsApp Setting | Recommended Device |
| --- | --- |
| Microphone | Voicemeeter B2 output / Aux virtual output |
| Speaker | Voicemeeter input path used for app audio |

Exact device names vary by installation, so choose the Voicemeeter virtual device that corresponds to your B2 send for the WhatsApp microphone.

## Voicemeeter Potato Routing

### Hardware Out

| Output | Device |
| --- | --- |
| A1 | Focusrite Scarlett Output 1/2 |

Focusrite Output 1/2 goes to the Fosi amplifier, then to the Polk RC80i ceiling speakers.

### Input Routing

| Source | A1 | B1 | B2 |
| --- | --- | --- | --- |
| SM58 / Focusrite Input 1 | Off or very low | On | On |
| Music / system audio | On | On | Optional |
| WhatsApp caller audio | On | On | Off |

## OBS

Use one controlled audio source:

```text
Voicemeeter B1 / main recording mix
```

Avoid uncontrolled Desktop Audio unless you specifically know why it is enabled.

## Live Sound-Check

1. Turn the Fosi amplifier low.
2. Mute the SM58 in Voicemeeter.
3. Start WhatsApp test call with one remote person.
4. Confirm the room hears the remote person through ceiling speakers.
5. Confirm OBS meters move for the remote person.
6. Unmute SM58.
7. Confirm remote person hears your mic.
8. Confirm remote person does not hear their own voice echoing back.
9. Raise room speaker volume slowly.
10. Save the working Voicemeeter preset.

## Recommended Mic Settings

- SM58 gain: strong green/yellow meter, no red clipping.
- Noise gate: light, only enough to close when nobody speaks.
- Compressor: gentle, so prayer speech stays even.
- A1 mic send: off unless the room truly needs reinforcement.

