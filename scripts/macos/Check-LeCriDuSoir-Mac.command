#!/usr/bin/env bash
set -euo pipefail

echo "Le Cri Du Soir Mac readiness check"
echo

check_app() {
  local app_name="$1"
  local found=""

  if [ -d "/Applications/${app_name}.app" ]; then
    found="/Applications/${app_name}.app"
  elif [ -d "${HOME}/Applications/${app_name}.app" ]; then
    found="${HOME}/Applications/${app_name}.app"
  elif [ -d "${HOME}/Downloads/${app_name}.app" ]; then
    found="${HOME}/Downloads/${app_name}.app"
  elif [ -d "${HOME}/Library/Application Support/${app_name}/${app_name}.app" ]; then
    found="${HOME}/Library/Application Support/${app_name}/${app_name}.app"
  else
    found="$(mdfind "kMDItemKind == 'Application' && kMDItemDisplayName == '${app_name}'" | head -n 1 || true)"
  fi

  if [ -n "$found" ]; then
    echo "OK   ${app_name}: ${found}"
  else
    echo "MISS ${app_name}: not found by this check"
  fi
}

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
    if [ -d "${HOME}/Library/Application Support/${app_name}/${app_name}.app" ]; then
      found="${HOME}/Library/Application Support/${app_name}/${app_name}.app"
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

check_app "Focusrite Control"
check_any_app "Loopback" "Loopback"
check_any_app "OBS Studio" "OBS" "OBS Studio"
check_any_app "Zoom" "zoom.us" "Zoom"
check_app "WhatsApp"
check_app "VLC"
check_app "REAPER"
check_any_app "Stream Deck" "Elgato Stream Deck" "Stream Deck"

echo
echo "Audio devices reported by macOS:"
system_profiler SPAudioDataType 2>/dev/null || true

echo
echo "Manual confirmations still required:"
echo "- Focusrite Control sample rate is 48 kHz."
echo "- Scarlett 4i4 outputs 1/2 feed the Fosi amplifier."
echo "- Scarlett headphones work."
echo "- Loopback devices exist and are routed: LC Service Send, LC Zoom Return, LC WhatsApp Return."
echo "- Zoom mic is LC Service Send, speaker is LC Zoom Return, camera is OBS Virtual Camera."
echo "- OBS records Scarlett 4i4 USB directly and does not stream."
