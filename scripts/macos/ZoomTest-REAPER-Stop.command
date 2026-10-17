#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
STATE_DIR="${HOME}/Library/Application Support/Le Cri Du Soir"
PREVIOUS_OUTPUT_FILE="${STATE_DIR}/browser-record-previous-output"

open -a REAPER >/dev/null 2>&1 || true
sleep 1

osascript <<'APPLESCRIPT' >/dev/null 2>&1 || true
tell application "REAPER" to activate
delay 1
tell application "System Events"
  key code 49
end tell
APPLESCRIPT

if [ -f "$PREVIOUS_OUTPUT_FILE" ]; then
  PREVIOUS_OUTPUT="$(cat "$PREVIOUS_OUTPUT_FILE" | tr -d '\r')"
  if [ -n "$PREVIOUS_OUTPUT" ]; then
    "${SCRIPT_DIR}/Set-CoreAudio-Default-Output.command" "$PREVIOUS_OUTPUT" || true
  fi
  rm -f "$PREVIOUS_OUTPUT_FILE"
else
  "${SCRIPT_DIR}/Set-CoreAudio-Default-Output.command" "Scarlett Solo 4th Gen" || true
fi

"${SCRIPT_DIR}/Set-Loopback-Browser-Monitor.command" off || true
"${SCRIPT_DIR}/Set-OBS-Input-Monitoring-Off.command" || true

echo "Requested REAPER transport stop. Backup media is saved in Movies/Le Cri Du Soir REAPER Backups."
