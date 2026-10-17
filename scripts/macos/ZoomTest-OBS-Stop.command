#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
"${SCRIPT_DIR}/Invoke-OBS-WebSocket-Recording.command" stop
"${SCRIPT_DIR}/Restore-Service-Playback-Normal.command" || true
