#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
REPO_ROOT="$(cd "${SCRIPT_DIR}/../.." && pwd)"
PRESENTER_PATH="${HOME}/Documents/Presenter/13 jours.png"
DAY="$("${SCRIPT_DIR}/Resolve-Presenter-Day.command" --day)"

if [ ! -f "$PRESENTER_PATH" ]; then
  echo "13cri presenter image not found:"
  echo "$PRESENTER_PATH"
  exit 1
fi

if ! pgrep -x OBS >/dev/null 2>&1; then
  (cd "$REPO_ROOT" && swift scripts/macos/Install-OBS-ZoomScenes-Mac.swift --scene "13cri" --presenter-day "$DAY")
  open -a OBS >/dev/null 2>&1 || true
  sleep 5
fi

"${SCRIPT_DIR}/Set-OBS-Scene-Mac.command" "13cri"
"${SCRIPT_DIR}/Start-OBS-Virtual-Camera.command"

echo
echo "OBS Virtual Camera is ready for Zoom with the 13cri presenter."
