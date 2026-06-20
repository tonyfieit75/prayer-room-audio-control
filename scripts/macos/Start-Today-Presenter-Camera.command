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
    echo "Today is not a Monday-Friday service day. Defaulting presenter to lundi."
    ;;
esac

exec "${SCRIPT_DIR}/Start-OBS-Presenter-Day-Camera.command" "$DAY"
