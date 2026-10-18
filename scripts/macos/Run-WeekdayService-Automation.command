#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
SERVICE_TZ="America/Chicago"
CENTRAL_WEEKDAY="$(TZ="$SERVICE_TZ" date +%u)"
CENTRAL_NOW="$(TZ="$SERVICE_TZ" date '+%Y-%m-%d %A %H:%M:%S %Z')"

# launchd may deliver a missed calendar event after a Mac wakes or a user logs in.
# Never allow a delayed Friday event to start the service on Saturday or Sunday.
case "$CENTRAL_WEEKDAY" in
  1|2|3|4|5)
    echo "Weekday service automation accepted: ${CENTRAL_NOW}"
    ;;
  *)
    echo "Weekday service automation skipped: ${CENTRAL_NOW}; service runs Monday-Friday only."
    exit 0
    ;;
esac

exec "${SCRIPT_DIR}/ZoomTest-Countdown.command"
