#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
DAY="${1:-}"

case "$DAY" in
  lundi|mardi|mercredi|jeudi|vendredi|today|iep) ;;
  *)
    echo "Usage: Start-Spots.command lundi|mardi|mercredi|jeudi|vendredi|today|iep" >&2
    exit 2
    ;;
esac

MUSIC_ROOT="${HOME}/Documents/Music"
SPOTS_ROOT="${SPOTS_AUDIO_DIR:-${MUSIC_ROOT}/spots/V3}"
if [ ! -d "$SPOTS_ROOT" ] && [ -d "${MUSIC_ROOT}/sports/V3" ]; then
  # Preserve compatibility with the existing Mac folder, which is named "sports".
  SPOTS_ROOT="${MUSIC_ROOT}/sports/V3"
fi

if [ "$DAY" = "today" ]; then
  case "$(date +%u)" in
    1) DAY="lundi" ;;
    2) DAY="mardi" ;;
    3) DAY="mercredi" ;;
    4) DAY="jeudi" ;;
    5) DAY="vendredi" ;;
    *)
      echo "Spot Today is available Monday through Friday. Choose a named day or iep on weekends." >&2
      exit 3
      ;;
  esac
fi

case "$DAY" in
  lundi) SPOT_FILE="${SPOTS_ROOT}/Ali-Lundi-Louage_V3_Monday.mp3" ;;
  mardi) SPOT_FILE="${SPOTS_ROOT}/Ali-Mardi - Louange_V3_Tuesday.mp3" ;;
  mercredi)
    SPOT_FILE="${SPOTS_ROOT}/Ali_Impossible_possble_V3_Wednesday.mp3"
    if [ ! -f "$SPOT_FILE" ]; then
      SPOT_FILE="${SPOTS_ROOT}/Ali_Impossible_possble_V3_Wednesday_clean.mp3"
    fi
    ;;
  jeudi) SPOT_FILE="${SPOTS_ROOT}/Ali-Jeudi-Loaunge_v3_Thursday.mp3" ;;
  vendredi) SPOT_FILE="${SPOTS_ROOT}/Ali-Reflection_day_v3_Friday.mp3" ;;
  iep) SPOT_FILE="${SPOTS_ROOT}/Ali-impossible-possble_v3.mp3" ;;
esac

BACKGROUND_FILE="${SPOTS_BACKGROUND_FILE:-${MUSIC_ROOT}/worship sounds.mp3}"
for AUDIO_FILE in "$BACKGROUND_FILE" "$SPOT_FILE"; do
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

if [ "${SPOTS_DRY_RUN:-0}" = "1" ]; then
  echo "Selected day: $DAY"
  echo "Background: $BACKGROUND_FILE"
  echo "Spot: $SPOT_FILE"
  echo "Player: $FFMPEG"
  exit 0
fi

SPOTS_PRESERVE_LAUNCHD_JOB=1 "${SCRIPT_DIR}/Stop-Spots.command" >/dev/null 2>&1 || true

STATE_DIR="${HOME}/Library/Application Support/Le Cri Du Soir/spots"
mkdir -p "$STATE_DIR"
CONTROLLER_PID_FILE="${STATE_DIR}/controller.pid"
BACKGROUND_PID_FILE="${STATE_DIR}/background.pid"
SPOT_PID_FILE="${STATE_DIR}/spot.pid"
STATUS_FILE="${STATE_DIR}/status"

# The worship file averages about -20 dBFS. At the old 20% setting it reached
# Zoom near -34 dBFS and was intermittently gated as background noise. Keep the
# spoken spot at full level while sending a clearly detectable music bed.
BACKGROUND_VOLUME="${SPOTS_BACKGROUND_VOLUME:-45}"
SPOT_VOLUME="${SPOTS_SPOT_VOLUME:-100}"
STARTUP_DELAY="${SPOTS_STARTUP_DELAY_SECONDS:-2}"
SPOT_DURATION="${SPOTS_DURATION_SECONDS:-32}"
REPEAT_DELAY="${SPOTS_REPEAT_DELAY_SECONDS:-240}"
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
  echo "Could not find the Loopback output device 'LC Service Send'. Open Loopback and enable that device." >&2
  echo "$DEVICE_LIST" >&2
  exit 6
fi

BACKGROUND_FACTOR="$(awk "BEGIN { printf \"%.3f\", ${BACKGROUND_VOLUME} / 100 }")"
SPOT_FACTOR="$(awk "BEGIN { printf \"%.3f\", ${SPOT_VOLUME} / 100 }")"
BACKGROUND_PIDS=()
SPOT_PIDS=()

write_pid_file() {
  local path="$1"
  shift
  if [ "$#" -gt 0 ]; then
    printf '%s\n' "$@" > "$path"
  else
    rm -f "$path"
  fi
}

stop_pid_list() {
  local pid
  for pid in "$@"; do
    if [ -n "$pid" ] && kill -0 "$pid" >/dev/null 2>&1; then
      kill "$pid" >/dev/null 2>&1 || true
    fi
  done
}

cleanup() {
  trap - EXIT INT TERM
  stop_pid_list "${SPOT_PIDS[@]:-}"
  stop_pid_list "${BACKGROUND_PIDS[@]:-}"
  rm -f "$CONTROLLER_PID_FILE" "$BACKGROUND_PID_FILE" "$SPOT_PID_FILE" "$STATUS_FILE"
}
trap cleanup EXIT INT TERM

start_output() {
  local kind="$1"
  local audio_file="$2"
  local device_index="$3"
  local filter_chain="$4"
  local duration="$5"
  local log_file="${STATE_DIR}/${kind}.log"

  if [ "$duration" = "loop" ]; then
    "$FFMPEG" -hide_banner -loglevel error \
      -stream_loop -1 -re -i "$audio_file" \
      -filter:a "$filter_chain" \
      -f audiotoolbox -audio_device_index "$device_index" - \
      >>"$log_file" 2>&1 &
  else
    "$FFMPEG" -hide_banner -loglevel error \
      -re -i "$audio_file" -t "$duration" \
      -filter:a "$filter_chain" \
      -f audiotoolbox -audio_device_index "$device_index" - \
      >>"$log_file" 2>&1 &
  fi
  STARTED_PID="$!"
}

printf '%s\n' "$$" > "$CONTROLLER_PID_FILE"

start_output "background-service" "$BACKGROUND_FILE" "$SERVICE_INDEX" "volume=${BACKGROUND_FACTOR}" loop
BACKGROUND_PIDS+=("$STARTED_PID")
if [ "$MONITOR_MODE" != "off" ] && [ -n "$MONITOR_INDEX" ]; then
  MONITOR_FILTER="volume=${BACKGROUND_FACTOR}"
  if [ "$MONITOR_MODE" = "krk" ]; then
    MONITOR_FILTER="volume=${BACKGROUND_FACTOR},pan=stereo|c0=0.5*c0+0.5*c1|c1=0*c1"
  fi
  start_output "background-monitor" "$BACKGROUND_FILE" "$MONITOR_INDEX" "$MONITOR_FILTER" loop
  BACKGROUND_PIDS+=("$STARTED_PID")
fi
write_pid_file "$BACKGROUND_PID_FILE" "${BACKGROUND_PIDS[@]}"
printf 'background|%s|%s\n' "$DAY" "$BACKGROUND_FILE" > "$STATUS_FILE"

sleep "$STARTUP_DELAY"

while :; do
  SPOT_PIDS=()
  start_output "spot-service" "$SPOT_FILE" "$SERVICE_INDEX" "volume=${SPOT_FACTOR}" "$SPOT_DURATION"
  SPOT_PIDS+=("$STARTED_PID")
  if [ "$MONITOR_MODE" != "off" ] && [ -n "$MONITOR_INDEX" ]; then
    SPOT_MONITOR_FILTER="volume=${SPOT_FACTOR}"
    if [ "$MONITOR_MODE" = "krk" ]; then
      SPOT_MONITOR_FILTER="volume=${SPOT_FACTOR},pan=stereo|c0=0.5*c0+0.5*c1|c1=0*c1"
    fi
    start_output "spot-monitor" "$SPOT_FILE" "$MONITOR_INDEX" "$SPOT_MONITOR_FILTER" "$SPOT_DURATION"
    SPOT_PIDS+=("$STARTED_PID")
  fi
  write_pid_file "$SPOT_PID_FILE" "${SPOT_PIDS[@]}"
  printf 'spot|%s|%s\n' "$DAY" "$SPOT_FILE" > "$STATUS_FILE"

  sleep "$SPOT_DURATION"
  stop_pid_list "${SPOT_PIDS[@]}"
  SPOT_PIDS=()
  rm -f "$SPOT_PID_FILE"
  printf 'waiting|%s|%s\n' "$DAY" "$REPEAT_DELAY" > "$STATUS_FILE"
  sleep "$REPEAT_DELAY"
done
