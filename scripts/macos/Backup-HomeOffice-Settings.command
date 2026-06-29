#!/usr/bin/env bash
set -euo pipefail

script_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
repo_root="$(cd "${script_dir}/../.." && pwd)"
stamp="$(date +%Y%m%d-%H%M%S)"
backup_root="${repo_root}/local-backups/home-office-${stamp}"

mkdir -p "${backup_root}"
mkdir -p "${backup_root}/preferences"
mkdir -p "${backup_root}/obs-studio"
mkdir -p "${backup_root}/reaper"
mkdir -p "${backup_root}/zoom"

copy_if_exists() {
  local source_path="$1"
  local dest_dir="$2"

  if [ -e "${source_path}" ]; then
    ditto "${source_path}" "${dest_dir}/$(basename "${source_path}")"
    echo "Backed up: ${source_path}"
  else
    echo "Missing, skipped: ${source_path}"
  fi
}

capture() {
  local label="$1"
  shift
  echo "Capturing: ${label}"
  "$@" > "${backup_root}/${label}.txt" 2>&1 || true
}

capture "system-profiler-audio" system_profiler SPAudioDataType
capture "coreaudio-devices" swift "${script_dir}/List-CoreAudioDevices.swift"
capture "loopback-summary-before" swift "${script_dir}/Summarize-LoopbackDevices.swift"

copy_if_exists "${HOME}/Library/Preferences/com.rogueamoeba.arkaudiod.plist" "${backup_root}/preferences"
copy_if_exists "${HOME}/Library/Preferences/com.rogueamoeba.loopbackd.plist" "${backup_root}/preferences"
copy_if_exists "${HOME}/Library/Preferences/us.zoom.xos.plist" "${backup_root}/preferences"
copy_if_exists "${HOME}/Library/Preferences/com.cockos.reaper.plist" "${backup_root}/preferences"

copy_if_exists "${HOME}/Library/Application Support/obs-studio/basic" "${backup_root}/obs-studio"
copy_if_exists "${HOME}/Library/Application Support/obs-studio/global.ini" "${backup_root}/obs-studio"
copy_if_exists "${HOME}/Library/Application Support/obs-studio/user.ini" "${backup_root}/obs-studio"
copy_if_exists "${HOME}/Library/Application Support/obs-studio/plugin_config/obs-websocket" "${backup_root}/obs-studio"

copy_if_exists "${HOME}/Library/Application Support/REAPER/reaper.ini" "${backup_root}/reaper"
copy_if_exists "${HOME}/Library/Application Support/REAPER/reaper-kb.ini" "${backup_root}/reaper"
copy_if_exists "${HOME}/Library/Application Support/REAPER/reaper-extstate.ini" "${backup_root}/reaper"
copy_if_exists "${HOME}/Library/Application Support/REAPER/ProjectTemplates" "${backup_root}/reaper"
copy_if_exists "${HOME}/Library/Application Support/REAPER/TrackTemplates" "${backup_root}/reaper"

copy_if_exists "${HOME}/Library/Application Support/zoom.us" "${backup_root}/zoom"

cat > "${backup_root}/README.txt" <<EOF
Le Cri Du Soir home-office backup
Created: ${stamp}

This backup was created before applying home-office Mac audio changes.

Primary target setup:
- Shure SM7dB
- Focusrite Scarlett Solo 4th Gen
- Loopback LC virtual devices repaired for Scarlett Solo
- OBS centered mono microphone source
- Reaper backup recording

KRK monitor test is pending until the KRK is connected.
EOF

echo
echo "Home-office backup complete:"
echo "${backup_root}"
