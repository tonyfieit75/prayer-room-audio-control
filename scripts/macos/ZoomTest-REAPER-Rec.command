#!/usr/bin/env bash
set -euo pipefail

open -a REAPER >/dev/null 2>&1 || true
sleep 3

osascript <<'APPLESCRIPT' >/dev/null 2>&1 || true
tell application "REAPER" to activate
delay 1
tell application "System Events"
  keystroke "r" using command down
end tell
APPLESCRIPT

echo "Requested REAPER backup recording start. Confirm the REAPER transport is recording."
