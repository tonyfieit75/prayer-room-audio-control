#!/usr/bin/env bash
set -euo pipefail

if ! pgrep -x zoom.us >/dev/null 2>&1; then
  echo "Zoom is already closed."
  exit 0
fi

# Ask Zoom to close normally, then confirm the host/end-meeting dialog when it
# appears. Button wording varies between Zoom releases and interface languages.
osascript <<'APPLESCRIPT' >/dev/null 2>&1 || true
tell application "zoom.us" to activate
delay 0.5
tell application "System Events"
  tell process "zoom.us"
    set frontmost to true
    keystroke "q" using command down
  end tell
end tell
APPLESCRIPT

for _ in {1..12}; do
  if ! pgrep -x zoom.us >/dev/null 2>&1; then
    echo "Zoom closed."
    exit 0
  fi
  osascript <<'APPLESCRIPT' >/dev/null 2>&1 || true
tell application "System Events"
  tell process "zoom.us"
    set frontmost to true
    repeat with buttonName in {"End Meeting for All", "End Meeting", "Leave Meeting", "Quit Zoom", "Terminer la réunion pour tous", "Terminer la réunion", "Quitter la réunion", "Quitter Zoom"}
      try
        click button (buttonName as text) of window 1
        exit repeat
      end try
    end repeat
  end tell
end tell
APPLESCRIPT
  sleep 0.5
done

# Final fallback: close only Zoom. OBS, Stream Deck, and audio routing are not touched.
killall zoom.us >/dev/null 2>&1 || true
echo "Zoom closed."
