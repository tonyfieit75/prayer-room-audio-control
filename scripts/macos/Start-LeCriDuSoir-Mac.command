#!/usr/bin/env bash
set -euo pipefail

echo "Starting Le Cri Du Soir Mac service apps"
echo

open_app() {
  local label="$1"
  shift

  for app_name in "$@"; do
    if [ -d "${HOME}/Downloads/${app_name}.app" ]; then
      open "${HOME}/Downloads/${app_name}.app" >/dev/null 2>&1 || true
      echo "Opened ${label}: ${HOME}/Downloads/${app_name}.app"
      return 0
    fi
    if [ -d "${HOME}/Library/Application Support/${app_name}/${app_name}.app" ]; then
      open "${HOME}/Library/Application Support/${app_name}/${app_name}.app" >/dev/null 2>&1 || true
      echo "Opened ${label}: ${HOME}/Library/Application Support/${app_name}/${app_name}.app"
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

open_app "Focusrite Control" "Focusrite Control"
open_app "Loopback" "Loopback"
open_app "OBS Studio" "OBS" "OBS Studio"
open_app "Zoom" "zoom.us" "Zoom"
open_app "WhatsApp" "WhatsApp"
open_app "VLC" "VLC"
open_app "REAPER" "REAPER"
open_app "Stream Deck" "Elgato Stream Deck" "Stream Deck"

echo
echo "After apps open, verify:"
echo "- Loopback LC devices are active."
echo "- Zoom mic: LC Service Send."
echo "- Zoom speaker: LC Zoom Return."
echo "- Zoom camera: OBS Virtual Camera."
echo "- Presenter Today: scripts/macos/Start-Today-Presenter-Camera.command."
echo "- OBS audio source: Scarlett 4i4 USB."
echo "- WhatsApp speaker: LC WhatsApp Return."
echo "- Fosi amplifier volume is low before testing ceiling speakers."
