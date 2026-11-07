#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
REPO_ROOT="$(cd "${SCRIPT_DIR}/../.." && pwd)"
export REPO_ROOT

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

repo_root = Path(os.environ["REPO_ROOT"]).resolve()
launcher_root = repo_root / "local-generated/streamdeck-apps/obs-recording"
launcher_root.mkdir(parents=True, exist_ok=True)
profiles_root = Path.home() / "Library/Application Support/com.elgato.StreamDeck/ProfilesV3"
profile_manifests = sorted(profiles_root.glob("*.sdProfile/manifest.json"))
if not profile_manifests:
    raise SystemExit("No Stream Deck profile was found.")

profile_manifest = profile_manifests[0]
profile_root = profile_manifest.parent
backup_root = profile_root.with_name(
    f"{profile_root.name}.backup-obs-recording-{datetime.now().strftime('%Y%m%d-%H%M%S')}"
)
shutil.copytree(profile_root, backup_root)
root = json.loads(profile_manifest.read_text(encoding="utf-8"))
page_uuid = root.get("Pages", {}).get("Current") or root.get("Pages", {}).get("Default")
profiles_dir = profile_root / "Profiles"
page_dir = profiles_dir / str(page_uuid).upper()
if not page_dir.exists():
    page_dir = profiles_dir / str(page_uuid)
manifest = page_dir / "manifest.json"
page = json.loads(manifest.read_text(encoding="utf-8"))

controllers = page.setdefault("Controllers", [{"Actions": {}, "Type": "Keypad"}])
controller = next((item for item in controllers if item.get("Type") == "Keypad"), controllers[0])
actions = controller.setdefault("Actions", {})

def normalized(value):
    return re.sub(r"\s+", "", value or "").lower()

def state(title, color):
    return {
        "FontFamily": "", "FontSize": 11, "FontStyle": "", "FontUnderline": False,
        "OutlineThickness": 2, "ShowTitle": True, "Title": title,
        "TitleAlignment": "bottom", "TitleColor": color,
    }

def launcher(name, script_name):
    app = launcher_root / f"{name}.app"
    if app.exists():
        shutil.rmtree(app)
    executable_dir = app / "Contents/MacOS"
    executable_dir.mkdir(parents=True)
    executable = executable_dir / "launch"
    script = repo_root / "scripts/macos" / script_name
    log = f"/tmp/lecri-{name.lower()}.log"
    executable.write_text(
        f'#!/bin/bash\nexec "{script}" > "{log}" 2>&1\n', encoding="utf-8"
    )
    executable.chmod(0o755)
    info = {
        "CFBundleDevelopmentRegion": "en",
        "CFBundleExecutable": "launch",
        "CFBundleIdentifier": f"org.lecridusoir.obs.{name.lower()}",
        "CFBundleInfoDictionaryVersion": "6.0",
        "CFBundleName": name,
        "CFBundlePackageType": "APPL",
        "CFBundleShortVersionString": "1.0",
        "LSBackgroundOnly": True,
    }
    (app / "Contents/Info.plist").write_bytes(plistlib.dumps(info))
    return app

def open_action(title, color, name, script_name):
    app = launcher(name, script_name)
    return {
        "ActionID": str(uuid.uuid4()), "LinkedTitle": True, "Name": "Open",
        "Resources": None, "Settings": {"path": f'"{app}"'}, "State": 0,
        "States": [state(title, color)], "UUID": "com.elgato.streamdeck.system.open",
    }

# Replace only earlier copies of these two direct controls; preserve every
# unrelated Stream Deck key and folder.
for position, action in list(actions.items()):
    title = (action.get("States") or [{}])[0].get("Title", "")
    if normalized(title) in {"startobsrec", "stopobsrec"}:
        del actions[position]

preferred = ["1,2", "2,2"] + [f"{x},{y}" for y in range(3) for x in range(5)]
positions = []
for candidate in preferred:
    if candidate not in actions and candidate not in positions:
        positions.append(candidate)
    if len(positions) == 2:
        break
if len(positions) != 2:
    # The production page is intentionally full. Use the next physical page
    # rather than replacing any existing service or multimedia control.
    other_pages = [value for value in root.get("Pages", {}).get("Pages", []) if value.lower() != str(page_uuid).lower()]
    if not other_pages:
        raise SystemExit("The Stream Deck profile has no page with two empty keys.")
    alternate_uuid = other_pages[0]
    page_dir = profiles_dir / alternate_uuid.upper()
    if not page_dir.exists():
        page_dir = profiles_dir / alternate_uuid
    manifest = page_dir / "manifest.json"
    page = json.loads(manifest.read_text(encoding="utf-8"))
    controllers = page.setdefault("Controllers", [{"Actions": {}, "Type": "Keypad"}])
    controller = next((item for item in controllers if item.get("Type") == "Keypad"), controllers[0])
    actions = controller.setdefault("Actions", {})
    for position, action in list(actions.items()):
        title = (action.get("States") or [{}])[0].get("Title", "")
        if normalized(title) in {"startobsrec", "stopobsrec"}:
            del actions[position]
    positions = []
    for candidate in ["1,2", "2,2", "3,2", "4,2"] + [f"{x},{y}" for y in range(3) for x in range(5)]:
        if candidate not in actions and candidate not in positions:
            positions.append(candidate)
        if len(positions) == 2:
            break
    if len(positions) != 2:
        raise SystemExit("The Stream Deck profile has no page with two empty keys.")

actions[positions[0]] = open_action(
    "Start\nOBS Rec", "#ff595e", "Start-OBS-Recording", "OBS-Start-Recording.command"
)
actions[positions[1]] = open_action(
    "Stop\nOBS Rec", "#80ed99", "Stop-OBS-Recording", "OBS-Stop-Recording.command"
)
manifest.write_text(json.dumps(page, separators=(",", ":")), encoding="utf-8")

print(f"Backup: {backup_root}")
print(f"Start OBS Recording position: {positions[0]}")
print(f"Stop OBS Recording position: {positions[1]}")
PY

open -a "Elgato Stream Deck" >/dev/null 2>&1 || open -a "Stream Deck" >/dev/null 2>&1 || true
echo "OBS recording buttons installed."
