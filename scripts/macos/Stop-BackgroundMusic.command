#!/usr/bin/env bash
set -euo pipefail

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
echo "Stopped VLC and local/Zoom background music."
