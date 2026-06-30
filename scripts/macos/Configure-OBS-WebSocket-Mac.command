#!/usr/bin/env bash
set -euo pipefail

CONFIG_DIR="${HOME}/Library/Application Support/obs-studio/plugin_config/obs-websocket"
CONFIG_FILE="${CONFIG_DIR}/config.json"

mkdir -p "${CONFIG_DIR}"

python3 <<'PY'
import json
from pathlib import Path

config_file = Path.home() / "Library/Application Support/obs-studio/plugin_config/obs-websocket/config.json"
config_file.parent.mkdir(parents=True, exist_ok=True)

if config_file.exists():
    try:
        config = json.loads(config_file.read_text(encoding="utf-8"))
    except Exception:
        config = {}
else:
    config = {}

config.setdefault("alerts_enabled", False)
config.setdefault("first_load", False)
config.setdefault("server_port", 4455)
config.setdefault("auth_required", True)
config.setdefault("server_password", "LeCriDuSoirLocalOBS")
config["server_enabled"] = True

config_file.write_text(json.dumps(config, indent=2, sort_keys=True) + "\n", encoding="utf-8")
print(f"OBS WebSocket enabled on port {config['server_port']} with authentication {'on' if config.get('auth_required') else 'off'}.")
PY
