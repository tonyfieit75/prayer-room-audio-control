#!/usr/bin/env bash
set -euo pipefail

DAY="${1:-lundi}"
SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"

case "$DAY" in
  lundi|mardi|mercredi|jeudi|vendredi) ;;
  *)
    echo "Unknown presenter day: ${DAY}"
    echo "Use one of: lundi, mardi, mercredi, jeudi, vendredi"
    exit 1
    ;;
esac

echo "Preparing OBS presenter for: ${DAY}"

if ! pgrep -x OBS >/dev/null 2>&1; then
  "${SCRIPT_DIR}/Set-OBS-Presenter-Day.command" "$DAY"
  sleep 3
fi

"${SCRIPT_DIR}/Set-OBS-Scene-Mac.command" "Zoom Presenter"
"${SCRIPT_DIR}/Start-OBS-Virtual-Camera.command"

echo
echo "OBS Virtual Camera is ready for Zoom with presenter: ${DAY}"
