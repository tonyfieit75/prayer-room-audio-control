#!/usr/bin/env bash
set -euo pipefail

python3 <<'PY'
import plistlib
import time
from pathlib import Path

prefs_path = Path.home() / "Library/Preferences/com.rogueamoeba.arkaudiod.plist"
devices_path = Path.home() / "Library/Application Support/Loopback/Devices.plist"
stamp = int(time.time())

def backup(path):
    target = path.with_name(f"{path.name}.no-mic-monitor-backup-{stamp}")
    target.write_bytes(path.read_bytes())
    return target

def channel_uids(model):
    return {c.get("uid") for c in model.get("channels", []) if c.get("uid")}

if not prefs_path.exists() or not devices_path.exists():
    raise SystemExit("Loopback configuration files were not found.")

prefs_backup = backup(prefs_path)
prefs = plistlib.loads(prefs_path.read_bytes())
service_engine = next(
    (d for d in prefs.get("virtual-devices", {}).values() if d.get("name") == "LC Service Send"),
    None,
)
if service_engine is None:
    raise SystemExit("LC Service Send was not found in the Loopback engine.")
removed_engine_players = len(service_engine.get("players", []))
service_engine.pop("players", None)
prefs_path.write_bytes(plistlib.dumps(prefs, fmt=plistlib.FMT_BINARY, sort_keys=False))

devices_backup = backup(devices_path)
devices = plistlib.loads(devices_path.read_bytes())
service_ui = next(
    (d for d in devices.get("modelItems", []) if d.get("name") == "LC Service Send"),
    None,
)
if service_ui is None:
    raise SystemExit("LC Service Send was not found in the Loopback UI configuration.")

submodels = service_ui.get("patchSubModels", [])
monitors = [m for m in submodels if m.get("className") == "LBMonitor"]
monitor_uids = {m.get("uid") for m in monitors if m.get("uid")}
monitor_channels = set().union(*(channel_uids(m) for m in monitors)) if monitors else set()

def is_monitor_model(model):
    if model.get("className") == "LBMonitor":
        return True
    if model.get("className") != "LBWire":
        return False
    return (
        model.get("sourceUID") in monitor_uids
        or model.get("targetUID") in monitor_uids
        or model.get("sourceUID") in monitor_channels
        or model.get("targetUID") in monitor_channels
    )

cleaned = [m for m in submodels if not is_monitor_model(m)]
removed_ui_models = len(submodels) - len(cleaned)
service_ui["patchSubModels"] = cleaned
service_ui["monitorsVisible"] = False
devices_path.write_bytes(plistlib.dumps(devices, fmt=plistlib.FMT_BINARY, sort_keys=False))

print(f"Removed {removed_engine_players} LC Service Send engine monitor(s).")
print(f"Removed {removed_ui_models} LC Service Send UI monitor/wire model(s).")
print(f"Engine backup: {prefs_backup}")
print(f"UI backup: {devices_backup}")
PY

pkill -x loopbackd >/dev/null 2>&1 || true
pkill -x arkaudiod >/dev/null 2>&1 || true
killall cfprefsd >/dev/null 2>&1 || true

echo "LC Service Send microphone self-monitor is off."
echo "LC Zoom Return monitoring was not changed."
