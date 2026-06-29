#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
REPO_ROOT="$(cd "${SCRIPT_DIR}/../.." && pwd)"

osascript -e 'tell application "OBS" to quit' >/dev/null 2>&1 || true
sleep 2
(cd "$REPO_ROOT" && swift scripts/macos/Install-OBS-ZoomScenes-Mac.swift --scene "Zoom Countdown")
open -a OBS >/dev/null 2>&1 || true
sleep 4
"${SCRIPT_DIR}/Start-OBS-Virtual-Camera.command"
ZOOM_MUSIC_VOLUME="${ZOOM_MUSIC_VOLUME:-20}" "${SCRIPT_DIR}/Open-ZoomBackgroundMusic-Hidden.command"

echo "Zoom Countdown scene is ready with quiet background music."
