#!/usr/bin/env bash
set -euo pipefail

MODE="${1:-}"
case "$MODE" in
  headphones|krk|krk-stereo) ;;
  *)
    echo "Usage: Switch-Loopback-Monitor-Mac.command headphones|krk|krk-stereo"
    exit 1
    ;;
esac

STATE_DIR="${HOME}/Library/Application Support/Le Cri Du Soir"
STATE_FILE="${STATE_DIR}/monitor-mode"
mkdir -p "$STATE_DIR"

python3 - "$MODE" "$STATE_FILE" <<'PY'
import plistlib
import copy
import sys
import time
import uuid
from pathlib import Path

mode = sys.argv[1]
state_file = Path(sys.argv[2])
prefs_path = Path.home() / "Library/Preferences/com.rogueamoeba.arkaudiod.plist"
devices_path = Path.home() / "Library/Application Support/Loopback/Devices.plist"

stereo_map = {
    "input": False,
    "mappings": [
        {"dst": 1, "mc": 1, "src": 1},
        {"dst": 2, "mc": 1, "src": 2},
    ],
}

krk_mono_left_map = {
    "input": False,
    "mappings": [
        {"dst": 1, "mc": 1, "src": 1},
        {"dst": 1, "mc": 1, "src": 2},
    ],
}

selected_map = stereo_map if mode in ("headphones", "krk-stereo") else krk_mono_left_map
stamp = int(time.time())

def backup(path):
    if path.exists():
        target = path.with_name(f"{path.name}.monitor-backup-{stamp}")
        target.write_bytes(path.read_bytes())
        return target
    return None

def channel_uid(model, value):
    for channel in model.get("channels", []):
        if int(channel.get("value", 0)) == value:
            return channel.get("uid")
    return None

def rewire_ui_model():
    if not devices_path.exists():
        return None

    backup_path = backup(devices_path)
    root = plistlib.loads(devices_path.read_bytes())
    items = root.get("modelItems", [])

    monitor_template = None
    for item in items:
        if item.get("name") == "LC Zoom Return":
            monitor_template = next((m for m in item.get("patchSubModels", []) if m.get("className") == "LBMonitor"), None)
            break

    for item in items:
        item_name = item.get("name")
        if item_name not in ("LC Zoom Return", "LC Service Send"):
            continue

        item["enabled"] = True
        item["volumeMuted"] = False
        submodels = item.get("patchSubModels", [])
        output = next((m for m in submodels if m.get("className") == "LBOutputGroup"), None)
        monitor = next((m for m in submodels if m.get("className") == "LBMonitor"), None)
        if item_name == "LC Service Send" and mode == "krk-stereo" and monitor is None and monitor_template is not None:
            monitor = copy.deepcopy(monitor_template)
            monitor["uid"] = str(uuid.uuid4()).upper()
            for channel in monitor.get("channels", []):
                channel["uid"] = str(uuid.uuid4()).upper()
            submodels.append(monitor)
        if not output or not monitor:
            continue

        output_left = channel_uid(output, 1)
        output_right = channel_uid(output, 2)
        monitor_left = channel_uid(monitor, 1)
        monitor_right = channel_uid(monitor, 2)
        monitor_targets = {uid for uid in (monitor_left, monitor_right) if uid}

        item["patchSubModels"] = [
            model for model in submodels
            if not (
                model.get("className") == "LBWire"
                and model.get("targetUID") in monitor_targets
            )
        ]

        def wire(source, target):
            if not source or not target:
                return
            item["patchSubModels"].append({
                "className": "LBWire",
                "sourceUID": source,
                "targetUID": target,
                "uid": str(uuid.uuid4()).upper(),
            })

        if item_name == "LC Service Send" and mode != "krk-stereo":
            monitor["enabled"] = False
            continue

        monitor["enabled"] = True
        if mode in ("headphones", "krk-stereo"):
            wire(output_left, monitor_left)
            wire(output_right, monitor_right)
        else:
            wire(output_left, monitor_left)
            wire(output_right, monitor_left)

    devices_path.write_bytes(plistlib.dumps(root, fmt=plistlib.FMT_BINARY, sort_keys=False))
    return backup_path

if not prefs_path.exists():
    raise SystemExit(f"Loopback engine preferences not found: {prefs_path}")

prefs_backup = backup(prefs_path)
root = plistlib.loads(prefs_path.read_bytes())
found = False

zoom_return = next((device for device in root.get("virtual-devices", {}).values() if device.get("name") == "LC Zoom Return"), None)
zoom_player = copy.deepcopy((zoom_return or {}).get("players", [None])[0]) if (zoom_return or {}).get("players") else None

for device in root.get("virtual-devices", {}).values():
    name = device.get("name")
    if name not in ("LC Zoom Return", "LC Service Send"):
        continue
    if name == "LC Service Send":
        if mode == "krk-stereo" and not device.get("players") and zoom_player:
            zoom_player["uid"] = str(uuid.uuid4()).upper()
            device["players"] = [zoom_player]
        elif mode != "krk-stereo":
            device.pop("players", None)
    for player in device.get("players", []):
        player["map"] = selected_map
    if name == "LC Zoom Return":
        found = True

if not found:
    raise SystemExit("Could not find Loopback device: LC Zoom Return")

prefs_path.write_bytes(plistlib.dumps(root, fmt=plistlib.FMT_BINARY, sort_keys=False))
ui_backup = rewire_ui_model()
state_file.write_text(mode + "\n", encoding="utf-8")

print(f"Monitor mode set to: {mode}")
print(f"Loopback engine backup: {prefs_backup}")
if ui_backup:
    print(f"Loopback UI backup: {ui_backup}")
print(f"Monitor mode file: {state_file}")
PY

pkill -x loopbackd >/dev/null 2>&1 || true
pkill -x arkaudiod >/dev/null 2>&1 || true
killall cfprefsd >/dev/null 2>&1 || true

if [ "$MODE" = "headphones" ]; then
  echo "Monitoring: Shure SRH440A headphones / Scarlett stereo outputs 1-2."
elif [ "$MODE" = "krk-stereo" ]; then
  echo "Monitoring: KRK stereo pair on Scarlett Solo Line Outputs 1-2."
  echo "Left KRK: Output 1 / Left. Right KRK: Output 2 / Right."
  echo "Keep both KRK levels matched and avoid open-mic speaker feedback."
else
  echo "Monitoring: KRK mono on Scarlett Solo Line Output 1 / Left."
  echo "Keep KRK volume low and avoid using it with a live open microphone."
fi
