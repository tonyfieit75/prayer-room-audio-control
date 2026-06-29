#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
MUSIC_SCRIPT="${SCRIPT_DIR}/Start-ZoomBackgroundMusic.command"
VOLUME="${ZOOM_MUSIC_VOLUME:-20}"

osascript <<APPLESCRIPT
set musicCommand to "ZOOM_MUSIC_VOLUME=${VOLUME} " & quoted form of "${MUSIC_SCRIPT}"

tell application "Terminal"
  do script musicCommand
  delay 0.5
  try
    set miniaturized of front window to true
  end try
end tell
APPLESCRIPT
