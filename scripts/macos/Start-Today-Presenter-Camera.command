#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
DAY="$("${SCRIPT_DIR}/Resolve-Presenter-Day.command" --day)"

"${SCRIPT_DIR}/Resolve-Presenter-Day.command"
exec "${SCRIPT_DIR}/Start-OBS-Presenter-Day-Camera.command" "$DAY"
