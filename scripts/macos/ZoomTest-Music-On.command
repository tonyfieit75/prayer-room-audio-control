#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
ZOOM_MUSIC_VOLUME="${ZOOM_MUSIC_VOLUME:-20}" "${SCRIPT_DIR}/Open-ZoomBackgroundMusic-Hidden.command"

echo "Music restarted at normal background level."
