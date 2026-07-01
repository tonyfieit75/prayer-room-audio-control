#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
MONITOR_MODE_FILE="${HOME}/Library/Application Support/Le Cri Du Soir/monitor-mode"

osascript -e 'tell application "VLC" to quit' >/dev/null 2>&1 || true
if [ -f /tmp/lc-zoom-background-music.pid ]; then
  for PID in $(cat /tmp/lc-zoom-background-music.pid 2>/dev/null || true); do
    if [ -n "${PID:-}" ] && kill -0 "$PID" >/dev/null 2>&1; then
      kill "$PID" >/dev/null 2>&1 || true
    fi
  done
  rm -f /tmp/lc-zoom-background-music.pid
fi
pkill -f "afplay .*Le Cri Du Soir/Background" >/dev/null 2>&1 || true
pkill -f "Sound_Background_Music.mp3" >/dev/null 2>&1 || true
pkill -f "worship sounds.mp3" >/dev/null 2>&1 || true
pkill -f "Start-ZoomBackgroundMusic.command" >/dev/null 2>&1 || true

if [ "${LC_SKIP_KRK_KEEPAWAKE_AFTER_STOP:-0}" != "1" ] && [ -f "$MONITOR_MODE_FILE" ]; then
  MONITOR_MODE="$(tr -d '[:space:]' < "$MONITOR_MODE_FILE" 2>/dev/null || true)"
  if [ "$MONITOR_MODE" = "krk" ]; then
    "${SCRIPT_DIR}/Start-KRK-KeepAwake.command" >/dev/null 2>&1 || true
  fi
fi

echo "Stopped VLC and local/Zoom background music."
