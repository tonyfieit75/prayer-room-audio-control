#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
REPO_ROOT="$(cd "${SCRIPT_DIR}/../.." && pwd)"

"${SCRIPT_DIR}/ZoomTest-Clean-Reset.command"
"${SCRIPT_DIR}/Configure-HomeOffice-Mac.command"
(cd "$REPO_ROOT" && swift scripts/macos/Install-OBS-ZoomScenes-Mac.swift --scene "Zoom Countdown")

open -a zoom.us >/dev/null 2>&1 || open -a Zoom >/dev/null 2>&1 || true
open -a OBS >/dev/null 2>&1 || true
sleep 5
"${SCRIPT_DIR}/Start-OBS-Virtual-Camera.command"
ZOOM_MUSIC_VOLUME="${ZOOM_MUSIC_VOLUME:-25}" "${SCRIPT_DIR}/Start-ZoomBackgroundMusic.command"

echo
echo "Zoom Ready complete."
echo "In Zoom set:"
echo "- Camera: OBS Virtual Camera"
echo "- Microphone: LC Service Send"
echo "- Speaker: LC Zoom Return"
