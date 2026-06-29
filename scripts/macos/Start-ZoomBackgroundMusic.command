#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
REPO_ROOT="$(cd "${SCRIPT_DIR}/../.." && pwd)"
MUSIC_FILE="${REPO_ROOT}/assets/zoom/background/Sound_Background_Music.mp3"
VOLUME="${ZOOM_MUSIC_VOLUME:-20}"
PID_FILE="/tmp/lc-zoom-background-music.pid"

if [ ! -f "$MUSIC_FILE" ]; then
  echo "Zoom background music asset not found:"
  echo "$MUSIC_FILE"
  exit 1
fi

FFMPEG="$(command -v ffmpeg || true)"
if [ -z "$FFMPEG" ] && [ -x /opt/homebrew/bin/ffmpeg ]; then
  FFMPEG="/opt/homebrew/bin/ffmpeg"
fi
if [ -z "$FFMPEG" ]; then
  echo "ffmpeg was not found. Install ffmpeg or use VLC manually."
  exit 1
fi

if [ -f "$PID_FILE" ]; then
  OLD_PID="$(cat "$PID_FILE" 2>/dev/null || true)"
  if [ -n "${OLD_PID:-}" ] && kill -0 "$OLD_PID" >/dev/null 2>&1; then
    kill "$OLD_PID" >/dev/null 2>&1 || true
    sleep 1
  fi
fi

DEVICE_LIST="$("$FFMPEG" -hide_banner -f lavfi -i anullsrc=r=48000:cl=stereo -t 0.1 -f audiotoolbox -list_devices true - 2>&1 >/dev/null || true)"
DEVICE_INDEX="$(printf '%s\n' "$DEVICE_LIST" | sed -n 's/.*\[\([0-9][0-9]*\)\][[:space:]]*LC Service Send,.*/\1/p' | tail -1)"
if [ -z "$DEVICE_INDEX" ]; then
  echo "Could not find LC Service Send as a CoreAudio output device."
  echo "$DEVICE_LIST"
  exit 1
fi

VOLUME_FACTOR="$(awk "BEGIN { printf \"%.3f\", ${VOLUME} / 100 }")"

echo "$$" > "$PID_FILE"

echo "Started Zoom background music directly into LC Service Send:"
echo "$MUSIC_FILE"
echo "Requested music level: ${VOLUME}%"
echo "CoreAudio output index: ${DEVICE_INDEX}"
echo "PID file: ${PID_FILE}"
echo
echo "Leave this window open while background music should continue."

exec "$FFMPEG" \
  -hide_banner \
  -loglevel error \
  -stream_loop -1 \
  -re \
  -i "$MUSIC_FILE" \
  -filter:a "volume=${VOLUME_FACTOR}" \
  -f audiotoolbox \
  -audio_device_index "$DEVICE_INDEX" \
  -
