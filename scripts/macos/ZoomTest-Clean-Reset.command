#!/usr/bin/env bash
set -euo pipefail

echo "Zoom Test clean reset"
osascript -e 'tell application "zoom.us" to quit' >/dev/null 2>&1 || true
osascript -e 'tell application "OBS" to quit' >/dev/null 2>&1 || true
osascript -e 'tell application "VLC" to quit' >/dev/null 2>&1 || true
pkill -x zoom.us >/dev/null 2>&1 || true
pkill -x OBS >/dev/null 2>&1 || true
if [ -f /tmp/lc-zoom-background-music.pid ]; then
  for PID in $(cat /tmp/lc-zoom-background-music.pid 2>/dev/null || true); do
    if [ -n "${PID:-}" ] && kill -0 "$PID" >/dev/null 2>&1; then
      kill "$PID" >/dev/null 2>&1 || true
    fi
  done
  rm -f /tmp/lc-zoom-background-music.pid
fi
pkill -f "Sound_Background_Music.mp3" >/dev/null 2>&1 || true
echo "Closed Zoom, OBS, VLC, and old Zoom background music playback."
echo "Loopback is left installed and quiet. Next step: Zoom Ready."
