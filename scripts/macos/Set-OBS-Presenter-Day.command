#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
DAY="${1:-$("${SCRIPT_DIR}/Resolve-Presenter-Day.command" --day)}"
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

if pgrep -x OBS >/dev/null 2>&1; then
  UPDATED=0
  for SOURCE_NAME in "Zoom Presenter Image" "Presenter Welcome Image"; do
    if "${SCRIPT_DIR}/Set-OBS-Image-Source-Mac.command" "$SOURCE_NAME" "$IMAGE_PATH"; then
      UPDATED=1
    else
      echo "Skipped missing OBS image source: ${SOURCE_NAME}"
    fi
  done
  if [ "$UPDATED" -ne 1 ]; then
    echo "Could not update any OBS presenter image source."
    exit 1
  fi
else
  (cd "$REPO_ROOT" && swift scripts/macos/Install-OBS-ZoomScenes-Mac.swift --scene "Zoom Presenter" --presenter-day "$DAY")
fi

open -a OBS >/dev/null 2>&1 || true
echo
echo "OBS Zoom Presenter day is now: ${DAY}"
