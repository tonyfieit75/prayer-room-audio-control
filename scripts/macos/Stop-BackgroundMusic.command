#!/usr/bin/env bash
set -euo pipefail

PRODUCTION_RUNTIME="${HOME}/Library/Application Support/Le Cri Du Soir/production"
if [ -x "${PRODUCTION_RUNTIME}/farrago_control.rb" ]; then
  /usr/bin/ruby "${PRODUCTION_RUNTIME}/farrago_control.rb" stop >/dev/null 2>&1 || true
fi

osascript <<'APPLESCRIPT' >/dev/null 2>&1 || true
tell application "VLC"
  try
    stop
  end try
  try
    quit
  end try
end tell
APPLESCRIPT

stop_pid_file() {
  local pid_file="$1"
  if [ ! -f "$pid_file" ]; then
    return 0
  fi

  while IFS= read -r PID; do
    if [ -n "${PID:-}" ] && kill -0 "$PID" >/dev/null 2>&1; then
      kill "$PID" >/dev/null 2>&1 || true
    fi
  done < "$pid_file"
  rm -f "$pid_file"
}

stop_pid_file /tmp/lc-zoom-background-music.pid
stop_pid_file /tmp/lc-live-radio-pastor-martelly.pid
stop_pid_file /tmp/lc-zoom-countdown-music-stop.pid
stop_pid_file /tmp/lc-weekday-service-stop.pid

sleep 1

pkill -x VLC >/dev/null 2>&1 || true
killall VLC >/dev/null 2>&1 || true
pkill -f "/VLC.app/Contents/MacOS/VLC" >/dev/null 2>&1 || true
pkill -f "pastor-martelly-clean.mp3" >/dev/null 2>&1 || true
pkill -f "Sound_Background_Music.mp3" >/dev/null 2>&1 || true
pkill -f "worship sounds.mp3" >/dev/null 2>&1 || true
pkill -f "April-cantik.mp3" >/dev/null 2>&1 || true
pkill -f "Brahy.mp3" >/dev/null 2>&1 || true
pkill -f "afplay .*Le Cri Du Soir/Background" >/dev/null 2>&1 || true
rm -f /tmp/lc-live-radio-pastor-martelly.volume >/dev/null 2>&1 || true
echo "Stopped VLC and local/Zoom background music."
