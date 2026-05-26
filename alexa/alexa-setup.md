# Alexa Setup

## Best Recommendation

Use Alexa only to start the prepared Windows automation, not to control live audio routing during the meeting.

Best simple path:

```text
Alexa routine
  -> TRIGGERcmd Smart Home command
  -> Start-PrayerRoom.bat
  -> Voicemeeter + OBS + WhatsApp open
```

Best advanced path:

```text
Alexa routine
  -> Home Assistant scene/script
  -> lights + room power + Windows command trigger
  -> Start-PrayerRoom.bat
```

## Why TRIGGERcmd First

TRIGGERcmd is currently the simplest route for "Alexa, start prayer room" to run a command on a Windows PC. Their documentation describes it as a cloud service that can run commands on Windows, Mac, and Linux and supports Alexa.

Use this if your first goal is just:

- open Voicemeeter
- open OBS
- open WhatsApp
- prepare the room

## TRIGGERcmd Setup

1. Install TRIGGERcmd on the Windows computer.
2. Sign in to TRIGGERcmd.
3. Add a command that runs:

```text
C:\Users\4J5518897\Documents\New project\prayer-room-audio-control\Start-PrayerRoom.bat
```

4. Name the command:

```text
Start Prayer Room
```

5. Enable the TRIGGERcmd Smart Home Alexa skill.
6. Ask Alexa to discover devices.
7. Create an Alexa routine:

```text
When: "Alexa, start prayer room"
Action: Smart Home -> Start Prayer Room -> Power On
```

This workspace is already configured for your Microsoft Store WhatsApp app:

```text
5319275A.WhatsAppDesktop_cv1g1gvanyjgm!App
```

## Recommended Alexa Commands

Use only a few commands at first:

| Alexa Phrase | Action |
| --- | --- |
| Start prayer room | Runs `Start-PrayerRoom.bat` |
| Stop prayer room | Runs `Stop-PrayerRoom.bat` |

Do not use Alexa for live mute/unmute until the basic system has been tested several times. Manual mute buttons in Voicemeeter or a Stream Deck are safer for live audio.

## Virtual Moderator Commands

For Le Cri Du Soir, Alexa can also act as a simple virtual moderator by triggering local scripts that play spoken announcements into the WhatsApp call.

Recommended phrases:

```text
Alexa, begin worship
Alexa, begin meditation
Alexa, begin group prayer
Alexa, end group prayer
Alexa, closing prayer
```

These commands should not attempt to control WhatsApp directly. They should trigger Windows scripts that play clear instructions through Voicemeeter so members hear them inside the call.

See `virtual-moderator-testing-plan.md` for the testing plan.

## Home Assistant Upgrade

Use Home Assistant if you want one phrase to also control:

- prayer room lights
- amplifier smart plug
- PC wake/sleep
- room status announcements
- scheduled preparation before service

Recommended routine:

```text
Alexa: "start prayer room"
  -> Home Assistant scene: Prayer Room Start
  -> turn on lights
  -> turn on amplifier smart plug
  -> trigger Windows command
```

## Important Safety Note

Alexa should not automatically start the WhatsApp call. Let a person confirm routing and volume before the call connects.
