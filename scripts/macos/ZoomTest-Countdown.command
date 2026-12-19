#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
SPOTS_RUNTIME="${HOME}/Library/Application Support/Le Cri Du Soir/Spots Runtime"
PRODUCTION_RUNTIME="${HOME}/Library/Application Support/Le Cri Du Soir/production"
ZOOM_MEETING_CONFIG="${HOME}/Library/Application Support/Le Cri Du Soir/zoom-meeting-url"
ZOOM_MEETING_URL="${LE_CRI_ZOOM_MEETING_URL:-}"
if [ -z "$ZOOM_MEETING_URL" ] && [ -f "$ZOOM_MEETING_CONFIG" ]; then
  ZOOM_MEETING_URL="$(head -1 "$ZOOM_MEETING_CONFIG")"
fi
if [ -z "$ZOOM_MEETING_URL" ]; then
  echo "Zoom meeting URL is not configured: ${ZOOM_MEETING_CONFIG}" >&2
  exit 7
fi

# Validate the complete microphone/music path before Zoom opens. This forces
# stable clean voice (no RNNoise/compressor warble), confirms both Audio Hijack
# sessions are running, and fails closed instead of starting a broken service.
if [ ! -x "${PRODUCTION_RUNTIME}/Ensure-Production-Audio.command" ]; then
  echo "Production audio health check is missing." >&2
  exit 8
fi
"${PRODUCTION_RUNTIME}/Ensure-Production-Audio.command"

# Clear any earlier music or Spots session before the 7:00 PM program starts.
if [ -x "${SPOTS_RUNTIME}/Stop-Spots.command" ]; then
  "${SPOTS_RUNTIME}/Stop-Spots.command" >/dev/null 2>&1 || true
fi
"${SCRIPT_DIR}/Stop-BackgroundMusic.command" >/dev/null 2>&1 || true
sleep 2

# Arm the 8:00 PM transition before any GUI automation. AppleScript access to
# OBS/Zoom can time out, but that must never prevent music from stopping or the
# start-service announcement from playing.
launchctl remove org.lecridusoir.weekday-service-stop >/dev/null 2>&1 || true
launchctl submit -l org.lecridusoir.weekday-service-stop -- \
  "${SCRIPT_DIR}/Schedule-WeekdayServiceStop.command"

open -a OBS >/dev/null 2>&1 || true
sleep 4
"${SCRIPT_DIR}/Set-OBS-Scene-Mac.command" "Zoom Countdown" || \
  echo "Warning: OBS scene automation failed; the 8:00 PM audio transition remains armed." >&2
"${SCRIPT_DIR}/Start-OBS-Virtual-Camera.command" || \
  echo "Warning: OBS virtual-camera automation failed; the 8:00 PM audio transition remains armed." >&2

# OBS and its countdown must be ready before Zoom joins so Zoom receives the
# virtual camera from the first frame. Auto-start video only presses Zoom's
# explicit Start Video control; it never toggles an already-running camera off.
open "$ZOOM_MEETING_URL" >/dev/null 2>&1 || true
nohup /bin/bash -c '"$1" && "$2"' _ \
  "${SCRIPT_DIR}/Auto-Join-Zoom.command" \
  "${SCRIPT_DIR}/Auto-Start-Zoom-Video.command" \
  >/tmp/lc-zoom-auto-join.log 2>&1 &
disown "$!" 2>/dev/null || true

if [ -x "${PRODUCTION_RUNTIME}/farrago_control.rb" ]; then
  launchctl remove org.lecridusoir.spots.service >/dev/null 2>&1 || true
  launchctl submit -l org.lecridusoir.spots.service -- \
    /usr/bin/ruby "${PRODUCTION_RUNTIME}/farrago_control.rb" today
else
  echo "Farrago Spot Today controller is missing." >&2
  exit 9
fi

echo "Zoom, camera, Spot Today, and the countdown are ready; Spots audio is scheduled to stop at 8:00 PM Central."
