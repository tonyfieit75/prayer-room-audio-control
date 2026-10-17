#!/usr/bin/env bash
set -euo pipefail

# Zoom sometimes shows its video preview even when the saved preference is off.
# Wait for that preview, activate Zoom specifically, and invoke its default Join button.
for _ in $(seq 1 45); do
  if osascript \
    -e 'tell application "System Events"' \
    -e 'if exists process "zoom.us" then' \
    -e 'tell process "zoom.us"' \
    -e 'set meetingWindows to every window whose name contains "Zoom Meeting"' \
    -e 'if (count of meetingWindows) > 0 then' \
    -e 'set frontmost to true' \
    -e 'delay 0.5' \
    -e 'if frontmost then key code 36' \
    -e 'return "joined"' \
    -e 'end if' \
    -e 'end tell' \
    -e 'end if' \
    -e 'end tell' 2>/dev/null | grep -q '^joined$'; then
    exit 0
  fi
  sleep 1
done

echo "Zoom preview did not appear within 45 seconds." >&2
exit 1
