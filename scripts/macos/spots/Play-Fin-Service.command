#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
FIN_SERVICE_FILE="${FIN_SERVICE_FILE:-${HOME}/Documents/Music/sports/V3/Fin Service/Monday_Fin_Service.mp3}"
BACKGROUND_FILE="${SPOTS_BACKGROUND_FILE:-${HOME}/Documents/Music/worship sounds.mp3}"
STATE_DIR="${HOME}/Library/Application Support/Le Cri Du Soir/spots"
PID_FILE="${STATE_DIR}/fin-service.pid"
BACKGROUND_PID_FILE="${STATE_DIR}/background.pid"
CONTROLLER_PID_FILE="${STATE_DIR}/controller.pid"
STATUS_FILE="${STATE_DIR}/status"
VOLUME="${FIN_SERVICE_VOLUME:-100}"
BACKGROUND_VOLUME="${SPOTS_BACKGROUND_VOLUME:-20}"
STARTUP_DELAY="${SPOTS_STARTUP_DELAY_SECONDS:-2}"

for AUDIO_FILE in "$FIN_SERVICE_FILE" "$BACKGROUND_FILE"; do
  if [ ! -f "$AUDIO_FILE" ]; then
    echo "Required audio file not found: $AUDIO_FILE" >&2
    exit 4
  fi
done

FFMPEG="${SPOTS_FFMPEG:-$(command -v ffmpeg || true)}"
if [ -z "$FFMPEG" ] && [ -x /opt/homebrew/bin/ffmpeg ]; then
  FFMPEG="/opt/homebrew/bin/ffmpeg"
fi
if [ -z "$FFMPEG" ] || [ ! -x "$FFMPEG" ]; then
  echo "ffmpeg was not found. Expected /opt/homebrew/bin/ffmpeg." >&2
  exit 5
fi

"${SCRIPT_DIR}/Stop-Spots.command" >/dev/null 2>&1 || true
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
BACKGROUND_FACTOR="$(awk "BEGIN { printf \"%.3f\", ${BACKGROUND_VOLUME} / 100 }")"
BACKGROUND_PIDS=()
FINAL_PIDS=()

cleanup() {
  trap - EXIT INT TERM
  local pid
  for pid in "${FINAL_PIDS[@]:-}" "${BACKGROUND_PIDS[@]:-}"; do
    if [ -n "$pid" ] && kill -0 "$pid" >/dev/null 2>&1; then
      kill "$pid" >/dev/null 2>&1 || true
    fi
  done
  rm -f "$PID_FILE" "$BACKGROUND_PID_FILE" "$CONTROLLER_PID_FILE" "$STATUS_FILE"
}
trap cleanup EXIT INT TERM

printf '%s\n' "$$" > "$CONTROLLER_PID_FILE"

"$FFMPEG" -hide_banner -loglevel error -stream_loop -1 -re -i "$BACKGROUND_FILE" \
  -filter:a "volume=${BACKGROUND_FACTOR}" \
  -f audiotoolbox -audio_device_index "$SERVICE_INDEX" - \
  >"${STATE_DIR}/fin-background-service.log" 2>&1 &
BACKGROUND_PIDS+=("$!")

if [ "$MONITOR_MODE" != "off" ] && [ "$MONITOR_MODE" != "krk-stereo" ] && [ -n "$MONITOR_INDEX" ]; then
  BACKGROUND_MONITOR_FILTER="volume=${BACKGROUND_FACTOR}"
  if [ "$MONITOR_MODE" = "krk" ]; then
    BACKGROUND_MONITOR_FILTER="volume=${BACKGROUND_FACTOR},pan=stereo|c0=0.5*c0+0.5*c1|c1=0*c1"
  fi
  "$FFMPEG" -hide_banner -loglevel error -stream_loop -1 -re -i "$BACKGROUND_FILE" \
    -filter:a "$BACKGROUND_MONITOR_FILTER" \
    -f audiotoolbox -audio_device_index "$MONITOR_INDEX" - \
    >"${STATE_DIR}/fin-background-monitor.log" 2>&1 &
  BACKGROUND_PIDS+=("$!")
fi
printf '%s\n' "${BACKGROUND_PIDS[@]}" > "$BACKGROUND_PID_FILE"
printf 'fin-background|%s\n' "$BACKGROUND_FILE" > "$STATUS_FILE"
sleep "$STARTUP_DELAY"

"$FFMPEG" -hide_banner -loglevel error -re -i "$FIN_SERVICE_FILE" \
  -filter:a "volume=${VOLUME_FACTOR}" \
  -f audiotoolbox -audio_device_index "$SERVICE_INDEX" - \
  >"${STATE_DIR}/fin-service-service.log" 2>&1 &
FINAL_PIDS+=("$!")

if [ "$MONITOR_MODE" != "off" ] && [ "$MONITOR_MODE" != "krk-stereo" ] && [ -n "$MONITOR_INDEX" ]; then
  MONITOR_FILTER="volume=${VOLUME_FACTOR}"
  if [ "$MONITOR_MODE" = "krk" ]; then
    MONITOR_FILTER="volume=${VOLUME_FACTOR},pan=stereo|c0=0.5*c0+0.5*c1|c1=0*c1"
  fi
  "$FFMPEG" -hide_banner -loglevel error -re -i "$FIN_SERVICE_FILE" \
    -filter:a "$MONITOR_FILTER" \
    -f audiotoolbox -audio_device_index "$MONITOR_INDEX" - \
    >"${STATE_DIR}/fin-service-monitor.log" 2>&1 &
  FINAL_PIDS+=("$!")
fi

printf '%s\n' "${FINAL_PIDS[@]}" > "$PID_FILE"
printf 'fin-service|%s\n' "$FIN_SERVICE_FILE" > "$STATUS_FILE"
for pid in "${FINAL_PIDS[@]}"; do
  wait "$pid" || true
done
FINAL_PIDS=()
rm -f "$PID_FILE"
printf 'fin-background|%s\n' "$BACKGROUND_FILE" > "$STATUS_FILE"

# Keep worship playing after the closing message until Spots Off is pressed.
while :; do
  sleep 3600
done
