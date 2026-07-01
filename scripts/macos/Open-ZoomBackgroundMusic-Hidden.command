#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
MUSIC_SCRIPT="${SCRIPT_DIR}/Start-ZoomBackgroundMusic.command"
VOLUME="${ZOOM_MUSIC_VOLUME:-20}"
MUSIC_FILE="${ZOOM_MUSIC_FILE:-}"
LOG_FILE="/tmp/lc-zoom-background-music-launcher.log"

LC_SKIP_KRK_KEEPAWAKE_AFTER_STOP=1 "${SCRIPT_DIR}/Stop-BackgroundMusic.command" >/dev/null 2>&1 || true
"${SCRIPT_DIR}/Stop-KRK-KeepAwake.command" >/dev/null 2>&1 || true

if [ -n "$MUSIC_FILE" ]; then
  nohup env ZOOM_MUSIC_VOLUME="${VOLUME}" ZOOM_MUSIC_FILE="${MUSIC_FILE}" "${MUSIC_SCRIPT}" >"${LOG_FILE}" 2>&1 &
else
  nohup env ZOOM_MUSIC_VOLUME="${VOLUME}" "${MUSIC_SCRIPT}" >"${LOG_FILE}" 2>&1 &
fi
disown "$!" 2>/dev/null || true

echo "Started hidden Zoom background music at ${VOLUME}%."
echo "Music log: ${LOG_FILE}"
