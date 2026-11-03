#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
STATE_FILE="${HOME}/Library/Application Support/Le Cri Du Soir/monitor-mode"

# Only verify the Zoom-return monitor when the room is intentionally in KRK
# Stereo mode. LC Service Send contains the live microphone and must never be
# monitored to Scarlett, or it creates local feedback and Zoom echo.
[ -f "$STATE_FILE" ] || exit 0
[ "$(tr -d '[:space:]' < "$STATE_FILE")" = "krk-stereo" ] || exit 0

if python3 - <<'PY'
import plistlib
from pathlib import Path

engine_path = Path.home() / "Library/Preferences/com.rogueamoeba.arkaudiod.plist"
ui_path = Path.home() / "Library/Application Support/Loopback/Devices.plist"

try:
    engine = plistlib.loads(engine_path.read_bytes())
    ui = plistlib.loads(ui_path.read_bytes())
except Exception:
    raise SystemExit(1)

zoom_return = next(
    (device for device in engine.get("virtual-devices", {}).values()
     if device.get("name") == "LC Zoom Return"),
    None,
)
service = next(
    (device for device in engine.get("virtual-devices", {}).values()
     if device.get("name") == "LC Service Send"),
    None,
)
program = next(
    (device for device in engine.get("virtual-devices", {}).values()
     if device.get("name") == "LC Program Record"),
    None,
)
engine_ok = bool(
    zoom_return and zoom_return.get("players")
    and service is not None and not service.get("players")
    and program is not None and not program.get("players")
)

ui_zoom_return = next(
    (device for device in ui.get("modelItems", [])
     if device.get("name") == "LC Zoom Return"),
    None,
)
ui_service = next(
    (device for device in ui.get("modelItems", [])
     if device.get("name") == "LC Service Send"),
    None,
)
ui_program = next(
    (device for device in ui.get("modelItems", [])
     if device.get("name") == "LC Program Record"),
    None,
)
monitors = [
    model for model in (ui_zoom_return or {}).get("patchSubModels", [])
    if model.get("className") == "LBMonitor"
]
forbidden_monitors = [
    model
    for device in (ui_service, ui_program)
    for model in (device or {}).get("patchSubModels", [])
    if model.get("className") == "LBMonitor"
]
ui_ok = (
    any(model.get("enabled", True) and not model.get("volumeMuted", False) for model in monitors)
    and not forbidden_monitors
)

raise SystemExit(0 if engine_ok and ui_ok else 1)
PY
then
  echo "Loopback KRK stereo preflight passed."
  exit 0
fi

echo "Loopback monitoring safety check failed; repairing safe stereo routes before service audio starts."
"${SCRIPT_DIR}/Repair-Loopback-Service-Route.command" >/dev/null
exec "${SCRIPT_DIR}/Switch-Loopback-Monitor-Mac.command" krk-stereo
