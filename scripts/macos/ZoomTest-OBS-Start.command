#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
"${SCRIPT_DIR}/Set-OBS-Input-Monitoring-Off.command" || true
"${SCRIPT_DIR}/Set-Loopback-Mic-State.command" live || true
"${SCRIPT_DIR}/Invoke-OBS-WebSocket-Recording.command" start
