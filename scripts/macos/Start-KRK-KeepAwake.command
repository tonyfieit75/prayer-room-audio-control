#!/usr/bin/env bash
set -euo pipefail

PID_FILE="/tmp/lc-krk-keepawake.pid"
LOG_FILE="/tmp/lc-krk-keepawake.log"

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

DEVICE_LIST="$("$FFMPEG" -hide_banner -f lavfi -i anullsrc=r=48000:cl=stereo -t 0.1 -f audiotoolbox -list_devices true - 2>&1 >/dev/null || true)"
SCARLETT_INDEX="$(printf '%s\n' "$DEVICE_LIST" | sed -n 's/.*\[\([0-9][0-9]*\)\][[:space:]]*Scarlett Solo 4th Gen,.*/\1/p' | tail -1)"

if [ -z "$SCARLETT_INDEX" ]; then
  echo "Scarlett Solo 4th Gen output was not found; KRK keep-awake was not started."
  echo "$DEVICE_LIST"
  exit 1
fi

nohup "$FFMPEG" \
  -hide_banner \
  -loglevel error \
  -re \
  -f lavfi \
  -i "sine=frequency=35:sample_rate=48000" \
  -filter:a "volume=0.003,pan=stereo|c0=c0|c1=0*c0" \
  -f audiotoolbox \
  -audio_device_index "$SCARLETT_INDEX" \
  - \
  >"$LOG_FILE" 2>&1 &

PID="$!"
printf '%s\n' "$PID" > "$PID_FILE"

echo "KRK keep-awake started on Scarlett Solo output index ${SCARLETT_INDEX}."
echo "PID file: ${PID_FILE}"
echo "Log file: ${LOG_FILE}"
