#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"

echo "Zoom Test clean reset"
osascript -e 'tell application "zoom.us" to quit' >/dev/null 2>&1 || true
osascript -e 'tell application "OBS" to quit' >/dev/null 2>&1 || true
pkill -x zoom.us >/dev/null 2>&1 || true
pkill -x OBS >/dev/null 2>&1 || true
"${SCRIPT_DIR}/Stop-BackgroundMusic.command"
"${SCRIPT_DIR}/Restore-Service-Playback-Normal.command" || true
echo "Closed Zoom, OBS, VLC, and old Zoom background music playback."
echo "Loopback is left installed and the Mac playback path is returned to Scarlett Solo."
echo "Next step: Zoom Ready."
