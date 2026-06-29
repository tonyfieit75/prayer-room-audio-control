#!/usr/bin/env bash
set -euo pipefail

echo "Starting Le Cri Du Soir Home Office Mac apps"
echo

open_app() {
  local label="$1"
  shift

  for app_name in "$@"; do
    if [ -d "/Applications/${app_name}.app" ]; then
      open "/Applications/${app_name}.app" >/dev/null 2>&1 || true
      echo "Opened ${label}: /Applications/${app_name}.app"
      return 0
    fi
    if [ -d "${HOME}/Applications/${app_name}.app" ]; then
      open "${HOME}/Applications/${app_name}.app" >/dev/null 2>&1 || true
      echo "Opened ${label}: ${HOME}/Applications/${app_name}.app"
      return 0
    fi
    if [ -d "${HOME}/Downloads/${app_name}.app" ]; then
      open "${HOME}/Downloads/${app_name}.app" >/dev/null 2>&1 || true
      echo "Opened ${label}: ${HOME}/Downloads/${app_name}.app"
      return 0
    fi
    if open -a "$app_name" >/dev/null 2>&1; then
      echo "Opened ${label} with app name: ${app_name}"
      return 0
    fi
  done

  echo "Could not open ${label}. Open it manually if installed."
  return 0
}

open_app "Focusrite Control 2" "Focusrite Control 2" "Focusrite Control"
open_app "Loopback" "Loopback"
open_app "OBS Studio" "OBS" "OBS Studio"
open_app "Zoom" "zoom.us" "Zoom"
open_app "VLC" "VLC"
open_app "REAPER" "REAPER"
open_app "Stream Deck" "Elgato Stream Deck" "Stream Deck"

echo
echo "Home-office physical setup:"
echo "- SM7dB -> Scarlett Solo 4th Gen -> Mac."
echo "- Shure SRH440A headphones connected to Scarlett Solo headphone output."
echo "- One KRK connects directly to Scarlett Solo Line Output 1 / Left with a balanced 1/4-inch TRS cable."
echo "- Do not route the KRK through the Fosi amplifier."
echo
echo "Zoom modes:"
echo "- Voice only: Zoom mic = Scarlett Solo, Zoom speaker = LC Zoom Return or Scarlett Solo/headphones."
echo "- Voice + music: Zoom mic = LC Service Send, Zoom speaker = LC Zoom Return."
echo
echo "Safety:"
echo "- Keep the KRK off or muted while the microphone is live."
echo "- Use the SRH440A headphones for live Zoom monitoring."
echo "- Do not include Zoom return audio in the Zoom microphone feed."
echo "- Use Mac .command launchers, not Windows .bat files."
