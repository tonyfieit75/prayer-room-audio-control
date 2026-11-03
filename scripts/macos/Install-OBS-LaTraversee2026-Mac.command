#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
REPO_ROOT="$(cd "${SCRIPT_DIR}/../.." && pwd)"
PRESENTER_PATH="${LA_TRAVERSEE_PRESENTER_PATH:-${REPO_ROOT}/assets/presenter/la-traversee-spirituelle-2026-no-people.png}"
SCENE_NAME="${LA_TRAVERSEE_SCENE_NAME:-La Traversee 2026}"
IMAGE_INPUT_NAME="${LA_TRAVERSEE_IMAGE_INPUT_NAME:-La Traversee 2026 Presenter}"

if [ ! -f "$PRESENTER_PATH" ]; then
  echo "La Traversee presenter image not found:"
  echo "$PRESENTER_PATH"
  exit 1
fi

if [ -x "${SCRIPT_DIR}/Configure-OBS-WebSocket-Mac.command" ]; then
  "${SCRIPT_DIR}/Configure-OBS-WebSocket-Mac.command" >/dev/null 2>&1 || true
fi

if ! pgrep -x OBS >/dev/null 2>&1; then
  open -a OBS >/dev/null 2>&1 || open -a "OBS Studio" >/dev/null 2>&1 || true
  sleep 8
fi

python3 - "$SCENE_NAME" "$IMAGE_INPUT_NAME" "$PRESENTER_PATH" <<'PY'
import base64
import hashlib
import json
import os
import socket
import struct
import sys
import time
import uuid
from pathlib import Path

scene_name, image_input_name, presenter_path = sys.argv[1:4]
config_file = Path.home() / "Library/Application Support/obs-studio/plugin_config/obs-websocket/config.json"
try:
    config = json.loads(config_file.read_text(encoding="utf-8"))
except Exception:
    config = {}

host = "127.0.0.1"
port = int(config.get("server_port", 4455))
password = str(config.get("server_password", ""))

def read_exact(sock, count):
    chunks = []
    remaining = count
    while remaining:
        chunk = sock.recv(remaining)
        if not chunk:
            raise RuntimeError("OBS WebSocket closed the connection")
        chunks.append(chunk)
        remaining -= len(chunk)
    return b"".join(chunks)

def send_frame(sock, payload):
    data = payload.encode("utf-8")
    mask = os.urandom(4)
    header = bytearray([0x81])
    length = len(data)
    if length < 126:
        header.append(0x80 | length)
    elif length < 65536:
        header.append(0x80 | 126)
        header.extend(struct.pack("!H", length))
    else:
        header.append(0x80 | 127)
        header.extend(struct.pack("!Q", length))
    masked = bytes(byte ^ mask[index % 4] for index, byte in enumerate(data))
    sock.sendall(bytes(header) + mask + masked)

def recv_frame(sock):
    first, second = read_exact(sock, 2)
    opcode = first & 0x0F
    masked = second & 0x80
    length = second & 0x7F
    if length == 126:
        length = struct.unpack("!H", read_exact(sock, 2))[0]
    elif length == 127:
        length = struct.unpack("!Q", read_exact(sock, 8))[0]
    mask = read_exact(sock, 4) if masked else b""
    payload = read_exact(sock, length) if length else b""
    if masked:
        payload = bytes(byte ^ mask[index % 4] for index, byte in enumerate(payload))
    if opcode == 0x8:
        raise RuntimeError("OBS WebSocket sent a close frame")
    if opcode not in (0x1, 0x2):
        return recv_frame(sock)
    return payload.decode("utf-8")

def recv_json(sock):
    return json.loads(recv_frame(sock))

def send_json(sock, payload):
    send_frame(sock, json.dumps(payload, separators=(",", ":")))

def obs_auth(password, salt, challenge):
    secret = base64.b64encode(hashlib.sha256((password + salt).encode("utf-8")).digest()).decode("ascii")
    return base64.b64encode(hashlib.sha256((secret + challenge).encode("utf-8")).digest()).decode("ascii")

def wait_for_port(timeout=25):
    deadline = time.time() + timeout
    last_error = None
    while time.time() < deadline:
        try:
            return socket.create_connection((host, port), timeout=2)
        except OSError as exc:
            last_error = exc
            time.sleep(0.5)
    raise SystemExit(f"OBS WebSocket is not reachable on {host}:{port}: {last_error}")

def connect():
    sock = wait_for_port()
    key = base64.b64encode(os.urandom(16)).decode("ascii")
    handshake = (
        "GET / HTTP/1.1\r\n"
        f"Host: {host}:{port}\r\n"
        "Upgrade: websocket\r\n"
        "Connection: Upgrade\r\n"
        f"Sec-WebSocket-Key: {key}\r\n"
        "Sec-WebSocket-Version: 13\r\n"
        "\r\n"
    )
    sock.sendall(handshake.encode("ascii"))
    response = b""
    while b"\r\n\r\n" not in response:
        response += sock.recv(4096)
    if b" 101 " not in response.split(b"\r\n", 1)[0]:
        raise RuntimeError(response.decode("utf-8", "replace"))

    hello = recv_json(sock)
    identify = {"op": 1, "d": {"rpcVersion": 1}}
    auth = hello.get("d", {}).get("authentication")
    if auth:
        identify["d"]["authentication"] = obs_auth(password, auth["salt"], auth["challenge"])
    send_json(sock, identify)
    identified = recv_json(sock)
    if identified.get("op") != 2:
        raise RuntimeError(f"OBS did not identify the connection: {identified}")
    return sock

def request(sock, request_type, request_data=None, *, allow_missing=False):
    request_id = str(uuid.uuid4())
    send_json(sock, {
        "op": 6,
        "d": {
            "requestType": request_type,
            "requestId": request_id,
            "requestData": request_data or {},
        },
    })
    while True:
        message = recv_json(sock)
        if message.get("op") != 7:
            continue
        data = message.get("d", {})
        if data.get("requestId") != request_id:
            continue
        status = data.get("requestStatus", {})
        if not status.get("result"):
            if allow_missing and status.get("code") in (600, 601, 602, 604):
                return None
            raise RuntimeError(f"{request_type} failed: {status}")
        return data.get("responseData", {})

sock = connect()
try:
    scene_names = [item.get("sceneName") for item in request(sock, "GetSceneList").get("scenes", [])]
    if scene_name not in scene_names:
        request(sock, "CreateScene", {"sceneName": scene_name})

    inputs = request(sock, "GetInputList").get("inputs", [])
    input_names = {item.get("inputName") for item in inputs}
    scene_items = request(sock, "GetSceneItemList", {"sceneName": scene_name}).get("sceneItems", [])
    scene_item_names = {item.get("sourceName") for item in scene_items}

    if image_input_name not in input_names:
        request(sock, "CreateInput", {
            "sceneName": scene_name,
            "inputName": image_input_name,
            "inputKind": "image_source",
            "inputSettings": {"file": presenter_path},
            "sceneItemEnabled": True,
        })
    else:
        request(sock, "SetInputSettings", {
            "inputName": image_input_name,
            "inputSettings": {"file": presenter_path},
            "overlay": True,
        })
        if image_input_name not in scene_item_names:
            request(sock, "CreateSceneItem", {
                "sceneName": scene_name,
                "sourceName": image_input_name,
                "sceneItemEnabled": True,
            })

    video_settings = request(sock, "GetVideoSettings")
    canvas_width = float(video_settings.get("baseWidth") or 1280)
    canvas_height = float(video_settings.get("baseHeight") or 720)
    scene_items = request(sock, "GetSceneItemList", {"sceneName": scene_name}).get("sceneItems", [])
    for item in scene_items:
        source_name = item.get("sourceName")
        item_id = item.get("sceneItemId")
        request(sock, "SetSceneItemEnabled", {
            "sceneName": scene_name,
            "sceneItemId": item_id,
            "sceneItemEnabled": source_name == image_input_name,
        })
        if source_name == image_input_name:
            request(sock, "SetSceneItemTransform", {
                "sceneName": scene_name,
                "sceneItemId": item_id,
                "sceneItemTransform": {
                    "positionX": 0.0,
                    "positionY": 0.0,
                    "rotation": 0.0,
                    "scaleX": 1.0,
                    "scaleY": 1.0,
                    "cropLeft": 0,
                    "cropTop": 0,
                    "cropRight": 0,
                    "cropBottom": 0,
                    "boundsType": "OBS_BOUNDS_STRETCH",
                    "boundsAlignment": 5,
                    "boundsWidth": canvas_width,
                    "boundsHeight": canvas_height,
                    "alignment": 5,
                },
            })

    print(f"OBS scene added/updated: {scene_name}")
    print(f"Image source: {image_input_name}")
    print(f"Presenter file: {presenter_path}")
    print("Audio settings unchanged; the current program scene was not switched.")
    print(f"Canvas fit: {int(canvas_width)}x{int(canvas_height)}")
finally:
    try:
        sock.close()
    except Exception:
        pass
PY
