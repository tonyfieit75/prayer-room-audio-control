# Prompt for Codex on the New Upstairs Mac

Give the text below to Codex running on the new upstairs Mac.

---

Configure this Mac as the simple Le Cri Du Soir upstairs sanctuary system for **Sunday service only** by following `docs/upstairs-mac-simple-baseline.md` from the `prayer-room-audio-control` repository.

This Mac is a separate system from the office Mac. The office Mac continues to operate Le Cri Du Soir Monday through Friday. Do not import, alter or disable anything on the office Mac.

Scope is strictly limited to:

- Scarlett 4i4 3rd Gen configuration
- Loopback audio routing and echo prevention
- Zoom microphone, speaker and camera configuration
- OBS scenes, MKV recording and Virtual Camera
- REAPER backup recording
- Fosi TB10D and ceiling-speaker output
- Manual startup, sound check, recording and shutdown
- Core audio recovery documentation

Do not install or configure:

- Stream Deck controls
- Background worship music or weekday spots
- Start-service or end-service audio
- 7:00 PM automation
- 8:00 PM service transition automation
- Automated Zoom meeting shutdown
- Synergy
- Scheduled service automation
- Office Mac launch agents, weekday configuration or office-specific Loopback preference files

Safety requirements:

1. Back up every existing configuration before modifying it.
2. Detect the actual Scarlett CoreAudio UID; do not reuse a UID copied from another Mac.
3. Use 48 kHz throughout.
4. Keep Scarlett direct monitoring of the wireless microphone out of the ceiling-speaker path.
5. Never include Zoom return audio in the Zoom microphone device.
6. Keep OBS and REAPER monitoring off.
7. Do not play test audio or start a Zoom call without the user's approval.
8. Do not remove or modify the working upstairs Windows system until the Sunday Mac setup passes acceptance testing.
9. Do not claim completion until a remote two-device Zoom test and recording review have passed.
10. Do not clone the complete office Mac configuration. Recreate only the approved Sunday-service components listed in this prompt.

Required Loopback devices:

- `LC Service Send`: Scarlett input 1 centered; used as Zoom microphone; no monitoring.
- `LC Zoom Return`: Pass-Thru; used as Zoom speaker; monitored only to the Scarlett stereo outputs feeding the Fosi amplifier.
- `LC Program Record`: Scarlett input 1 centered plus `LC Zoom Return`; used by OBS and REAPER; no monitoring.

Required application settings:

- Zoom microphone: `LC Service Send`
- Zoom speaker: `LC Zoom Return`
- Zoom camera: `OBS Virtual Camera`
- OBS audio input: `LC Program Record`
- REAPER input: `LC Program Record`
- OBS and REAPER: 48 kHz with monitoring off
- OBS: 1920x1080 canvas, 1280x720 output, 30 FPS, Apple hardware H.264, MKV
- REAPER: stereo 24-bit WAV backup recording

First inspect the Mac, connected Scarlett, current applications and existing settings. Report any blocker before making a risky change. Then configure only the approved scope, preserve backups, and produce a concise completion report containing exact device names, backup paths, settings applied and tests still awaiting user approval.
