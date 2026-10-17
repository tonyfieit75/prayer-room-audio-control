# Le Cri Du Soir Home Office Mac Audio Setup

This document records the `home-office` branch for the one-person Mac recording and Zoom setup.

## Branch

Home-office work is kept on the `home-office` branch.

## Mac Script Rule

This is a Mac computer setup. New execution files for this branch must use Mac-friendly scripts:

- `.command` for double-clickable Stream Deck or Finder launchers
- `.sh` only for lower-level shell helpers when needed

Do not create new `.bat` launchers for this branch. Batch files are Windows-only. Existing `.bat` files in the repository are legacy Windows automation from the earlier setup and should not be used for the Mac home-office system.

## Purpose

The home-office setup updates the existing Le Cri Du Soir System 2 Mac configuration for meditation, podcast-style recording, and remote Zoom services.

Use the current working Mac configuration as the baseline. Do not rebuild everything from scratch, and do not remove existing Loopback, OBS, Zoom, VLC, or Reaper settings unless a change is specifically required.

## Primary Hardware

- Microphone: Shure SM7dB
- Audio interface: Focusrite Scarlett Solo 4th Gen
- Headphones: Shure SRH440A connected to Scarlett Solo headphone output
- Studio monitor: one KRK Kreate 5 Latte powered monitor
- Computer: Mac
- Software: Loopback, Zoom, OBS Studio, VLC, Reaper, Stream Deck

Not used in the home-office setup:

- Elgato capture card
- iRig Stream
- Mobile backup audio path
- Camera or HDMI capture workflow
- Fosi amplifier and Polk ceiling speakers as the primary monitoring path

## Physical Connections

```text
Shure SM7dB
    |
    | XLR cable
    v
Focusrite Scarlett Solo 4th Gen
    |
    | USB-C
    v
Mac

Scarlett Solo Line Output L
    |
    | Balanced 1/4-inch TRS-to-TRS cable
    v
One KRK Kreate 5 Latte monitor

Shure SRH440A headphones
    |
    v
Scarlett Solo headphone output
```

The Shure SRH440A headphones are integrated through the Scarlett Solo outputs. In Loopback, `LC Zoom Return` monitors to `Scarlett Solo 4th Gen`, so Zoom participant audio reaches the Scarlett headphone output.

The KRK is powered and connects directly to the Scarlett Solo. Do not route the KRK through the Fosi amplifier.

Recommended KRK connection for one speaker:

```text
Scarlett Solo Line Output 1 / Left
    |
    | Balanced 1/4-inch TRS cable
    v
KRK Kreate 5 Latte balanced input
```

Keep the KRK powered off or turned down while the microphone is live in Zoom. The Solo headphone output and rear line outputs share the same main playback path, so any Zoom return heard in the headphones can also feed the KRK if it is connected and turned up.

## Main Use Cases

### Meditation And Podcast Recording

- SM7dB is the only microphone.
- Use Shure SRH440A headphones while speaking.
- Turn the KRK off, mute it, or reduce it while recording.
- Record the microphone as a centered mono source.
- Keep background music stereo in the final recording when appropriate.
- Use Reaper as a backup recorder when needed.
- Use OBS for recording when the presenter/visual workflow is needed.

### Remote Zoom Services

- Use Shure SRH440A headphones while the microphone is active.
- Do not play Zoom return audio through the KRK while the microphone is open.
- Do not route Zoom participants back into the Zoom microphone feed.
- VLC/program audio may be mixed into Zoom through Loopback when required.
- Prevent echo, feedback, and recursive audio loops.

### Playback And Editing

- Use the single KRK for playback/editing only when the microphone is not active.
- Create a mono monitoring path for the single KRK.
- Do not permanently collapse recorded or streamed stereo program audio to mono.
- Mono conversion should affect only the single-speaker monitoring path.

## SM7dB Starting Points

Quiet meditation or podcast voice:

- SM7dB preamp: `+28 dB`
- Scarlett 48V phantom power: on
- Scarlett input gain: begin low and calibrate
- Normal speech peaks: about `-12 dBFS` to `-6 dBFS`

Louder preaching:

- SM7dB preamp: test `+18 dB`
- Scarlett 48V phantom power: on
- Reduce Scarlett gain as needed to prevent clipping

General rules:

- Keep the microphone about 2 to 4 inches from the mouth.
- Do not add a Cloudlifter or external microphone preamp.
- Test Focusrite Air mode off and on, then keep the clearer setting.
- Do not enable hardware direct monitoring and delayed software monitoring at the same time.

## Required Mac Audio Configuration

Before changing live settings:

1. Confirm macOS sees the Scarlett Solo 4th Gen.
2. Record the current macOS input and output selections.
3. Back up or document the existing Loopback devices.
4. Back up or document the OBS profile and scene collection.
5. Back up or document the Reaper template/settings.
6. Back up or document Zoom microphone and speaker settings.
7. Remove or disable active Elgato and iRig Stream references.

Do not assume device names. Use the exact names shown by macOS.

## Automation Files

Home-office automation is kept under `scripts/macos/`:

```bash
scripts/macos/Check-HomeOffice-Mac.command
scripts/macos/Backup-HomeOffice-Settings.command
scripts/macos/Configure-HomeOffice-Mac.command
scripts/macos/Start-HomeOffice-Mac.command
```

`Configure-HomeOffice-Mac.command` is the main setup command. It backs up the current Mac app settings first, then repairs the visible `LC` Loopback devices, then updates OBS to use the Scarlett Solo as the centered mono microphone source.

Current home-office routing captures Scarlett Solo input 2 for the SM7dB path and copies that mono signal to both left and right. Seeing signal only on `R` / channel 2 in Loopback is expected when the mic is plugged into Scarlett input 2. Do not also mix input 1 into the service mic path; an empty boosted input can add noise.

The automation repairs the visible `LC Service Send`, `LC Program Record`, and `LC Zoom Return` devices to use Scarlett Solo. On this Mac, use these visible `LC` names in Zoom.

Loopback stores routing in two places:

- `~/Library/Preferences/com.rogueamoeba.arkaudiod.plist` for the audio engine.
- `~/Library/Application Support/Loopback/Devices.plist` for the visible Loopback device layout.

Both files must be repaired when replacing hardware. If only the audio engine preference is changed, Loopback can reopen the old visual model and restore a missing Scarlett 4i4 source. The home-office command now updates both files and backs both up before writing.

For the Scarlett Solo 4th Gen, Loopback also expects the full USB model identifier `Scarlett Solo 4th Gen:1235:8218` inside its saved hardware reference. If the saved reference only says `Scarlett Solo 4th Gen`, Loopback can show a yellow `Device Missing` warning even while macOS Sound correctly shows the Solo connected.

## Loopback Device Plan

### `LC Service Send`

Sources:

- Scarlett Solo microphone input
- Direct background/program music

Destination:

- Zoom microphone input

Rules:

- Do not include Zoom output/return audio.
- Center Scarlett input 2 so the SM7dB mono microphone records on both left and right.
- Prevent duplicate microphone paths.
- Do not include Elgato or iRig Stream.

### `LC Program Record`

Sources as needed:

- Scarlett Solo microphone
- `LC Service Send` music/program bus
- Zoom return audio
- Other approved Mac audio sources

Destination:

- OBS and/or Reaper recording input

Rules:

- Keep the microphone centered.
- Do not route `LC Program Record` back into itself.
- Avoid capturing the same source twice.
- Preserve stereo program audio where appropriate.
- Do not include Elgato or iRig Stream.

### `LC Zoom Return`

Sources:

- Pass-through return audio from Zoom

Monitor:

- Scarlett Solo outputs/headphones

Rules:

- Use this as Zoom speaker output.
- Do not include this return audio in `LC Service Send`.
- Keep the speaker level high enough for headphones/monitoring but low enough to avoid feedback.

### Future KRK Mono Monitor

Purpose:

- Sum left and right playback channels to mono for the single KRK.
- Send the mono monitor signal to Scarlett Solo Output L only.
- Do not alter the stereo signal used for recordings or streams.

### KRK Stereo Pair

When the second KRK Kreate 5 Latte is connected:

- Connect Scarlett Solo Line Output 1 / Left to the left KRK with a balanced TRS cable.
- Connect Scarlett Solo Line Output 2 / Right to the right KRK with a matching balanced TRS cable.
- Set both speaker input-level controls to the same position.
- Press Stream Deck `KRK Stereo` to preserve left/right stereo on the local monitor path.
- `KRK Mono` remains available for the original one-speaker configuration.
- The microphone remains a centered mono source; this change affects only speaker monitoring.
- Keep the KRKs off or turned down while an open microphone is feeding Zoom to prevent feedback.

If Loopback alone cannot safely provide this output behavior, use the least disruptive macOS-compatible method and document it.

## Zoom Modes

### Voice-Only Zoom

- Zoom Microphone: Scarlett Solo microphone directly
- Zoom Speaker: `LC Zoom Return`, monitored through Scarlett Solo/Shure SRH440A headphones
- KRK: off or muted while the microphone is active

### Voice + Program Audio Zoom

- Zoom Microphone: `LC Service Send`
- Zoom Speaker: `LC Zoom Return`, monitored through Scarlett Solo/Shure SRH440A headphones
- Do not route Zoom speaker output into `LC Service Send`
- Use Zoom original sound/music settings only when appropriate for the service

## OBS

- Update the existing OBS profile when possible.
- Microphone source: Scarlett Solo directly or approved Loopback record mix.
- Do not capture the microphone through two paths.
- Disable duplicate desktop-audio capture if Loopback already supplies program audio.
- Remove or disable unused Elgato sources.
- Use 48 kHz across macOS, Scarlett, Loopback, OBS, Zoom, and Reaper where possible.
- Make a short test recording before trusting the setup.

## Reaper

- Use Reaper as the backup recording option.
- Record the microphone on a dedicated mono track.
- Record program/Zoom audio on separate tracks when practical.
- Use Scarlett Solo or the approved Loopback device as input.
- Use Scarlett/headphones as monitoring output.
- Avoid software monitoring if Scarlett direct monitoring is already enabled.
- Save an updated reusable project template.

## Monitoring Rules

While recording or using Zoom:

- Headphones on
- KRK off, muted, or turned down
- No Zoom return through the KRK
- Use either direct monitoring or software monitoring, not both

While editing or playing recordings:

- Microphone may be muted
- KRK may be enabled
- Use the mono KRK monitoring route
- Keep the original recording format unchanged

## Validation Checklist

- [x] macOS recognizes Scarlett Solo 4th Gen
- [ ] SM7dB produces a clean signal
- [ ] 48V powers the SM7dB built-in preamp
- [ ] Quiet speech records at a healthy level
- [ ] Loud preaching does not clip
- [ ] Headphones receive Mac and Zoom audio
- [ ] Direct monitoring has no audible delay
- [ ] There is no doubled microphone sound
- [ ] One KRK receives a complete mono playback signal
- [ ] Stereo recordings remain stereo
- [x] `LC Service Send` uses Scarlett Solo instead of missing Scarlett 4i4
- [x] `LC Zoom Return` monitors to Scarlett Solo outputs/headphones
- [ ] Zoom participants do not hear themselves echoed back
- [ ] VLC music can be sent to Zoom when requested
- [ ] OBS records microphone and program audio once, not twice
- [ ] Reaper backup recording works
- [ ] Elgato sources are removed or disabled
- [ ] iRig Stream sources are removed or disabled
- [ ] Existing settings have a backup
- [ ] Final routing and operating instructions are documented

## Do Not Do

- Do not rebuild the existing working setup unnecessarily.
- Do not create an audio loop between Zoom output and Zoom microphone input.
- Do not send speaker audio into the live SM7dB.
- Do not route a powered KRK through the Fosi amplifier.
- Do not permanently convert recordings to mono.
- Do not require a Cloudlifter.
- Do not use Elgato video or audio capture.
- Do not use iRig Stream.
- Do not create a mobile backup path.
- Do not make undocumented changes.
- Stop and report before making a destructive or irreversible change.
