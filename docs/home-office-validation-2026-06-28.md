# Home Office Validation - 2026-06-28

## Current Status

Home-office branch: `home-office`

The Scarlett Solo 4th Gen is connected and visible to macOS. Loopback home-office devices are created and visible to CoreAudio. OBS is configured to use Scarlett Solo as the centered mono microphone input.

The KRK monitor is not connected yet, so KRK mono monitoring is configured but cannot be validated today.

Live screenshot note: Focusrite Control showed the microphone signal on `Analogue 2`, not `Analogue 1`. Loopback routing now centers Scarlett Solo input 2 for the new `LCS` devices and the older visible `LC` devices.

## Detected macOS Audio Devices

Detected by `system_profiler SPAudioDataType` and `scripts/macos/List-CoreAudioDevices.swift`:

```text
Scarlett Solo 4th Gen
Manufacturer: Focusrite
Input Channels: 4
Output Channels: 2
Sample Rate: 48000
CoreAudio UID: AppleUSBAudioEngine:Focusrite:Scarlett Solo 4th Gen:S19Z6NZ58B21C5:1,2
```

Current macOS defaults at detection time:

```text
Default input: EarPods Microphone
Default output: External Headphones
```

This means Zoom, OBS, and Reaper must be set explicitly to Scarlett Solo or the `LCS` Loopback devices. Do not rely on the macOS default input.

## Existing Loopback Finding

The old service devices still exist and are not the home-office baseline:

- `LC Service Send`
- `LC Program Record`
- `LC Zoom Return`

The old `LC Service Send` still referenced the Scarlett 4i4. The old `LC Service Send` and `LC Program Record` also showed self-feed routes. The home-office setup creates separate `LCS ...` devices for Scarlett Solo and now also repairs the visible `LC ...` devices to use Scarlett Solo, so the Loopback sidebar does not show missing Scarlett 4i4 hardware during home-office use.

## Applied Home-Office Automation

The live setup was applied with this Mac `.command` file:

```bash
scripts/macos/Configure-HomeOffice-Mac.command
```

It runs:

1. `scripts/macos/Backup-HomeOffice-Settings.command`
2. `scripts/macos/Configure-Loopback-HomeOffice.swift`
3. `scripts/macos/Install-OBS-HomeOffice-Mac.swift`
4. Loopback helper restart so macOS loads the new `LCS` devices

Backup created:

```text
/Users/tonyfieit/Documents/Codex/2026-06-11/is-there-screenshot-software-call-ice/work/prayer-room-audio-control/local-backups/home-office-20260628-173741
```

## Intended Loopback Devices

These devices are now visible to CoreAudio:

```text
LCS Zoom Mic + Program
LCS Zoom Return
LCS Record Mix
LCS KRK Mono Monitor
```

### `LCS Zoom Mic + Program`

Use this as the Zoom microphone when Zoom needs both voice and VLC music.

Sources:

- Scarlett Solo input 2, centered to channels 1 and 2
- VLC, optional program music

Does not include Zoom return audio.

### `LCS Record Mix`

Use this as the OBS/Reaper full-service recording mix only when needed.

Sources:

- Scarlett Solo input 2, centered
- VLC
- `LCS Zoom Return`

## Repaired Visible LC Devices

These older visible devices are also repaired for home-office use:

```text
LC Service Send: Scarlett Solo input 2 + VLC
LC Program Record: Scarlett Solo input 2 + VLC + LC Zoom Return
LC Zoom Return: monitored to Scarlett Solo outputs/headphones
```

### `LCS Zoom Return`

Use this as the Zoom speaker output.

Sources:

- Pass-through audio from Zoom

Monitor:

- Scarlett Solo outputs/headphones

### `LCS KRK Mono Monitor`

Use this later for single-speaker playback/editing after the KRK is connected.

Sources:

- Pass-through playback audio

Monitor:

- Scarlett Solo output L only, with stereo summed to mono

Status: configured, pending KRK connection and listening validation.

## OBS Intended State

The OBS script updates the existing `Prayer Room` scene/profile:

- Audio input: `Scarlett Solo 4th Gen`
- CoreAudio UID: detected dynamically
- Mono/center flag: enabled
- Gain filter: `SM7dB Clean Gain +0 dB`
- Sample rate: 48 kHz
- Recording folder: `/Users/tonyfieit/Movies/Le Cri Du Soir Home Office Recordings`

## Zoom Modes

Voice-only mode:

```text
Microphone: Scarlett Solo 4th Gen
Speaker: Scarlett Solo 4th Gen/headphones
```

Voice + music mode:

```text
Microphone: LC Service Send
Speaker: LC Zoom Return
```

If the `LCS` devices are visible in Zoom, `LCS Zoom Mic + Program` and `LCS Zoom Return` are also valid. The visible `LC` names are preferred for this Mac because they are already registered in CoreAudio and now repaired to Scarlett Solo.

Do not use `LC Program Record` or `LCS Record Mix` as the Zoom microphone because they can include Zoom return audio.

## Completed

- [x] Scarlett Solo 4th Gen detected by macOS
- [x] Live backup created
- [x] Loopback home-office devices created
- [x] Loopback `LCS` devices visible to CoreAudio
- [x] OBS audio source set to Scarlett Solo 4th Gen

## Still Pending

- Confirm SM7dB 48V is on.
- Calibrate SM7dB preamp and Scarlett gain.
- Make a short OBS recording.
- Verify Zoom remote participant hears voice without echo.
- Verify VLC reaches Zoom only in voice + music mode.
- Quit and reopen Zoom if it was open before the `LCS` devices were created.
- Connect KRK and validate `LCS KRK Mono Monitor`.
