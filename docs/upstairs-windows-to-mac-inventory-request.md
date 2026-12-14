# Upstairs Windows-to-Mac Migration Inventory Request

Give everything below this line to Codex on the working upstairs Windows computer.

---

We are preparing to migrate the working Le Cri Du Soir upstairs sanctuary system from this Windows PC to a new MacBook Neo 13-inch with A18 Pro, 8GB memory, and 512GB SSD.

Do not change, restart, uninstall, update, stop, test, or reconfigure any working service component. Do not play audio, start calls, start recordings, or interrupt the existing system. This is a read-only inventory and backup task.

The Windows system currently uses a wireless Shure SM58 and receiver, Focusrite Scarlett audio interface, Voicemeeter Potato/Banana, an amplifier, installed ceiling speakers, OBS, Zoom, REAPER, Stream Deck, background music, announcement spots, presenter graphics, and service automation.

Please inspect the complete system and prepare a migration package and detailed report for Codex on the new Mac.

## 1. Hardware inventory

Document:

- Windows computer model and specifications
- Windows version
- Exact Focusrite Scarlett model and generation
- Scarlett driver and Focusrite Control versions
- Scarlett input used by the wireless microphone receiver
- Scarlett outputs used by the amplifier
- Exact wireless SM58 receiver model, if detectable or documented
- Exact amplifier model, if documented
- Ceiling-speaker model, number of speakers, and wiring arrangement
- Stream Deck model
- Connected displays
- Ethernet, Wi-Fi, USB hubs, adapters, and external drives
- Sample rate and buffer size
- Every active Windows audio input and output device

Clearly label information that cannot be confirmed automatically.

## 2. Audio-routing inventory

Document the complete Voicemeeter Potato/Banana configuration:

- Exact Voicemeeter edition and version
- Hardware inputs and their assigned devices
- Virtual inputs
- A1, A2, A3, A4, and A5 hardware outputs
- B1, B2, and B3 virtual outputs
- Every enabled and disabled route
- Strip names
- Gain, pan, mono, mute, EQ, gate, compressor, and limiter settings
- Windows default playback device
- Windows default recording device
- Windows default communications playback and recording devices
- How the wireless SM58 reaches Zoom, OBS, REAPER, and the room
- How background music and announcement spots reach Zoom, OBS, REAPER, and the room
- How Zoom participant audio reaches the room and recordings
- The route that prevents Zoom participants from being returned to Zoom
- Whether microphone monitoring through the ceiling speakers is disabled
- Any VB-Audio Cable A/B or other virtual cable assignments

Export or safely copy the current Voicemeeter configuration files and presets. Take clear screenshots of all important Voicemeeter panels and routing buttons without changing anything.

## 3. Zoom configuration

Document:

- Zoom version
- Microphone device
- Speaker device
- Camera device
- Original Sound settings
- High-fidelity music mode
- Echo cancellation
- Stereo audio setting
- Automatic microphone-volume setting
- Join-with-video setting
- Preview-before-joining setting
- Meeting auto-start method
- How the host joins automatically
- Meeting-ending automation
- Any Zoom-related scripts or Stream Deck buttons

Do not include meeting passwords, account passwords, tokens, or private credentials. Redact secrets.

## 4. OBS configuration

Document and export:

- OBS version
- Scene collection
- Active profile
- Canvas and output resolutions
- Frame rate
- Recording format and encoder
- Recording folder
- Every scene and source
- Audio devices
- Audio monitoring settings
- Audio filters and their exact values
- Track assignments
- Presenter images
- Countdown source
- Virtual Camera configuration
- Streaming configuration, excluding stream keys and credentials
- OBS WebSocket configuration, excluding passwords

Export the OBS scene collection and profile without modifying the active configuration.

## 5. REAPER configuration

Document and safely copy:

- REAPER version
- Audio-system and device settings
- Sample rate and buffer
- Recording project path
- Recording destination
- Track names
- Track inputs
- Monitoring status
- Effects and exact settings
- Recording format
- Existing backup-recording project
- Start and stop automation
- Stream Deck integration

Do not begin recording or enable monitoring.

## 6. Stream Deck inventory

Export the complete Stream Deck profile and document:

- Every page and folder
- Every button name
- Button icon
- Button action
- Script, program, shortcut, or hotkey used
- Exact target path and arguments
- Start/stop recording controls
- Start/stop streaming controls
- Start/stop Virtual Camera controls
- Music and daily spot controls
- Spots Off
- Service startup and shutdown controls
- Zoom controls
- Emergency or recovery controls

Copy all custom icons and referenced scripts into the migration package. Do not press or test the buttons.

## 7. Automation and scheduled operations

Document:

- Windows Task Scheduler tasks
- Startup-folder items
- Services
- Login/startup scripts
- Scheduled weekday restrictions
- 7:00 PM service startup
- Zoom host startup
- Background-music startup
- Countdown startup
- 8:00 PM music stop
- Start-service announcement
- OBS/REAPER recording automation
- End Zoom for all participants
- Any shutdown or recovery automation
- Synergy configuration, if used

For every automation, record its schedule, trigger, action, working directory, account context, and whether it requires a logged-in user.

## 8. Media and assets

Create an inventory of:

- Background worship music
- Monday through Friday spots
- IEP spot
- Start-service audio
- End-service audio
- Countdown assets
- Presenter graphics
- Conference graphics
- Logos
- OBS browser pages
- Audio files used by Stream Deck
- Normal weekday spot backups
- Fonts required by graphics or browser pages

For each item, include:

- Exact Windows path
- Filename
- File extension
- File size
- Duration for audio/video
- Last-modified date
- Where it is used
- Whether another script contains a hard-coded path to it

Do not copy unnecessary recordings or expose private participant data.

## 9. Scripts and repositories

Locate:

- The Le Cri Du Soir Git repository
- Current branch
- Remote URL
- Latest commit
- Uncommitted changes
- All service scripts
- Configuration files
- Documentation
- Stream Deck helper applications
- OBS automation
- Zoom automation
- Audio playback scripts
- Recovery scripts

Do not overwrite or discard uncommitted work. Do not push changes unless explicitly authorized.

## 10. Migration output

Create:

- `docs/upstairs-windows-migration-inventory.md`
- `docs/upstairs-windows-audio-routing.md`
- `docs/upstairs-windows-stream-deck-map.md`
- `docs/upstairs-mac-migration-requirements.md`

Create a folder named:

`migration/upstairs-windows-source/`

Place safe copies or exports of the relevant configuration files, scripts, Stream Deck profile, OBS exports, REAPER project, icons, and non-secret documentation there.

Do not include:

- Passwords
- Meeting passcodes
- License keys
- Stream keys
- Authentication cookies
- API tokens
- Personal participant information

Create a manifest containing each collected file's original Windows path and its location inside the migration folder.

At the end, report:

- What was successfully collected
- What could not be collected
- Items that require manual confirmation
- Windows-only components needing Mac replacements
- Hard-coded Windows paths that must be converted
- Risks that could cause audio loss, echo, feedback, or service interruption
- Recommended Mac equivalents for each Windows component
- The full path to the completed migration folder

Do not perform the Mac migration yet. Do not change the working Windows system. Stop after producing the inventory and migration package.

When the package is complete, commit only these migration documents and collected non-secret configuration files to the existing GitHub repository on a clearly named branch such as `upstairs-windows-migration-inventory`, then push that branch. Do not include unrelated working-tree changes. Report the repository URL, branch name, commit ID, and GitHub paths so Codex on the Mac can retrieve the results.
