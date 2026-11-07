#!/usr/bin/env bash
set -euo pipefail

# Auto-Join-Zoom returns immediately after activating Zoom's Join control.
# Wait for the in-meeting toolbar, then press only the explicit Start Video
# action. If video is already running, Zoom exposes Stop Video instead and this
# script deliberately does nothing.
for _ in $(seq 1 60); do
  if osascript <<'APPLESCRIPT' 2>/dev/null | grep -q '^started$'
tell application "System Events"
  if not (exists process "zoom.us") then return "waiting"
  tell process "zoom.us"
    set frontmost to true
    repeat with meetingWindow in windows
      try
        set startButtons to (buttons of entire contents of meetingWindow whose description is "Start Video")
        if (count of startButtons) > 0 then
          click item 1 of startButtons
          return "started"
        end if
      end try
      try
        set startButtons to (buttons of entire contents of meetingWindow whose name is "Start Video")
        if (count of startButtons) > 0 then
          click item 1 of startButtons
          return "started"
        end if
      end try
    end repeat
  end tell
end tell
return "waiting"
APPLESCRIPT
  then
    echo "Zoom video started with the OBS Virtual Camera."
    exit 0
  fi

  # Zoom can hide the meeting toolbar. Reveal it without toggling any media.
  osascript <<'APPLESCRIPT' >/dev/null 2>&1 || true
tell application "zoom.us" to activate
tell application "System Events"
  if exists process "zoom.us" then
    tell process "zoom.us"
      set frontmost to true
      keystroke "\\" using control down
    end tell
  end if
end tell
APPLESCRIPT
  sleep 1
done

echo "Zoom's Start Video control did not appear within 60 seconds." >&2
exit 1
