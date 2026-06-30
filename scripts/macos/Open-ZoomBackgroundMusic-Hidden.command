#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
MUSIC_SCRIPT="${SCRIPT_DIR}/Start-ZoomBackgroundMusic.command"
VOLUME="${ZOOM_MUSIC_VOLUME:-20}"
LOG_FILE="/tmp/lc-zoom-background-music-launcher.log"

"${SCRIPT_DIR}/Stop-BackgroundMusic.command" >/dev/null 2>&1 || true

nohup env ZOOM_MUSIC_VOLUME="${VOLUME}" "${MUSIC_SCRIPT}" >"${LOG_FILE}" 2>&1 &
disown "$!" 2>/dev/null || true

echo "Started hidden Zoom background music at ${VOLUME}%."
echo "Music log: ${LOG_FILE}"
