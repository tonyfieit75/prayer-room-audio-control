# Weekend Meditation Program

Put the Saturday/Sunday audio files in this folder. The starter script plays files in filename order through VLC, forced to `CABLE-B Input (VB-Audio Cable B)`.

Recommended names:

- `01-opening-music.mp3`
- `02-meditation-30min.mp3`
- `03-transition-music.mp3`
- `04-prayer-close.mp3`

Use:

```powershell
Start-Weekend-Meditation.bat
```

When VLC exits, the script restores the Prayer Room Voicemeeter routing and Windows WhatsApp audio defaults.
