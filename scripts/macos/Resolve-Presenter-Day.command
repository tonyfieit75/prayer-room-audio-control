#!/usr/bin/env bash
set -euo pipefail

PRESENTER_TZ="${LC_PRESENTER_TZ:-America/Chicago}"
DAY_NUMBER="$(TZ="$PRESENTER_TZ" date +%u)"
TODAY_LABEL="$(TZ="$PRESENTER_TZ" date '+%Y-%m-%d %A %Z')"

case "$DAY_NUMBER" in
  1) DAY="lundi" ;;
  2) DAY="mardi" ;;
  3) DAY="mercredi" ;;
  4) DAY="jeudi" ;;
  5) DAY="vendredi" ;;
  *)
    DAY="lundi"
    WEEKEND_NOTE="Today is not Monday-Friday. Defaulting presenter to lundi."
    ;;
esac

case "${1:-}" in
  --day)
    printf "%s\n" "$DAY"
    ;;
  --label)
    printf "%s\n" "$TODAY_LABEL"
    ;;
  *)
    echo "Today: ${TODAY_LABEL}"
    echo "Resolved presenter day: ${DAY}"
    if [ -n "${WEEKEND_NOTE:-}" ]; then
      echo "$WEEKEND_NOTE"
    fi
    ;;
esac
