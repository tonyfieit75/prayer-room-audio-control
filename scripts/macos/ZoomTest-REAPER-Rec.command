#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
PROJECT_FILE="${HOME}/Movies/Le Cri Du Soir REAPER Backups/Le Cri Du Soir Backup.RPP"

"${SCRIPT_DIR}/Configure-REAPER-HomeOffice-Mac.command"

open -a REAPER "$PROJECT_FILE" >/dev/null 2>&1 || true
sleep 3

osascript <<'APPLESCRIPT' >/dev/null 2>&1 || true
tell application "REAPER" to activate
delay 1
tell application "System Events"
  keystroke "r" using command down
end tell
APPLESCRIPT

echo "Requested REAPER backup recording start using LC Program Record."
