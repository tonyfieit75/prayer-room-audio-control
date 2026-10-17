#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
DAY="$("${SCRIPT_DIR}/Resolve-Presenter-Day.command" --day)"

if pgrep -x OBS >/dev/null 2>&1; then
  open -a OBS >/dev/null 2>&1 || true
  sleep 3
else
  open -a OBS --args --startvirtualcam >/dev/null 2>&1 || open -a OBS >/dev/null 2>&1 || true
  sleep 6
fi

"${SCRIPT_DIR}/Resolve-Presenter-Day.command"
"${SCRIPT_DIR}/Set-OBS-Presenter-Day.command" "$DAY"

osascript <<'APPLESCRIPT'
tell application "OBS" to activate
delay 1

tell application "System Events"
  tell process "OBS"
    set frontmost to true
    delay 1
    try
      click button "Start Virtual Camera" of group 1 of window 1
      return "Started OBS Virtual Camera"
    on error
      try
        click button "Start Virtual Camera" of window 1
        return "Started OBS Virtual Camera"
      on error
        return "OBS Virtual Camera may already be running, or the button was not found."
      end try
    end try
  end tell
end tell
APPLESCRIPT
