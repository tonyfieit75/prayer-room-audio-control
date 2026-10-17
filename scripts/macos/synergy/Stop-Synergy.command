#!/usr/bin/env bash
set -euo pipefail

LABEL="com.symless.synergy3"
STATE_DIR="${HOME}/Library/Application Support/Le Cri Du Soir/synergy"
mkdir -p "$STATE_DIR"
touch "${STATE_DIR}/disabled"

launchctl bootout "gui/$(id -u)/${LABEL}" >/dev/null 2>&1 || true
killall synergy-core synergy-tray synergy-service Synergy >/dev/null 2>&1 || true
echo "Synergy service stopped; automatic restart is paused."
