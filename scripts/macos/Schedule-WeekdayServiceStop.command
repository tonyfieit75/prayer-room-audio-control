#!/usr/bin/env bash
set -euo pipefail

exec >>/tmp/lc-weekday-service-stop.log 2>&1
echo "$(date '+%Y-%m-%d %H:%M:%S %Z') — 8:00 PM transition watcher started."

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
SPOTS_RUNTIME="${HOME}/Library/Application Support/Le Cri Du Soir/Spots Runtime"
PRODUCTION_RUNTIME="${HOME}/Library/Application Support/Le Cri Du Soir/production"
PID_FILE="/tmp/lc-weekday-service-stop.pid"

if [ -f "$PID_FILE" ]; then
  OLD_PID="$(head -1 "$PID_FILE" 2>/dev/null || true)"
  if [ -n "${OLD_PID:-}" ] && [ "$OLD_PID" != "$$" ] && kill -0 "$OLD_PID" >/dev/null 2>&1; then
    kill "$OLD_PID" >/dev/null 2>&1 || true
  fi
fi

echo "$$" > "$PID_FILE"

cleanup() {
  if [ "$(head -1 "$PID_FILE" 2>/dev/null || true)" = "$$" ]; then
    rm -f "$PID_FILE"
  fi
}
trap cleanup EXIT INT TERM

while true; do
  CENTRAL_TIME="$(TZ=America/Chicago date +%H:%M)"
  if [ "$CENTRAL_TIME" = "20:00" ]; then
    cleanup
    trap - EXIT INT TERM
    if [ -x "${SPOTS_RUNTIME}/Stop-Spots.command" ]; then
      "${SPOTS_RUNTIME}/Stop-Spots.command" >/dev/null 2>&1 || true
    fi
    if [ -x "${PRODUCTION_RUNTIME}/farrago_control.rb" ]; then
      /usr/bin/ruby "${PRODUCTION_RUNTIME}/farrago_control.rb" stop >/dev/null 2>&1 || true
    fi
    launchctl remove org.lecridusoir.spots.service >/dev/null 2>&1 || true
    launchctl remove org.lecridusoir.spots.manual >/dev/null 2>&1 || true
    "${SCRIPT_DIR}/Stop-BackgroundMusic.command" >/dev/null 2>&1 || true
    if [ -x "${PRODUCTION_RUNTIME}/farrago_control.rb" ]; then
      if /usr/bin/ruby "${PRODUCTION_RUNTIME}/farrago_control.rb" start; then
        echo "$(date '+%Y-%m-%d %H:%M:%S %Z') — Start-service announcement completed."
      else
        echo "$(date '+%Y-%m-%d %H:%M:%S %Z') — ERROR: Start-service announcement failed." >&2
      fi
    else
      echo "$(date '+%Y-%m-%d %H:%M:%S %Z') — ERROR: Start-service player is missing." >&2
    fi
    launchctl remove org.lecridusoir.weekday-service-stop >/dev/null 2>&1 || true
    exit 0
  fi
  sleep 1
done
