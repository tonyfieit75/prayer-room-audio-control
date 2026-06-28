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
echo "- Headphones connected to Scarlett Solo."
echo "- One KRK connected directly to Scarlett Solo line output L."
echo "- Do not route the KRK through the Fosi amplifier."
echo
echo "Zoom modes:"
echo "- Voice only: Zoom mic = Scarlett Solo, Zoom speaker = Scarlett Solo/headphones."
echo "- Voice + music: Zoom mic = LC Service Send, Zoom speaker = LC Zoom Return."
echo "- If LCS devices are visible, LCS Zoom Mic + Program and LCS Zoom Return are also valid."
echo
echo "Safety:"
echo "- Keep the KRK off or muted while the microphone is live."
echo "- Do not include Zoom return audio in the Zoom microphone feed."
echo "- Use Mac .command launchers, not Windows .bat files."
