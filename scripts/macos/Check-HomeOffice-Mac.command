#!/usr/bin/env bash
set -euo pipefail

echo "Le Cri Du Soir Home Office Mac readiness check"
echo

check_any_app() {
  local label="$1"
  shift

  local found=""
  for app_name in "$@"; do
    if [ -d "/Applications/${app_name}.app" ]; then
      found="/Applications/${app_name}.app"
      break
    fi
    if [ -d "${HOME}/Applications/${app_name}.app" ]; then
      found="${HOME}/Applications/${app_name}.app"
      break
    fi
    if [ -d "${HOME}/Downloads/${app_name}.app" ]; then
      found="${HOME}/Downloads/${app_name}.app"
      break
    fi
    found="$(mdfind "kMDItemKind == 'Application' && kMDItemDisplayName == '${app_name}'" | head -n 1 || true)"
    if [ -n "$found" ]; then
      break
    fi
  done

  if [ -n "$found" ]; then
    echo "OK   ${label}: ${found}"
  else
    echo "MISS ${label}: not found by this check"
  fi
}

check_any_app "Focusrite Control" "Focusrite Control 2" "Focusrite Control"
check_any_app "Loopback" "Loopback"
check_any_app "OBS Studio" "OBS" "OBS Studio"
check_any_app "Zoom" "zoom.us" "Zoom"
check_any_app "VLC" "VLC"
check_any_app "REAPER" "REAPER"
check_any_app "Stream Deck" "Elgato Stream Deck" "Stream Deck"

echo
echo "Audio devices reported by macOS:"
audio_report="$(system_profiler SPAudioDataType 2>/dev/null || true)"
printf '%s\n' "$audio_report"

echo
if printf '%s\n' "$audio_report" | grep -qi "Scarlett.*Solo"; then
  echo "OK   Scarlett Solo appears in the macOS audio report."
else
  echo "CHECK Scarlett Solo was not found by this text check. Confirm the exact macOS device name manually."
fi

echo
echo "Manual home-office confirmations:"
echo "- Scarlett Solo sample rate is 48 kHz."
echo "- SM7dB 48V phantom power is on when using the built-in preamp."
echo "- SM7dB is centered mono in OBS/Reaper recordings."
echo "- Zoom voice-only mode can use Scarlett Solo directly."
echo "- Zoom voice + music mode uses LC Service Send."
echo "- Shure SRH440A headphones are plugged into Scarlett Solo for monitoring."
echo "- Zoom return audio is not included in the Zoom mic feed."
echo "- KRK is off or muted while the microphone is live."
echo "- Elgato and iRig Stream are not active in this setup."
echo "- Stream Deck buttons point to .command files, not .bat files."
