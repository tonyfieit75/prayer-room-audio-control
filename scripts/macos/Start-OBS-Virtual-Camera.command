#!/usr/bin/env bash
set -euo pipefail

open -a OBS >/dev/null 2>&1 || true
sleep 3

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
