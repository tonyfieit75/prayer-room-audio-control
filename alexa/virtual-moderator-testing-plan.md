# Alexa Virtual Moderator Testing Plan

This plan documents how Alexa should support Le Cri Du Soir without trying to directly control WhatsApp participants.

## Core Idea

Alexa does not control WhatsApp members directly. Alexa controls the local Windows audio computer.

Recommended flow:

```text
Alexa voice command
  -> Alexa Routine
  -> TRIGGERcmd command
  -> Windows .bat / PowerShell script
  -> Voicemeeter + OBS + announcement audio
  -> WhatsApp callers hear the instruction
```

This makes Alexa act like a simple virtual moderator.

## What Alexa Can Do

- Start the Le Cri Du Soir audio workspace.
- Open Voicemeeter, OBS, and WhatsApp.
- Play spoken instructions into the WhatsApp call.
- Start timed sections, such as group prayer.
- Play reminders to mute again.
- Optionally control room lights or amplifier power through smart devices.

## What Alexa Cannot Reliably Do

- Mute individual WhatsApp members.
- Pick who speaks inside WhatsApp.
- Start or answer a WhatsApp call safely.
- Fix feedback automatically without a local emergency mute plan.
- Mix multiple remote singers into a synchronized choir.

## Recommended Voice Commands

| Alexa Phrase | Local Script | Purpose |
| --- | --- | --- |
| Alexa, start Le Cri Du Soir | `Start-PrayerRoom.bat` | Opens the audio workspace |
| Alexa, begin worship | `Begin-Worship.bat` | Announces worship rules |
| Alexa, begin meditation | `Begin-Meditation.bat` | Announces one-reader mode |
| Alexa, begin group prayer | `Begin-GroupPrayer.bat` | Allows group prayer for a timed block |
| Alexa, end group prayer | `End-GroupPrayer.bat` | Reminds everyone to mute again |
| Alexa, closing prayer | `Begin-ClosingPrayer.bat` | Announces closing section |
| Alexa, stop Le Cri Du Soir | `Stop-PrayerRoom.bat` | Ends the session helpers |

## Suggested Announcement Text

### Begin Worship

```text
Please mute your microphone. Worship will be led by one singer. You may sing along at home while muted.
```

### Begin Meditation

```text
Please stay muted during the meditation. One person will read and share. You may say Amen briefly when invited.
```

### Begin Group Prayer

```text
We will now pray together for two minutes. You may unmute and pray together.
```

### End Group Prayer

```text
Please mute again. We will continue with the service.
```

### Closing Prayer

```text
We are entering the closing prayer. Please stay muted unless you are called to pray.
```

## Audio Routing For Announcements

The announcement audio should be played by the Windows computer and routed through Voicemeeter.

Recommended route:

```text
Windows announcement audio
  -> Voicemeeter virtual input
  -> B2 WhatsApp send
  -> B1 OBS recording
  -> optional A1 room speakers
```

Do not rely on the physical Alexa speaker being picked up by the SM58. That is less clear and increases feedback risk.

## Testing Sequence

1. Start Voicemeeter and OBS.
2. Confirm OBS is using the `Prayer Room` profile and scene collection.
3. Start a WhatsApp test call with one remote participant.
4. Play a test announcement from the Windows computer.
5. Confirm the remote participant hears the announcement clearly.
6. Confirm OBS records the announcement.
7. Confirm there is no echo of the remote participant back into the call.
8. Test each Alexa phrase through TRIGGERcmd.
9. Keep the Fosi amplifier low during first tests.

## Next Implementation Step

On the real audio computer, create these scripts:

```text
Begin-Worship.bat
Begin-Meditation.bat
Begin-GroupPrayer.bat
End-GroupPrayer.bat
Begin-ClosingPrayer.bat
```

Each script should call a shared PowerShell helper that plays either:

- a generated text-to-speech announcement, or
- a pre-recorded MP3/WAV announcement.

For the first test, generated Windows text-to-speech is enough.

## Discipline Rules For Le Cri Du Soir

### Worship

- One lead singer only.
- Everyone else muted.
- Members may sing along at home while muted.

### Meditation / Lecture

- One person reads or teaches.
- Everyone else muted.
- Amen responses should be brief and invited.

### Prayer

- One assigned prayer leader at a time.
- Group prayer is allowed during timed blocks.
- After group prayer, everyone mutes again.

### Emergency Rule

If feedback starts:

1. Turn down the Fosi amplifier.
2. Mute the SM58 in Voicemeeter.
3. Confirm WhatsApp audio is not routed to B2.
4. Resume with one remote test participant.

