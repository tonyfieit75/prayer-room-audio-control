#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
REPO_ROOT="$(cd "${SCRIPT_DIR}/../.." && pwd)"
DAY="$("${SCRIPT_DIR}/Resolve-Presenter-Day.command" --day)"

"${SCRIPT_DIR}/Resolve-Presenter-Day.command"
"${SCRIPT_DIR}/ZoomTest-Clean-Reset.command"
"${SCRIPT_DIR}/Recover-Loopback-ProgramRecord-Audio.command" --only-if-broken

if pgrep -x Loopback >/dev/null 2>&1; then
  echo "Loopback is already open; leaving it open."
else
  open -a Loopback >/dev/null 2>&1 || true
  sleep 2
fi

"${SCRIPT_DIR}/Configure-OBS-WebSocket-Mac.command"
if pgrep -x OBS >/dev/null 2>&1; then
  echo "OBS is already open; not rewriting OBS files on disk."
else
  (cd "$REPO_ROOT" && swift scripts/macos/Install-OBS-HomeOffice-Mac.swift)
fi
"${SCRIPT_DIR}/Configure-REAPER-HomeOffice-Mac.command"
"${SCRIPT_DIR}/Restore-Service-Playback-Normal.command" || true

open -a zoom.us >/dev/null 2>&1 || open -a Zoom >/dev/null 2>&1 || true
"${SCRIPT_DIR}/Start-OBS-Presenter-Day-Camera.command" "$DAY"
"${SCRIPT_DIR}/Set-Loopback-Mic-State.command" live
ZOOM_MUSIC_VOLUME="${ZOOM_MUSIC_VOLUME:-20}" "${SCRIPT_DIR}/Open-ZoomBackgroundMusic-Hidden.command"

echo
echo "Zoom Ready complete."
echo "OBS presenter day: ${DAY}"
echo "Mic state: live"
echo "Background music started at 20%."
echo "In Zoom set:"
echo "- Camera: OBS Virtual Camera"
echo "- Microphone: LC Service Send"
echo "- Speaker: LC Zoom Return"
