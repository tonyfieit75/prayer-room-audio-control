#!/usr/bin/env bash
set -euo pipefail

LOG_FILE="/tmp/le-cri-close-zoom.log"
exec >>"$LOG_FILE" 2>&1

echo "$(date '+%Y-%m-%d %H:%M:%S') Close Zoom requested."

if ! pgrep -x zoom.us >/dev/null 2>&1; then
  echo "Zoom is already closed."
  exit 0
fi

# Open Zoom's leave/end dialog. Command-Q can leave the cloud meeting running.
osascript <<'APPLESCRIPT'
tell application "zoom.us" to activate
delay 0.5
tell application "System Events"
  tell process "zoom.us"
    set frontmost to true
    keystroke "w" using command down
  end tell
end tell
APPLESCRIPT

# Search all nested Zoom controls. Only the exact host action is accepted;
# "Leave Meeting" and "Quit Zoom" are deliberately never clicked.
ended_for_all=0
for _ in {1..20}; do
  clicked_button="$({ osascript <<'APPLESCRIPT'
on buttonLabel(itemRef)
  repeat with attributeName in {"AXTitle", "AXDescription", "AXValue"}
    try
      set labelValue to value of attribute attributeName of itemRef
      if labelValue is not missing value then return labelValue as text
    end try
  end repeat
  return ""
end buttonLabel

tell application "System Events"
  tell process "zoom.us"
    set frontmost to true
    repeat with zoomWindow in windows
      try
        repeat with itemRef in entire contents of zoomWindow
          try
            if role of itemRef is "AXButton" then
              set labelText to my buttonLabel(itemRef)
              if labelText is in {"End Meeting for All", "Terminer la réunion pour tous", "Mettre fin à la réunion pour tous"} then
                click itemRef
                return labelText
              end if
            end if
          end try
        end repeat
      end try
    end repeat
  end tell
end tell
return ""
APPLESCRIPT
  } 2>/dev/null || true)"

  if [[ -n "$clicked_button" ]]; then
    echo "Confirmed Zoom action: $clicked_button"
    ended_for_all=1
    break
  fi
  sleep 0.5
done

if [[ "$ended_for_all" -ne 1 ]]; then
  echo "ERROR: Zoom's 'End Meeting for All' button was not found."
  echo "Zoom was left open so the meeting is not silently abandoned."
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
