#!/usr/bin/env bash
set -euo pipefail

script_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

echo "Configuring Le Cri Du Soir Home Office Mac setup"
echo
echo "This will:"
echo "- Back up current Loopback/OBS/Reaper/Zoom settings."
echo "- Create/update Loopback LCS home-office devices."
echo "- Point OBS Prayer Room audio to Scarlett Solo 4th Gen."
echo "- Restart Loopback audio helpers so macOS sees the new LCS devices."
echo
echo "The KRK monitor validation will remain pending until the KRK is connected."
echo

"${script_dir}/Backup-HomeOffice-Settings.command"

pkill -x Loopback >/dev/null 2>&1 || true
pkill -x loopbackd >/dev/null 2>&1 || true
pkill -x arkaudiod >/dev/null 2>&1 || true
killall cfprefsd >/dev/null 2>&1 || true

swift "${script_dir}/Configure-Loopback-HomeOffice.swift"
swift "${script_dir}/Install-OBS-HomeOffice-Mac.swift"

pkill -x loopbackd >/dev/null 2>&1 || true
pkill -x arkaudiod >/dev/null 2>&1 || true
open -a Loopback >/dev/null 2>&1 || true

echo
echo "Home-office automation finished."
echo
echo "Set Zoom manually:"
echo "- Voice only: Microphone = Scarlett Solo 4th Gen; Speaker = Scarlett Solo 4th Gen/headphones."
echo "- Voice + music: Microphone = LC Service Send; Speaker = LC Zoom Return."
echo "- If the LCS devices are visible in Zoom, LCS Zoom Mic + Program and LCS Zoom Return are also valid."
echo
echo "If Zoom was already open, quit and reopen Zoom before selecting the new LCS devices."
echo "Do a short OBS recording before trusting the setup live."
