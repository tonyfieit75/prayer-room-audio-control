#!/usr/bin/env bash
set -euo pipefail

open -a zoom.us >/dev/null 2>&1 || open -a Zoom >/dev/null 2>&1 || true
echo "Opened Zoom."
