#!/usr/bin/env bash
set -euo pipefail

LABEL="com.symless.synergy3"
PLIST="${HOME}/Library/LaunchAgents/${LABEL}.plist"
STATE_DIR="${HOME}/Library/Application Support/Le Cri Du Soir/synergy"
DISABLED_FILE="${STATE_DIR}/disabled"

mkdir -p "$STATE_DIR"
[ ! -f "$DISABLED_FILE" ] || exit 0
[ -x /Applications/Synergy.app/Contents/MacOS/synergy-service ] || exit 1

if ! launchctl print "gui/$(id -u)/${LABEL}" >/dev/null 2>&1; then
  [ -f "$PLIST" ] && launchctl bootstrap "gui/$(id -u)" "$PLIST" >/dev/null 2>&1 || true
fi
if ! pgrep -x synergy-service >/dev/null 2>&1; then
  launchctl kickstart -k "gui/$(id -u)/${LABEL}" >/dev/null 2>&1 || true
fi

if ! pgrep -x synergy-core >/dev/null 2>&1; then
  open -gja /Applications/Synergy.app >/dev/null 2>&1 || true
fi

