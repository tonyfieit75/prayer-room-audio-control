#!/usr/bin/env bash
set -euo pipefail

open -a REAPER >/dev/null 2>&1 || true
sleep 1

osascript <<'APPLESCRIPT' >/dev/null 2>&1 || true
tell application "REAPER" to activate
delay 1
tell application "System Events"
  key code 49
end tell
APPLESCRIPT

echo "Requested REAPER transport stop. Save/render backup audio from REAPER if needed."
