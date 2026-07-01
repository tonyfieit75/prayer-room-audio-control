#!/usr/bin/env bash
set -euo pipefail

PID_FILE="/tmp/lc-krk-keepawake.pid"

if [ -f "$PID_FILE" ]; then
  for PID in $(cat "$PID_FILE" 2>/dev/null || true); do
    if [ -n "${PID:-}" ] && kill -0 "$PID" >/dev/null 2>&1; then
      kill "$PID" >/dev/null 2>&1 || true
    fi
  done
  rm -f "$PID_FILE"
fi
pkill -f "/usr/bin/afplay /tmp/lc-krk-keepawake.wav" >/dev/null 2>&1 || true

echo "KRK keep-awake stopped."
