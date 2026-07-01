# Home Office Validation - 2026-06-28

## Current Status

Home-office branch: `home-office`

The Scarlett Solo 4th Gen is connected and visible to macOS. The visible Loopback `LC` devices are repaired and visible to CoreAudio. OBS is configured to use Scarlett Solo as the centered mono microphone input.

2026-06-29 repair: Loopback's visible UI model was still storing an old `Scarlett 4i4 USB` source even though macOS saw the Scarlett Solo. The home-office automation now repairs both Loopback storage files:

- `~/Library/Preferences/com.rogueamoeba.arkaudiod.plist`
- `~/Library/Application Support/Loopback/Devices.plist`

After rerunning the automation, both files show `Scarlett Solo 4th Gen` for the repaired `LC` devices.

Follow-up repair on 2026-06-29: Loopback still showed `Device Missing` because the hardware reference needed the full USB model identifier, not only the friendly device name. The saved Loopback reference now contains `Scarlett Solo 4th Gen:1235:8218`, matching the Solo's Focusrite USB vendor/product identity.

Zoom Stream Deck handoff applied on 2026-06-29: the repo now includes `MAC_ZOOM_STREAM_DECK_SETUP.md`, Zoom countdown/background assets, weekday presenter assets, and Mac `.command` launchers for the `Zoom Test` Stream Deck folder. The local OBS `Prayer Room` scene collection was updated with `Zoom Countdown` and `Zoom Presenter`; the current OBS virtual camera source is `Zoom Countdown`.

The Shure SRH440A headphones are connected to the Scarlett Solo headphone output. `LC Zoom Return` monitors to Scarlett Solo outputs, so Zoom participant audio reaches the headphones through the Solo.

The KRK monitor is not connected yet, so the mono monitor route remains pending.

Live screenshot note: Focusrite Control showed the microphone signal on `Analogue 2`, not `Analogue 1`. Loopback routing now centers Scarlett Solo input 2 for the visible `LC` devices.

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
Default output: Scarlett Solo 4th Gen / headphones when selected for service
```

This means Zoom, OBS, and Reaper must be set explicitly to Scarlett Solo or the repaired `LC` Loopback devices. Do not rely on the macOS default input.

## Existing Loopback Finding

The old service devices still exist and are not the home-office baseline, but they are repaired for this Mac because they are the names already visible in Zoom and OBS:

- `LC Service Send`
- `LC Program Record`
- `LC Zoom Return`

The old `LC Service Send` previously referenced the Scarlett 4i4 in Loopback's visible device model. The home-office setup now repairs the visible `LC ...` devices to use Scarlett Solo, so the Loopback sidebar does not show missing Scarlett 4i4 hardware during home-office use.

## Applied Home-Office Automation

The live setup was applied with this Mac `.command` file:

```bash
scripts/macos/Configure-HomeOffice-Mac.command
```

It runs:

1. `scripts/macos/Backup-HomeOffice-Settings.command`
2. `scripts/macos/Configure-Loopback-HomeOffice.swift`
3. `scripts/macos/Install-OBS-HomeOffice-Mac.swift`
4. Loopback helper restart so macOS loads the repaired `LC` devices

Backup created:

```text
/Users/tonyfieit/Documents/Codex/2026-06-11/is-there-screenshot-software-call-ice/work/prayer-room-audio-control/local-backups/home-office-20260629-103101
/Users/tonyfieit/Documents/Codex/2026-06-11/is-there-screenshot-software-call-ice/work/prayer-room-audio-control/local-backups/home-office-20260629-103651
/Users/tonyfieit/Documents/Codex/2026-06-11/is-there-screenshot-software-call-ice/work/prayer-room-audio-control/local-backups/home-office-20260629-112909
```

## Current Loopback Devices

These devices are visible to CoreAudio on this Mac after the 2026-06-29 repair:

```text
LC Program Record
LC Zoom Return
LC Service Send
```

### `LC Service Send`

Use this as the Zoom microphone when Zoom needs both voice and VLC music.

Sources:

- Scarlett Solo input 2, centered to channels 1 and 2
- VLC, optional program music

Does not include Zoom return audio.

### `LC Program Record`

Use this as the OBS/Reaper program recording input when a Loopback mix is needed.

Sources:

- Scarlett Solo input 2, centered
- VLC

Verified after the 2026-06-29 repair:

- `LC Service Send` audio-device source UID is `AppleUSBAudioEngine:Focusrite:Scarlett Solo 4th Gen:S19Z6NZ58B21C5:1,2`.
- `LC Service Send` hardware model identifier is `Scarlett Solo 4th Gen:1235:8218`.
- `LC Service Send` sends Scarlett Solo input channel 2 to both Loopback output channels.
- `LC Program Record` now includes a Scarlett Solo source and sends input channel 2 to both Loopback output channels.
- `LC Zoom Return` monitor is `Scarlett Solo 4th Gen` with two output channels.

### `LC Zoom Return`

Use this as the Zoom speaker output.

Sources:

- Pass-through audio from Zoom

Monitor:

- Scarlett Solo outputs / Shure SRH440A headphones

### Future KRK Mono Monitor

Use this later for single-speaker playback/editing after the KRK is connected.

Sources:

- Pass-through playback audio

Status: pending KRK connection and listening validation.

## OBS Intended State

The OBS script updates the existing `Prayer Room` scene/profile:

- Audio input: `Scarlett Solo 4th Gen`
- CoreAudio UID: detected dynamically
- Mono/center flag: enabled
- Gain filter: `SM7dB Clean Gain +0 dB`
- Sample rate: 48 kHz
- Recording folder: `/Users/tonyfieit/Movies/Le Cri Du Soir Home Office Recordings`
- Zoom scenes installed: `Zoom Countdown`, `Zoom Presenter`, `13cri`
- Zoom presenter assets: `/Users/tonyfieit/Documents/Presenter/lundi.png` through `vendredi.png`
- Special program presenter asset: `/Users/tonyfieit/Documents/Presenter/13 jours.png`
- Zoom background music asset: `assets/zoom/background/Sound_Background_Music.mp3`

## Zoom Modes

Voice-only mode:

```text
Microphone: Scarlett Solo 4th Gen
Speaker: LC Zoom Return, monitored through Scarlett Solo / Shure SRH440A headphones
```

Voice + music mode:

```text
Microphone: LC Service Send
Speaker: LC Zoom Return
```

Do not use `LC Program Record` as the Zoom microphone.

## Completed

- [x] Scarlett Solo 4th Gen detected by macOS
- [x] Live backup created
- [x] Loopback `LC` devices visible to CoreAudio
- [x] OBS audio source set to Scarlett Solo 4th Gen
- [x] Loopback visible `LC` devices repaired from Scarlett 4i4 to Scarlett Solo
- [x] Loopback UI model `Devices.plist` updated so the old Scarlett 4i4 source does not come back after reopening Loopback
- [x] Loopback Scarlett Solo reference updated with full USB model identifier `Scarlett Solo 4th Gen:1235:8218`
- [x] OBS Zoom Countdown and Zoom Presenter scenes installed
- [x] Mac Zoom Test Stream Deck command files created

## Still Pending

- Confirm SM7dB 48V is on.
- Calibrate SM7dB preamp and Scarlett gain.
- Make a short OBS recording.
- Verify Zoom remote participant hears voice without echo.
- Verify VLC reaches Zoom only in voice + music mode.
- Quit and reopen Zoom if it was open before the repaired `LC` devices were loaded.
- Connect KRK and validate a future mono monitor route.
