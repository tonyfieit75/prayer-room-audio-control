#!/usr/bin/env bash
set -euo pipefail

script_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
DAY_NUMBER="$(date +%u)"

case "$DAY_NUMBER" in
  1) DAY="lundi" ;;
  2) DAY="mardi" ;;
  3) DAY="mercredi" ;;
  4) DAY="jeudi" ;;
  5) DAY="vendredi" ;;
  *)
    DAY="lundi"
    echo "Today is not Monday-Friday. Defaulting Zoom presenter to lundi."
    ;;
esac

echo "Configuring Le Cri Du Soir Home Office Mac setup"
echo
echo "This will:"
echo "- Back up current Loopback/OBS/Reaper/Zoom settings."
echo "- Repair the visible Loopback LC home-office devices."
echo "- Point OBS Prayer Room audio to LC Program Record."
echo "- Restart Loopback audio helpers so macOS sees the repaired LC devices."
echo
echo "The KRK monitor validation will remain pending until the KRK is connected."
echo

"${script_dir}/Backup-HomeOffice-Settings.command"

LOOPBACK_WAS_OPEN=0
if pgrep -x Loopback >/dev/null 2>&1; then
  LOOPBACK_WAS_OPEN=1
fi

pkill -x loopbackd >/dev/null 2>&1 || true
pkill -x arkaudiod >/dev/null 2>&1 || true
killall cfprefsd >/dev/null 2>&1 || true

swift "${script_dir}/Configure-Loopback-HomeOffice.swift"
MONITOR_MODE_FILE="${HOME}/Library/Application Support/Le Cri Du Soir/monitor-mode"
MONITOR_MODE="headphones"
if [ -f "$MONITOR_MODE_FILE" ]; then
  MONITOR_MODE="$(tr -d '[:space:]' < "$MONITOR_MODE_FILE" 2>/dev/null || echo headphones)"
fi
case "$MONITOR_MODE" in
  headphones|krk) ;;
  *) MONITOR_MODE="headphones" ;;
esac
"${script_dir}/Switch-Loopback-Monitor-Mac.command" "$MONITOR_MODE"
swift "${script_dir}/Install-OBS-HomeOffice-Mac.swift"
swift "${script_dir}/Install-OBS-ZoomScenes-Mac.swift" --scene "Zoom Presenter" --presenter-day "$DAY"
"${script_dir}/Configure-OBS-WebSocket-Mac.command"
"${script_dir}/Configure-REAPER-HomeOffice-Mac.command"

pkill -x loopbackd >/dev/null 2>&1 || true
pkill -x arkaudiod >/dev/null 2>&1 || true
if [ "$LOOPBACK_WAS_OPEN" -eq 1 ] || pgrep -x Loopback >/dev/null 2>&1; then
  echo "Loopback is already open; leaving it open."
else
  open -a Loopback >/dev/null 2>&1 || true
fi

echo
echo "Home-office automation finished."
echo
echo "Set Zoom manually:"
echo "- Voice only: Microphone = Scarlett Solo 4th Gen; Speaker = LC Zoom Return or Scarlett Solo/headphones."
echo "- Voice + music: Microphone = LC Service Send; Speaker = LC Zoom Return."
echo "- OBS recording/mixer: LC Program Record."
echo "- Monitoring: Shure SRH440A headphones plugged into Scarlett Solo."
echo
echo "If Zoom was already open, quit and reopen Zoom before selecting the repaired LC devices."
echo "Do a short OBS recording before trusting the setup live."
