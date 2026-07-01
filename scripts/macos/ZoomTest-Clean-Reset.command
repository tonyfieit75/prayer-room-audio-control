#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"

echo "Zoom Test clean reset"
osascript -e 'tell application "zoom.us" to quit' >/dev/null 2>&1 || true
osascript -e 'tell application "OBS" to quit' >/dev/null 2>&1 || true
osascript -e 'tell application "VLC" to quit' >/dev/null 2>&1 || true
pkill -x zoom.us >/dev/null 2>&1 || true
pkill -x OBS >/dev/null 2>&1 || true
LC_SKIP_KRK_KEEPAWAKE_AFTER_STOP=1 "${SCRIPT_DIR}/Stop-BackgroundMusic.command" >/dev/null 2>&1 || true
"${SCRIPT_DIR}/Stop-KRK-KeepAwake.command" >/dev/null 2>&1 || true
echo "Closed Zoom, OBS, VLC, and old Zoom background music playback."
echo "Loopback is left installed and quiet. Next step: Zoom Ready."
