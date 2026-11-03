#!/usr/bin/env bash
set -euo pipefail

python3 <<'PY'
import json
import plistlib
import time
import uuid
from pathlib import Path

MIC_INPUT_CHANNEL = 2
MIC_GAIN = 1.0
ZOOM_RETURN_GAIN = 0.8

prefs_path = Path.home() / "Library/Preferences/com.rogueamoeba.arkaudiod.plist"
devices_path = Path.home() / "Library/Application Support/Loopback/Devices.plist"
known_good_path = Path.home() / "Library/Preferences/com.rogueamoeba.arkaudiod.plist.monitor-backup-1788128674"
stamp = int(time.time())

def backup(path, label):
    if not path.exists():
        return None
    backup_path = path.with_name(f"{path.name}.{label}-backup-{stamp}")
    backup_path.write_bytes(path.read_bytes())
    return backup_path

def plist_load(path):
    return plistlib.loads(path.read_bytes())

def plist_save(path, root):
    path.write_bytes(plistlib.dumps(root, fmt=plistlib.FMT_BINARY, sort_keys=False))

def parse_dref(value):
    try:
        return json.loads(value or "{}")
    except Exception:
        return {}

def compact_json(value):
    return json.dumps(value, separators=(",", ":"), sort_keys=True)

def source(dref, input_map, prefs=None, enabled=True, volume=1.0):
    return {
        "dref": dref,
        "ex": enabled,
        "map": input_map,
        "mm": "never",
        "prefs": prefs or [],
        "uid": str(uuid.uuid4()).upper(),
        "v": volume,
        "vn": 1,
    }

def output_dref(uid):
    return compact_json({"i": False, "od": True, "uid": uid})

def app_source(bundle_id, name):
    return source(
        compact_json({"i": False, "od": True}),
        {
            "input": True,
            "mappings": [
                {"dst": 1, "mc": 1, "src": "left"},
                {"dst": 2, "mc": 1, "src": "right"},
            ],
        },
        prefs=[compact_json({"bid": bundle_id, "h": False, "n": name})],
        enabled=True,
        volume=1.0,
    )

def mono_mic_map():
    return {
        "input": True,
        "mappings": [
            {"dst": 1, "mc": 1, "src": MIC_INPUT_CHANNEL},
            {"dst": 2, "mc": 1, "src": MIC_INPUT_CHANNEL},
        ],
    }

def stereo_input_map():
    return {
        "input": True,
        "mappings": [
            {"dst": 1, "mc": 1, "src": 1},
            {"dst": 2, "mc": 1, "src": 2},
        ],
    }

def is_scarlett_ref(ref):
    return (
        bool(ref.get("i"))
        and "scarlett solo" in str(ref.get("n", "")).lower()
        and "focusrite" in str(ref.get("m", "")).lower()
    )

def find_device(virtual_devices, name):
    for uid, device in virtual_devices.items():
        if isinstance(device, dict) and device.get("name") == name:
            return uid, device
    raise SystemExit(f"Missing Loopback device: {name}")

def find_scarlett_dref(*roots):
    for root in roots:
        for device in root.get("virtual-devices", {}).values():
            if not isinstance(device, dict):
                continue
            for item in device.get("sources", []):
                if not isinstance(item, dict):
                    continue
                ref = parse_dref(item.get("dref"))
                if is_scarlett_ref(ref):
                    return item.get("dref")
    raise SystemExit("Could not find Scarlett Solo input reference in Loopback preferences.")

def repair_engine():
    if not prefs_path.exists():
        raise SystemExit(f"Loopback engine preferences not found: {prefs_path}")

    root = plist_load(prefs_path)
    backup_root = plist_load(known_good_path) if known_good_path.exists() else root
    virtual_devices = root.setdefault("virtual-devices", {})

    service_uid, service = find_device(virtual_devices, "LC Service Send")
    record_uid, record = find_device(virtual_devices, "LC Program Record")
    zoom_uid, zoom_return = find_device(virtual_devices, "LC Zoom Return")
    scarlett_dref = find_scarlett_dref(root, backup_root)

    service.update({
        "hidden": False,
        "sample-rate": 48000,
        "sources": [
            source(scarlett_dref, mono_mic_map(), volume=MIC_GAIN),
            source(output_dref(service_uid), stereo_input_map(), volume=1.0),
        ],
    })
    # Send/record buses must never be monitored locally. Monitoring either bus
    # feeds the live microphone back to the Scarlett speakers/headphones.
    service.pop("players", None)

    record.update({
        "hidden": False,
        "sample-rate": 48000,
        "sources": [
            source(scarlett_dref, mono_mic_map(), volume=MIC_GAIN),
            app_source("com.google.Chrome", "Google Chrome"),
            app_source("us.zoom.xos", "zoom.us"),
            source(output_dref(service_uid), stereo_input_map(), volume=1.0),
            source(output_dref(zoom_uid), stereo_input_map(), volume=ZOOM_RETURN_GAIN),
        ],
    })
    record.pop("players", None)

    zoom_return.update({
        "hidden": False,
        "sample-rate": 48000,
    })
    if not zoom_return.get("sources"):
        zoom_return["sources"] = [source(output_dref(zoom_uid), stereo_input_map(), volume=ZOOM_RETURN_GAIN)]

    backup_path = backup(prefs_path, "service-route")
    plist_save(prefs_path, root)
    return backup_path

def channel_uid(model, value):
    for channel in model.get("channels", []):
        if channel.get("value") == value:
            return channel.get("uid")
    return None

def source_channel_uids(model):
    return {channel.get("uid") for channel in model.get("channels", []) if channel.get("uid")}

def wire(source_uid, target_uid):
    return {
        "className": "LBWire",
        "sourceUID": source_uid,
        "targetUID": target_uid,
        "uid": str(uuid.uuid4()).upper(),
    }

def is_vlc_source(model):
    return model.get("className") == "LBSourceApplication" and model.get("bundleID") == "org.videolan.vlc"

def is_chrome_or_zoom_source(model):
    return model.get("className") == "LBSourceApplication" and model.get("bundleID") in {"com.google.Chrome", "us.zoom.xos"}

def rewire_ui_mic_to_input_2(item):
    submodels = item.get("patchSubModels", [])
    source_model = next((model for model in submodels if model.get("className") == "LBSourceAudioDevice"), None)
    output_model = next((model for model in submodels if model.get("className") == "LBOutputGroup"), None)
    if not source_model or not output_model:
        return

    mic_uid = channel_uid(source_model, MIC_INPUT_CHANNEL)
    output_left = channel_uid(output_model, 1)
    output_right = channel_uid(output_model, 2)
    if not mic_uid or not output_left or not output_right:
        return

    mic_source_uids = source_channel_uids(source_model)
    item["patchSubModels"] = [
        model for model in submodels
        if not (
            model.get("className") == "LBWire"
            and model.get("sourceUID") in mic_source_uids
        )
    ]
    item["patchSubModels"].append(wire(mic_uid, output_left))
    item["patchSubModels"].append(wire(mic_uid, output_right))

def remove_ui_monitors(item):
    submodels = item.get("patchSubModels", [])
    monitors = [model for model in submodels if model.get("className") == "LBMonitor"]
    monitor_uids = {model.get("uid") for model in monitors if model.get("uid")}
    monitor_channels = {
        channel.get("uid")
        for model in monitors
        for channel in model.get("channels", [])
        if channel.get("uid")
    }
    item["patchSubModels"] = [
        model for model in submodels
        if not (
            model.get("className") == "LBMonitor"
            or (
                model.get("className") == "LBWire"
                and (
                    model.get("sourceUID") in monitor_uids
                    or model.get("targetUID") in monitor_uids
                    or model.get("sourceUID") in monitor_channels
                    or model.get("targetUID") in monitor_channels
                )
            )
        )
    ]
    item["monitorsVisible"] = False

def repair_ui_model():
    if not devices_path.exists():
        return None

    root = plist_load(devices_path)
    for item in root.get("modelItems", []):
        if item.get("name") not in {"LC Service Send", "LC Program Record", "LC Zoom Return"}:
            continue

        item["enabled"] = True
        item["volumeMuted"] = False
        item["volumeLevel"] = 100

        for model in item.get("patchSubModels", []):
            if model.get("className") == "LBSourceAudioDevice":
                model["enabled"] = True
                model["volumeMuted"] = False
                model["volumeLevel"] = 100
            elif is_vlc_source(model):
                model["enabled"] = False
                model["volumeMuted"] = True
                model["volumeLevel"] = 100
                model["muteWhenCapturing"] = True
            elif item.get("name") == "LC Program Record" and is_chrome_or_zoom_source(model):
                model["enabled"] = True
                model["volumeMuted"] = False
                model["volumeLevel"] = 100
                model["muteWhenCapturing"] = False

        if item.get("name") in {"LC Service Send", "LC Program Record"}:
            remove_ui_monitors(item)
            rewire_ui_mic_to_input_2(item)

    backup_path = backup(devices_path, "service-route")
    plist_save(devices_path, root)
    return backup_path

engine_backup = repair_engine()
ui_backup = repair_ui_model()
print("Loopback service route repaired:")
print("- Scarlett Solo input 2 is copied to both left and right.")
print("- Scarlett input 1 is no longer mixed into the service mic path.")
print("- LC Program Record receives LC Service Send and LC Zoom Return.")
print("- LC Service Send and LC Program Record local monitoring are forced off.")
print("- LC Program Record also has Chrome and Zoom app capture enabled.")
print("- VLC capture stays off for normal recording playback.")
print(f"Engine backup: {engine_backup}")
if ui_backup:
    print(f"Loopback UI backup: {ui_backup}")
PY

pkill -x loopbackd >/dev/null 2>&1 || true
pkill -x arkaudiod >/dev/null 2>&1 || true
killall cfprefsd >/dev/null 2>&1 || true

echo "Loopback audio engine refreshed."
