#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
REPO_ROOT="$(cd "${SCRIPT_DIR}/../.." && pwd)"
RUNTIME_ROOT="${HOME}/Library/Application Support/Le Cri Du Soir/OBS Recording Runtime"
mkdir -p "${RUNTIME_ROOT}"
cp -f "${SCRIPT_DIR}/OBS-Start-Recording.command" "${RUNTIME_ROOT}/OBS-Start-Recording.command"
cp -f "${SCRIPT_DIR}/OBS-Stop-Recording.command" "${RUNTIME_ROOT}/OBS-Stop-Recording.command"
cp -f "${SCRIPT_DIR}/Invoke-OBS-WebSocket-Recording.command" "${RUNTIME_ROOT}/Invoke-OBS-WebSocket-Recording.command"
cp -f "${SCRIPT_DIR}/OBS-Start-Streaming.command" "${RUNTIME_ROOT}/OBS-Start-Streaming.command"
cp -f "${SCRIPT_DIR}/OBS-Stop-Streaming.command" "${RUNTIME_ROOT}/OBS-Stop-Streaming.command"
cp -f "${SCRIPT_DIR}/OBS-Start-Virtual-Camera.command" "${RUNTIME_ROOT}/OBS-Start-Virtual-Camera.command"
cp -f "${SCRIPT_DIR}/OBS-Stop-Virtual-Camera.command" "${RUNTIME_ROOT}/OBS-Stop-Virtual-Camera.command"
chmod +x "${RUNTIME_ROOT}/OBS-Start-Recording.command" \
  "${RUNTIME_ROOT}/OBS-Stop-Recording.command" \
  "${RUNTIME_ROOT}/OBS-Start-Streaming.command" \
  "${RUNTIME_ROOT}/OBS-Stop-Streaming.command" \
  "${RUNTIME_ROOT}/OBS-Start-Virtual-Camera.command" \
  "${RUNTIME_ROOT}/OBS-Stop-Virtual-Camera.command" \
  "${RUNTIME_ROOT}/Invoke-OBS-WebSocket-Recording.command"
export REPO_ROOT RUNTIME_ROOT

osascript -e 'tell application "Stream Deck" to quit' >/dev/null 2>&1 || true
osascript -e 'tell application "Elgato Stream Deck" to quit' >/dev/null 2>&1 || true
sleep 2

python3 <<'PY'
import json
import os
import plistlib
import re
import shutil
import uuid
from datetime import datetime
from pathlib import Path

repo = Path(os.environ["REPO_ROOT"]).resolve()
runtime = Path(os.environ["RUNTIME_ROOT"]).resolve()
profiles_root = Path.home() / "Library/Application Support/com.elgato.StreamDeck/ProfilesV3"
profile_manifest = sorted(profiles_root.glob("*.sdProfile/manifest.json"))[0]
profile_root = profile_manifest.parent
backup = profile_root.with_name(f"{profile_root.name}.backup-obs-folder-{datetime.now():%Y%m%d-%H%M%S}")
shutil.copytree(profile_root, backup)

root = json.loads(profile_manifest.read_text())
pages = root["Pages"]["Pages"]
main_uuid = root["Pages"].get("Current") or pages[0]
alternate_uuid = next((value for value in pages if value.lower() != main_uuid.lower()), None)
profiles_dir = profile_root / "Profiles"

def page_manifest(page_uuid):
    folder = profiles_dir / page_uuid.upper()
    if not folder.exists():
        folder = profiles_dir / page_uuid
    return folder / "manifest.json"

def actions(page):
    controllers = page.setdefault("Controllers", [{"Actions": {}, "Type": "Keypad"}])
    controller = next((item for item in controllers if item.get("Type") == "Keypad"), controllers[0])
    return controller.setdefault("Actions", {})

def normalized(value):
    return re.sub(r"\s+", "", value or "").lower()

def state(title, color):
    return {
        "FontFamily": "", "FontSize": 11, "FontStyle": "", "FontUnderline": False,
        "OutlineThickness": 2, "ShowTitle": True, "Title": title,
        "TitleAlignment": "bottom", "TitleColor": color,
    }

def back_action():
    return {
        "ActionID": str(uuid.uuid4()), "LinkedTitle": True, "Name": "Parent Folder",
        "Resources": None, "Settings": {}, "State": 0, "States": [{}],
        "UUID": "com.elgato.streamdeck.profile.backtoparent",
    }

launcher_root = repo / "local-generated/streamdeck-apps/obs-recording"
launcher_root.mkdir(parents=True, exist_ok=True)

def launcher(name, script_name):
    app = launcher_root / f"{name}.app"
    if app.exists():
        shutil.rmtree(app)
    executable_dir = app / "Contents/MacOS"
    executable_dir.mkdir(parents=True)
    executable = executable_dir / "launch"
    target = runtime / script_name
    executable.write_text(f'#!/bin/bash\nexec "{target}" > "/tmp/lecri-{name.lower()}.log" 2>&1\n')
    executable.chmod(0o755)
    (app / "Contents/Info.plist").write_bytes(plistlib.dumps({
        "CFBundleDevelopmentRegion": "en", "CFBundleExecutable": "launch",
        "CFBundleIdentifier": f"org.lecridusoir.obs.{name.lower()}",
        "CFBundleInfoDictionaryVersion": "6.0", "CFBundleName": name,
        "CFBundlePackageType": "APPL", "CFBundleShortVersionString": "1.0",
        "LSBackgroundOnly": True,
    }))
    return app

def open_action(title, color, name, script_name):
    app = launcher(name, script_name)
    return {
        "ActionID": str(uuid.uuid4()), "LinkedTitle": True, "Name": "Open",
        "Resources": None, "Settings": {"path": f'"{app}"'}, "State": 0,
        "States": [state(title, color)], "UUID": "com.elgato.streamdeck.system.open",
    }

main_manifest = page_manifest(main_uuid)
main_page = json.loads(main_manifest.read_text())
main_actions = actions(main_page)

# Remove an older OBS Record folder link if this installer is rerun.
folder_position = None
folder_uuid = None
for position, action in list(main_actions.items()):
    title = (action.get("States") or [{}])[0].get("Title", "")
    if normalized(title) == "obsrecord":
        folder_position = position
        folder_uuid = action.get("Settings", {}).get("ProfileUUID", "").upper() or None
        del main_actions[position]

# The main page is full. Preserve its macOS Screen Record hotkey by moving it
# to page two, then use its familiar main-page position for the OBS folder.
if folder_position is None:
    for position, action in list(main_actions.items()):
        title = (action.get("States") or [{}])[0].get("Title", "")
        if normalized(title) == "screenrecord":
            folder_position = position
            screen_record_action = main_actions.pop(position)
            break
    else:
        raise SystemExit("Could not locate the existing Screen Record key to relocate safely.")

    if not alternate_uuid:
        raise SystemExit("No second Stream Deck page exists for the relocated Screen Record key.")
    alternate_manifest = page_manifest(alternate_uuid)
    alternate_page = json.loads(alternate_manifest.read_text())
    alternate_actions = actions(alternate_page)
    # Remove the earlier direct OBS keys from page two.
    for position, action in list(alternate_actions.items()):
        title = (action.get("States") or [{}])[0].get("Title", "")
        if normalized(title) in {"startobsrec", "stopobsrec"}:
            del alternate_actions[position]
    target = next((value for value in ["1,2", "2,2", "3,2", "4,2"] if value not in alternate_actions), None)
    if not target:
        raise SystemExit("Page two has no room for the relocated Screen Record key.")
    alternate_actions[target] = screen_record_action
    alternate_manifest.write_text(json.dumps(alternate_page, separators=(",", ":")))

if not folder_uuid:
    folder_uuid = str(uuid.uuid4()).upper()
folder_dir = profiles_dir / folder_uuid
folder_dir.mkdir(parents=True, exist_ok=True)

main_actions[folder_position] = {
    "ActionID": str(uuid.uuid4()), "LinkedTitle": True, "Name": "Create Folder",
    "Plugin": {"Name": "Create Folder", "UUID": "com.elgato.streamdeck.profile.openchild", "Version": "1.0"},
    "Resources": None, "Settings": {"ProfileUUID": folder_uuid.lower()}, "State": 0,
    "States": [state("OBS\nRECORD", "#ffd166")],
    "UUID": "com.elgato.streamdeck.profile.openchild",
}

folder_page = {
    "Controllers": [{"Actions": {
        "0,0": back_action(),
        "1,0": open_action("Start\nRec", "#ff595e", "Start-OBS-Recording", "OBS-Start-Recording.command"),
        "2,0": open_action("Stop\nRec", "#80ed99", "Stop-OBS-Recording", "OBS-Stop-Recording.command"),
        "3,0": open_action("Start\nStream", "#e63946", "Start-OBS-Streaming", "OBS-Start-Streaming.command"),
        "4,0": open_action("Stop\nStream", "#52b788", "Stop-OBS-Streaming", "OBS-Stop-Streaming.command"),
        "1,1": open_action("VCam\nOn", "#2d8cff", "Start-OBS-Virtual-Camera", "OBS-Start-Virtual-Camera.command"),
        "2,1": open_action("VCam\nOff", "#8ecae6", "Stop-OBS-Virtual-Camera", "OBS-Stop-Virtual-Camera.command"),
    }, "Type": "Keypad"}],
    "Icon": "", "Name": "OBS Recording",
}

main_manifest.write_text(json.dumps(main_page, separators=(",", ":")))
(folder_dir / "manifest.json").write_text(json.dumps(folder_page, separators=(",", ":")))

print(f"Backup: {backup}")
print(f"OBS RECORD folder position: {folder_position}")
print(f"OBS Recording folder UUID: {folder_uuid}")
PY

open -a "Elgato Stream Deck" >/dev/null 2>&1 || open -a "Stream Deck" >/dev/null 2>&1 || true
echo "Visible OBS RECORD folder installed on the main Stream Deck page."
