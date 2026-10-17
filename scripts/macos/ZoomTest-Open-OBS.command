#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
DAY="$("${SCRIPT_DIR}/Resolve-Presenter-Day.command" --day)"

open -a OBS >/dev/null 2>&1 || open -a "OBS Studio" >/dev/null 2>&1 || true
sleep 4
"${SCRIPT_DIR}/Resolve-Presenter-Day.command"
"${SCRIPT_DIR}/Set-OBS-Presenter-Day.command" "$DAY"

echo "Opened OBS and refreshed Zoom Presenter day: ${DAY}"
