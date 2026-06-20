#!/usr/bin/env bash
set -euo pipefail

osascript -e 'tell application "VLC" to quit' >/dev/null 2>&1 || true
pkill -f "afplay .*Le Cri Du Soir/Background" >/dev/null 2>&1 || true
echo "Stopped VLC and local room background music."
