#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
REPO_ROOT="$(cd "${SCRIPT_DIR}/../.." && pwd)"
MUSIC_FILE="${ZOOM_MUSIC_FILE:-${REPO_ROOT}/assets/zoom/background/Sound_Background_Music.mp3}"
VOLUME="${ZOOM_MUSIC_VOLUME:-20}"
PID_FILE="/tmp/lc-zoom-background-music.pid"
MONITOR_MODE_FILE="${HOME}/Library/Application Support/Le Cri Du Soir/monitor-mode"
MONITOR_MODE="headphones"
if [ -f "$MONITOR_MODE_FILE" ]; then
  MONITOR_MODE="$(tr -d '[:space:]' < "$MONITOR_MODE_FILE" 2>/dev/null || echo headphones)"
fi
case "$MONITOR_MODE" in
  headphones|krk) ;;
  *) MONITOR_MODE="headphones" ;;
esac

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

"${SCRIPT_DIR}/Stop-KRK-KeepAwake.command" >/dev/null 2>&1 || true

if [ -f "$PID_FILE" ]; then
  for OLD_PID in $(cat "$PID_FILE" 2>/dev/null || true); do
    if [ -n "${OLD_PID:-}" ] && kill -0 "$OLD_PID" >/dev/null 2>&1; then
      kill "$OLD_PID" >/dev/null 2>&1 || true
    fi
  done
  sleep 1
fi

DEVICE_LIST="$("$FFMPEG" -hide_banner -f lavfi -i anullsrc=r=48000:cl=stereo -t 0.1 -f audiotoolbox -list_devices true - 2>&1 >/dev/null || true)"

find_device_index() {
  printf '%s\n' "$DEVICE_LIST" | sed -n "s/.*\\[\\([0-9][0-9]*\\)\\][[:space:]]*$1,.*/\\1/p" | tail -1
}

SERVICE_INDEX="$(find_device_index "LC Service Send")"
PROGRAM_INDEX="$(find_device_index "LC Program Record")"
MONITOR_INDEX="$(find_device_index "Scarlett Solo 4th Gen")"

if [ -z "$SERVICE_INDEX" ]; then
  echo "Could not find LC Service Send as a CoreAudio output device."
  echo "$DEVICE_LIST"
  exit 1
fi
if [ -z "$PROGRAM_INDEX" ]; then
  echo "Could not find LC Program Record as a CoreAudio output device."
  echo "$DEVICE_LIST"
  exit 1
fi

VOLUME_FACTOR="$(awk "BEGIN { printf \"%.3f\", ${VOLUME} / 100 }")"
PROGRAM_FILTER="volume=${VOLUME_FACTOR}"
MONITOR_FILTER="${PROGRAM_FILTER}"
if [ "$MONITOR_MODE" = "krk" ]; then
  MONITOR_FILTER="volume=${VOLUME_FACTOR},pan=stereo|c0=0.5*c0+0.5*c1|c1=0*c1"
fi
PIDS=()

start_player() {
  local label="$1"
  local device_index="$2"
  local filter_chain="$3"
  local log_file="/tmp/lc-zoom-background-music-${label}.log"

  "$FFMPEG" \
    -hide_banner \
    -loglevel error \
    -stream_loop -1 \
    -re \
    -i "$MUSIC_FILE" \
    -filter:a "$filter_chain" \
    -f audiotoolbox \
    -audio_device_index "$device_index" \
    - \
    >"$log_file" 2>&1 &

  PIDS+=("$!")
}

cleanup() {
  for PID in "${PIDS[@]:-}"; do
    if kill -0 "$PID" >/dev/null 2>&1; then
      kill "$PID" >/dev/null 2>&1 || true
    fi
  done
}

trap cleanup EXIT INT TERM

start_player "service-send" "$SERVICE_INDEX" "$PROGRAM_FILTER"
start_player "program-record" "$PROGRAM_INDEX" "$PROGRAM_FILTER"

if [ -n "$MONITOR_INDEX" ]; then
  start_player "scarlett-monitor" "$MONITOR_INDEX" "$MONITOR_FILTER"
fi

printf '%s\n' "$$" "${PIDS[@]}" > "$PID_FILE"

echo "Started Zoom background music:"
echo "$MUSIC_FILE"
echo "Requested music level: ${VOLUME}%"
echo "Monitor mode: ${MONITOR_MODE}"
echo "LC Service Send output index: ${SERVICE_INDEX}"
echo "LC Program Record output index: ${PROGRAM_INDEX}"
if [ -n "$MONITOR_INDEX" ]; then
  echo "Scarlett Solo monitor output index: ${MONITOR_INDEX}"
else
  echo "Scarlett Solo monitor output not found; Zoom/OBS music still started."
fi
echo "PID file: ${PID_FILE}"
echo
echo "Leave this music session running while background music should continue."

wait
