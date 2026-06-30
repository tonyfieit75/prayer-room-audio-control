#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
WORSHIP_FILE="${HOME}/Documents/Music/worship sounds.mp3"

if [ ! -f "$WORSHIP_FILE" ]; then
  echo "Worship audio file not found:"
  echo "$WORSHIP_FILE"
  exit 1
fi

ZOOM_MUSIC_FILE="$WORSHIP_FILE" ZOOM_MUSIC_VOLUME="${ZOOM_WORSHIP_VOLUME:-25}" "${SCRIPT_DIR}/Open-ZoomBackgroundMusic-Hidden.command"

echo "Worship audio started."
echo "$WORSHIP_FILE"
