#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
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

if pgrep -x OBS >/dev/null 2>&1; then
  "${SCRIPT_DIR}/Set-OBS-Scene-Mac.command" "Zoom Presenter"
  "${SCRIPT_DIR}/Start-OBS-Virtual-Camera.command"
else
  "${SCRIPT_DIR}/Start-OBS-Presenter-Day-Camera.command" "$DAY"
fi
