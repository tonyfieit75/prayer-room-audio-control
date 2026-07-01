#!/usr/bin/env bash
set -euo pipefail

PID_FILE="/tmp/lc-krk-keepawake.pid"
LOG_FILE="/tmp/lc-krk-keepawake.log"
MUSIC_PID_FILE="/tmp/lc-zoom-background-music.pid"
WAV_FILE="/tmp/lc-krk-keepawake.wav"

FFMPEG="$(command -v ffmpeg || true)"
if [ -z "$FFMPEG" ] && [ -x /opt/homebrew/bin/ffmpeg ]; then
  FFMPEG="/opt/homebrew/bin/ffmpeg"
fi
if [ -z "$FFMPEG" ]; then
  echo "ffmpeg was not found; KRK keep-awake was not started."
  exit 1
fi

if [ -f "$PID_FILE" ]; then
  for OLD_PID in $(cat "$PID_FILE" 2>/dev/null || true); do
    if [ -n "${OLD_PID:-}" ] && kill -0 "$OLD_PID" >/dev/null 2>&1; then
      kill "$OLD_PID" >/dev/null 2>&1 || true
    fi
  done
  rm -f "$PID_FILE"
fi

if [ -f "$MUSIC_PID_FILE" ]; then
  for MUSIC_PID in $(cat "$MUSIC_PID_FILE" 2>/dev/null || true); do
    if [ -n "${MUSIC_PID:-}" ] && kill -0 "$MUSIC_PID" >/dev/null 2>&1; then
      echo "KRK keep-awake not started because service music is already active."
      exit 0
    fi
  done
fi

if ! system_profiler SPAudioDataType 2>/dev/null | awk '
  /Scarlett Solo 4th Gen:/ { in_scarlett = 1 }
  in_scarlett && /Default Output Device: Yes/ { ok = 1 }
  in_scarlett && /^[^[:space:]].*:$/ && !/Scarlett Solo 4th Gen:/ { in_scarlett = 0 }
  END { exit ok ? 0 : 1 }
'; then
  echo "Warning: Scarlett Solo 4th Gen is not the current macOS default output."
  echo "KRK keep-awake uses macOS default output, so set Sound Output to Scarlett Solo for this to help."
fi

if [ ! -f "$WAV_FILE" ]; then
  "$FFMPEG" \
    -hide_banner \
    -loglevel error \
    -y \
    -f lavfi \
    -i "sine=frequency=35:sample_rate=48000" \
    -t 2 \
    -filter:a "volume=0.003" \
    -ac 1 \
    "$WAV_FILE"
fi

nohup bash -c 'while true; do /usr/bin/afplay "$1" || exit 1; done' _ "$WAV_FILE" >"$LOG_FILE" 2>&1 &

PID="$!"
printf '%s\n' "$PID" > "$PID_FILE"

echo "KRK keep-awake started through the macOS default output."
echo "PID file: ${PID_FILE}"
echo "Log file: ${LOG_FILE}"
