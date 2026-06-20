#!/usr/bin/env bash
set -euo pipefail

MUSIC_DIR="${HOME}/Music/Le Cri Du Soir/Background"

if [ ! -d "$MUSIC_DIR" ]; then
  mkdir -p "$MUSIC_DIR"
fi

tracks=()
while IFS= read -r track; do
  tracks+=("$track")
done < <(find "$MUSIC_DIR" -maxdepth 1 -type f \( -iname '*.mp3' -o -iname '*.wav' -o -iname '*.m4a' -o -iname '*.aac' \) | sort)

if [ "${#tracks[@]}" -eq 0 ]; then
  echo "No background music found in:"
  echo "$MUSIC_DIR"
  echo
  echo "Add MP3/WAV/M4A files there, then run this again."
  exit 1
fi

open -a VLC "${tracks[@]}" || true

echo "Started background music file:"
printf '%s\n' "${tracks[@]}"
echo
echo "VLC is the only player used for background music."
echo "Loopback captures VLC into LC Service Send for Zoom."
echo "Use Stop-BackgroundMusic.command to stop playback."
