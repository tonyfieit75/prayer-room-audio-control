#!/usr/bin/env bash
set -euo pipefail

START_SERVICE_FILE="${START_SERVICE_FILE:-${HOME}/Documents/Music/sports/V3/startServiceAudio.mp3}"
STATE_DIR="${HOME}/Library/Application Support/Le Cri Du Soir/spots"
PID_FILE="${STATE_DIR}/start-service.pid"
STATUS_FILE="${STATE_DIR}/status"
VOLUME="${START_SERVICE_VOLUME:-100}"

if [ ! -f "$START_SERVICE_FILE" ]; then
  echo "Start-service audio file not found: $START_SERVICE_FILE" >&2
  exit 4
fi

FFMPEG="${SPOTS_FFMPEG:-$(command -v ffmpeg || true)}"
if [ -z "$FFMPEG" ] && [ -x /opt/homebrew/bin/ffmpeg ]; then
  FFMPEG="/opt/homebrew/bin/ffmpeg"
fi
if [ -z "$FFMPEG" ] || [ ! -x "$FFMPEG" ]; then
  echo "ffmpeg was not found. Expected /opt/homebrew/bin/ffmpeg." >&2
  exit 5
fi

mkdir -p "$STATE_DIR"
MONITOR_MODE="${SPOTS_MONITOR_MODE:-}"
if [ -z "$MONITOR_MODE" ]; then
  MONITOR_MODE_FILE="${HOME}/Library/Application Support/Le Cri Du Soir/monitor-mode"
  MONITOR_MODE="headphones"
  if [ -f "$MONITOR_MODE_FILE" ]; then
    MONITOR_MODE="$(tr -d '[:space:]' < "$MONITOR_MODE_FILE" 2>/dev/null || echo headphones)"
  fi
fi
case "$MONITOR_MODE" in
  headphones|krk|krk-stereo|off) ;;
  *) MONITOR_MODE="headphones" ;;
esac

DEVICE_LIST="$($FFMPEG -hide_banner -f lavfi -i anullsrc=r=48000:cl=stereo -t 0.1 -f audiotoolbox -list_devices true - 2>&1 || true)"
find_device_index() {
  printf '%s\n' "$DEVICE_LIST" | sed -n "s/.*\\[\\([0-9][0-9]*\\)\\][[:space:]]*$1,.*/\\1/p" | tail -1
}

SERVICE_INDEX="$(find_device_index "LC Service Send")"
MONITOR_INDEX="$(find_device_index "Scarlett Solo 4th Gen")"
if [ -z "$SERVICE_INDEX" ]; then
  echo "Could not find the Loopback output device 'LC Service Send'." >&2
  exit 6
fi

VOLUME_FACTOR="$(awk "BEGIN { printf \"%.3f\", ${VOLUME} / 100 }")"
PLAYER_PIDS=()
cleanup() {
  trap - EXIT INT TERM
  local pid
  for pid in "${PLAYER_PIDS[@]:-}"; do
    if [ -n "$pid" ] && kill -0 "$pid" >/dev/null 2>&1; then
      kill "$pid" >/dev/null 2>&1 || true
    fi
  done
  rm -f "$PID_FILE"
}
trap cleanup EXIT INT TERM

"$FFMPEG" -hide_banner -loglevel error -re -i "$START_SERVICE_FILE" \
  -filter:a "volume=${VOLUME_FACTOR}" \
  -f audiotoolbox -audio_device_index "$SERVICE_INDEX" - \
  >"${STATE_DIR}/start-service-service.log" 2>&1 &
PLAYER_PIDS+=("$!")

if [ "$MONITOR_MODE" != "off" ] && [ "$MONITOR_MODE" != "krk-stereo" ] && [ -n "$MONITOR_INDEX" ]; then
  MONITOR_FILTER="volume=${VOLUME_FACTOR}"
  if [ "$MONITOR_MODE" = "krk" ]; then
    MONITOR_FILTER="volume=${VOLUME_FACTOR},pan=stereo|c0=0.5*c0+0.5*c1|c1=0*c1"
  fi
  "$FFMPEG" -hide_banner -loglevel error -re -i "$START_SERVICE_FILE" \
    -filter:a "$MONITOR_FILTER" \
    -f audiotoolbox -audio_device_index "$MONITOR_INDEX" - \
    >"${STATE_DIR}/start-service-monitor.log" 2>&1 &
  PLAYER_PIDS+=("$!")
fi

printf '%s\n' "${PLAYER_PIDS[@]}" > "$PID_FILE"
printf 'start-service|%s\n' "$START_SERVICE_FILE" > "$STATUS_FILE"
for pid in "${PLAYER_PIDS[@]}"; do
  wait "$pid" || true
done
PLAYER_PIDS=()
rm -f "$PID_FILE" "$STATUS_FILE"
