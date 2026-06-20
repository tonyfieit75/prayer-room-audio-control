#!/usr/bin/env bash
set -euo pipefail

DAY="${1:-lundi}"
SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
REPO_ROOT="$(cd "${SCRIPT_DIR}/../.." && pwd)"
IMAGE_PATH="${REPO_ROOT}/assets/presenters/${DAY}.png"
SCENE_PATH="${HOME}/Library/Application Support/obs-studio/basic/scenes/Prayer Room.json"

case "$DAY" in
  lundi|mardi|mercredi|jeudi|vendredi) ;;
  *)
    echo "Unknown presenter day: ${DAY}"
    echo "Use one of: lundi, mardi, mercredi, jeudi, vendredi"
    exit 1
    ;;
esac

if [ ! -f "$IMAGE_PATH" ]; then
  echo "Presenter image not found:"
  echo "$IMAGE_PATH"
  exit 1
fi

if [ ! -f "$SCENE_PATH" ]; then
  echo "OBS Prayer Room scene file not found:"
  echo "$SCENE_PATH"
  exit 1
fi

/usr/bin/python3 - "$SCENE_PATH" "$IMAGE_PATH" <<'PY'
import json
import shutil
import sys
import time

scene_path, image_path = sys.argv[1], sys.argv[2]
backup_path = f"{scene_path}.backup-presenter-{int(time.time())}"
shutil.copy2(scene_path, backup_path)

with open(scene_path, "r", encoding="utf-8") as f:
    scene = json.load(f)

updated = False
for source in scene.get("sources", []):
    if source.get("name") == "Presenter Welcome Image":
        source.setdefault("settings", {})["file"] = image_path
        updated = True
        break

if not updated:
    raise SystemExit("Could not find OBS source named Presenter Welcome Image")

with open(scene_path, "w", encoding="utf-8") as f:
    json.dump(scene, f, indent=4)

print(f"Updated Presenter Welcome Image: {image_path}")
print(f"Backup: {backup_path}")
PY

open -a OBS >/dev/null 2>&1 || true
echo
echo "OBS presenter day is now: ${DAY}"
echo "If OBS was already open, restart OBS if the image did not refresh."
