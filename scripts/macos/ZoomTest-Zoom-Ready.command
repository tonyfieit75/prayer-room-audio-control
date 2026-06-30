#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
REPO_ROOT="$(cd "${SCRIPT_DIR}/../.." && pwd)"
DAY_NUMBER="$(date +%u)"

case "$DAY_NUMBER" in
  1) DAY="lundi" ;;
  2) DAY="mardi" ;;
  3) DAY="mercredi" ;;
  4) DAY="jeudi" ;;
  5) DAY="vendredi" ;;
  *)
    DAY="lundi"
    echo "Today is not Monday-Friday. Defaulting Zoom presenter to lundi."
    ;;
esac

"${SCRIPT_DIR}/ZoomTest-Clean-Reset.command"

if pgrep -x Loopback >/dev/null 2>&1; then
  echo "Loopback is already open; leaving it open."
else
  open -a Loopback >/dev/null 2>&1 || true
  sleep 2
fi

"${SCRIPT_DIR}/Configure-OBS-WebSocket-Mac.command"
(cd "$REPO_ROOT" && swift scripts/macos/Install-OBS-HomeOffice-Mac.swift)
(cd "$REPO_ROOT" && swift scripts/macos/Install-OBS-ZoomScenes-Mac.swift --scene "Zoom Presenter" --presenter-day "$DAY")
"${SCRIPT_DIR}/Configure-REAPER-HomeOffice-Mac.command"

open -a zoom.us >/dev/null 2>&1 || open -a Zoom >/dev/null 2>&1 || true
open -a OBS >/dev/null 2>&1 || true
sleep 5
"${SCRIPT_DIR}/Set-OBS-Scene-Mac.command" "Zoom Presenter"
"${SCRIPT_DIR}/Start-OBS-Virtual-Camera.command"
ZOOM_MUSIC_VOLUME="${ZOOM_MUSIC_VOLUME:-20}" "${SCRIPT_DIR}/Open-ZoomBackgroundMusic-Hidden.command"

echo
echo "Zoom Ready complete."
echo "OBS presenter day: ${DAY}"
echo "Background music started at 20%."
echo "In Zoom set:"
echo "- Camera: OBS Virtual Camera"
echo "- Microphone: LC Service Send"
echo "- Speaker: LC Zoom Return"
