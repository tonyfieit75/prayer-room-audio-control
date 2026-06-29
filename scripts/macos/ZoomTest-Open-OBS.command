#!/usr/bin/env bash
set -euo pipefail

open -a OBS >/dev/null 2>&1 || open -a "OBS Studio" >/dev/null 2>&1 || true
echo "Opened OBS."
