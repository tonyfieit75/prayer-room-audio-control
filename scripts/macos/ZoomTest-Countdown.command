#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"

open -a OBS >/dev/null 2>&1 || true
sleep 4
"${SCRIPT_DIR}/Set-OBS-Scene-Mac.command" "Zoom Countdown"
"${SCRIPT_DIR}/Start-OBS-Virtual-Camera.command"
ZOOM_MUSIC_VOLUME="${ZOOM_MUSIC_VOLUME:-20}" "${SCRIPT_DIR}/Open-ZoomBackgroundMusic-Hidden.command"

echo "Zoom Countdown scene is ready with quiet background music."
