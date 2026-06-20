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

osascript -e 'tell application "OBS" to quit' >/dev/null 2>&1 || true
for _ in 1 2 3 4 5 6 7 8 9 10; do
  if ! pgrep -x OBS >/dev/null 2>&1; then
    break
  fi
  sleep 0.5
done

if pgrep -x OBS >/dev/null 2>&1; then
  echo "OBS did not quit cleanly; closing it so the presenter image can be applied."
  pkill -x OBS >/dev/null 2>&1 || true
  sleep 2
fi

"${SCRIPT_DIR}/Set-OBS-Presenter-Day.command" "$DAY"
sleep 3
"${SCRIPT_DIR}/Start-OBS-Virtual-Camera.command"

echo
echo "OBS Virtual Camera is ready for Zoom with presenter: ${DAY}"
