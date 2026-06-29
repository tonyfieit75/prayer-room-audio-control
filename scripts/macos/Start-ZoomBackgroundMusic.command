#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
REPO_ROOT="$(cd "${SCRIPT_DIR}/../.." && pwd)"
MUSIC_FILE="${REPO_ROOT}/assets/zoom/background/Sound_Background_Music.mp3"
VOLUME="${ZOOM_MUSIC_VOLUME:-25}"

if [ ! -f "$MUSIC_FILE" ]; then
  echo "Zoom background music asset not found:"
  echo "$MUSIC_FILE"
  exit 1
fi

osascript -e 'tell application "VLC" to quit' >/dev/null 2>&1 || true
sleep 1
open -a VLC "$MUSIC_FILE" >/dev/null 2>&1 || true
sleep 2

osascript <<APPLESCRIPT >/dev/null 2>&1 || true
tell application "VLC"
  set audio volume to ${VOLUME}
end tell
APPLESCRIPT

echo "Started Zoom background music:"
echo "$MUSIC_FILE"
echo "Requested VLC volume: ${VOLUME}%"
