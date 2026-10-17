#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
DAY="${1:-$("${SCRIPT_DIR}/Resolve-Presenter-Day.command" --day)}"

case "$DAY" in
  lundi|mardi|mercredi|jeudi|vendredi) ;;
  *)
    echo "Unknown presenter day: ${DAY}"
    echo "Use one of: lundi, mardi, mercredi, jeudi, vendredi"
    exit 1
    ;;
esac

echo "Preparing OBS presenter for: ${DAY}"

"${SCRIPT_DIR}/Set-OBS-Presenter-Day.command" "$DAY"
sleep 2

LC_OBS_SKIP_PRESENTER_REFRESH=1 "${SCRIPT_DIR}/Set-OBS-Scene-Mac.command" "Zoom Presenter"
"${SCRIPT_DIR}/Start-OBS-Virtual-Camera.command"

echo
echo "OBS Virtual Camera is ready for Zoom with presenter: ${DAY}"
