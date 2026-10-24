#!/usr/bin/env bash
set -euo pipefail

LOG_FILE="/tmp/le-cri-close-zoom.log"
exec >>"$LOG_FILE" 2>&1

echo "$(date '+%Y-%m-%d %H:%M:%S') Close Zoom requested."

LOCK_DIR="/tmp/le-cri-close-zoom.lock"
if ! mkdir "$LOCK_DIR" 2>/dev/null; then
  echo "Another Close Zoom request is already running; ignoring this press."
  exit 0
fi
trap 'rmdir "$LOCK_DIR" 2>/dev/null || true' EXIT

if ! pgrep -x zoom.us >/dev/null 2>&1; then
  echo "Zoom is already closed."
  exit 0
fi

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
ZOOM_AX_HELPER="$SCRIPT_DIR/ZoomAccessibilityAction"
if [[ ! -x "$ZOOM_AX_HELPER" ]]; then
  RUNTIME_HELPER="$HOME/Library/Application Support/Le Cri Du Soir/Weekday Service Runtime/ZoomAccessibilityAction"
  if [[ -x "$RUNTIME_HELPER" ]]; then
    ZOOM_AX_HELPER="$RUNTIME_HELPER"
  else
    echo "ERROR: Missing Zoom accessibility helper in both script and runtime folders."
    exit 7
  fi
fi

# Make the toolbar visible only when it is currently hidden. Command-Q can
# leave the cloud meeting running, and Command-W only closes the current window
# in recent Zoom releases.
if ! "$ZOOM_AX_HELPER" find leave >/dev/null 2>&1; then
  osascript <<'APPLESCRIPT'
tell application "zoom.us" to activate
delay 0.25
tell application "System Events"
  tell process "zoom.us"
    set frontmost to true
    keystroke "\\" using control down
  end tell
end tell
APPLESCRIPT
fi

# Open the host's end/leave confirmation using Zoom's stable accessibility ID.
opened_end_dialog=0
for _ in {1..20}; do
  if "$ZOOM_AX_HELPER" press leave >/dev/null 2>&1; then
    opened_end_dialog=1
    break
  fi
  sleep 0.5
done

if [[ "$opened_end_dialog" -ne 1 ]]; then
  echo "ERROR: Zoom's host End control was not found."
  echo "Zoom was left open so the meeting is not silently abandoned."
  exit 8
fi

# Select only Zoom's exact End Meeting for All identifier. Never select the
# adjacent Leave Meeting control (zm.meeting.leavemeeting.leaveMeetingButton).
ended_for_all=0
for _ in {1..20}; do
  if "$ZOOM_AX_HELPER" press zm.meeting.leavemeeting.endMeetingButton >/dev/null 2>&1; then
    echo "Confirmed Zoom action: End meeting for all."
    ended_for_all=1
    break
  fi
  sleep 0.5
done

if [[ "$ended_for_all" -ne 1 ]]; then
  echo "ERROR: Zoom's End Meeting for All confirmation was not found."
  echo "Zoom was left open; use the visible confirmation dialog manually."
  exit 8
fi

# The explicit end-for-all command has been sent. Now close the local client.
sleep 2
osascript -e 'tell application "zoom.us" to quit' >/dev/null 2>&1 || true

for _ in {1..20}; do
  if ! pgrep -x zoom.us >/dev/null 2>&1; then
    echo "Zoom meeting ended for everyone and Zoom closed."
    exit 0
  fi
  sleep 0.5
done

# Safe only after the End Meeting for All control was positively clicked.
killall zoom.us >/dev/null 2>&1 || true
if pgrep -x zoom.us >/dev/null 2>&1; then
  echo "ERROR: Meeting ended for everyone, but Zoom did not close."
  exit 9
fi

echo "Zoom meeting ended for everyone and Zoom closed."
