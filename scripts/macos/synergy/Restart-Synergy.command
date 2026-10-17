#!/usr/bin/env bash
set -euo pipefail

LABEL="com.symless.synergy3"
PLIST="${HOME}/Library/LaunchAgents/${LABEL}.plist"
STATE_DIR="${HOME}/Library/Application Support/Le Cri Du Soir/synergy"
mkdir -p "$STATE_DIR"
rm -f "${STATE_DIR}/disabled"

launchctl bootout "gui/$(id -u)/${LABEL}" >/dev/null 2>&1 || true
killall synergy-core synergy-tray synergy-service Synergy >/dev/null 2>&1 || true
sleep 1

if [ -f "$PLIST" ]; then
  launchctl bootstrap "gui/$(id -u)" "$PLIST" >/dev/null 2>&1 || true
fi
launchctl kickstart -k "gui/$(id -u)/${LABEL}" >/dev/null 2>&1 || true
open -gja /Applications/Synergy.app >/dev/null 2>&1 || true
echo "Synergy service restarted; automatic monitoring is enabled."
