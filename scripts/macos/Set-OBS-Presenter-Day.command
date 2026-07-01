#!/usr/bin/env bash
set -euo pipefail

DAY="${1:-lundi}"
SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
REPO_ROOT="$(cd "${SCRIPT_DIR}/../.." && pwd)"
PRESENTER_ROOT="${HOME}/Documents/Presenter"
IMAGE_PATH="${PRESENTER_ROOT}/${DAY}.png"

case "$DAY" in
  lundi|mardi|mercredi|jeudi|vendredi) ;;
  *)
    echo "Unknown presenter day: ${DAY}"
    echo "Use one of: lundi, mardi, mercredi, jeudi, vendredi"
    exit 1
    ;;
esac

if [ ! -f "$IMAGE_PATH" ]; then
  echo "Presenter image not found:"
  echo "$IMAGE_PATH"
  exit 1
fi

(cd "$REPO_ROOT" && swift scripts/macos/Install-OBS-ZoomScenes-Mac.swift --scene "Zoom Presenter" --presenter-day "$DAY")

open -a OBS >/dev/null 2>&1 || true
echo
echo "OBS Zoom Presenter day is now: ${DAY}"
echo "If OBS was already open, restart OBS if the image did not refresh."
