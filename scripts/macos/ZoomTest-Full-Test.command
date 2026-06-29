#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
REPO_ROOT="$(cd "${SCRIPT_DIR}/../.." && pwd)"

"${SCRIPT_DIR}/Check-HomeOffice-Mac.command"
echo
echo "Loopback summary:"
(cd "$REPO_ROOT" && swift scripts/macos/Summarize-LoopbackDevices.swift || true)
echo
echo "OBS Zoom scene assets:"
test -f "${REPO_ROOT}/assets/zoom-countdown.html" && echo "OK   assets/zoom-countdown.html"
test -f "${REPO_ROOT}/assets/zoom/background/Sound_Background_Music.mp3" && echo "OK   zoom background music"
for day in lundi mardi mercredi jeudi vendredi; do
  test -f "${REPO_ROOT}/assets/zoom/presenters/${day}.png" && echo "OK   assets/zoom/presenters/${day}.png"
done
echo
echo "Manual Zoom check:"
echo "- Camera: OBS Virtual Camera"
echo "- Microphone: LC Service Send"
echo "- Speaker: LC Zoom Return"
echo "- Original Sound/Music mode: On when music is tested"
