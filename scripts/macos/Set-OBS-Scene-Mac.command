#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
SCENE_NAME="${1:-}"
if [ -z "${SCENE_NAME}" ]; then
  echo "Usage: Set-OBS-Scene-Mac.command \"Zoom Countdown|Zoom Presenter|13cri|Podcast Live|Prayer Room\""
  exit 1
fi

if [ "$SCENE_NAME" = "Zoom Presenter" ] && [ "${LC_OBS_SKIP_PRESENTER_REFRESH:-0}" != "1" ]; then
  DAY="$("${SCRIPT_DIR}/Resolve-Presenter-Day.command" --day)"
  "${SCRIPT_DIR}/Resolve-Presenter-Day.command"
  "${SCRIPT_DIR}/Set-OBS-Presenter-Day.command" "$DAY"
fi

if [ -x "${SCRIPT_DIR}/Configure-OBS-WebSocket-Mac.command" ]; then
  "${SCRIPT_DIR}/Configure-OBS-WebSocket-Mac.command" >/dev/null 2>&1 || true
fi

open -a OBS >/dev/null 2>&1 || true

set +e
python3 - "${SCENE_NAME}" <<'PY'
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

scene_name = sys.argv[1]
config_file = Path.home() / "Library/Application Support/obs-studio/plugin_config/obs-websocket/config.json"
try:
    config = json.loads(config_file.read_text(encoding="utf-8"))
except Exception:
    config = {}

host = "127.0.0.1"
port = int(config.get("server_port", 4455))
password = str(config.get("server_password", ""))

def wait_for_port(timeout=18):
    deadline = time.time() + timeout
    last_error = None
    while time.time() < deadline:
        try:
            sock = socket.create_connection((host, port), timeout=2)
            return sock
        except OSError as exc:
            last_error = exc
            time.sleep(0.5)
    raise SystemExit(f"OBS WebSocket is not reachable on {host}:{port}: {last_error}")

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

sock = wait_for_port()
try:
    key = base64.b64encode(os.urandom(16)).decode("ascii")
    request = (
        "GET / HTTP/1.1\r\n"
        f"Host: {host}:{port}\r\n"
        "Upgrade: websocket\r\n"
        "Connection: Upgrade\r\n"
        f"Sec-WebSocket-Key: {key}\r\n"
        "Sec-WebSocket-Version: 13\r\n"
        "\r\n"
    )
    sock.sendall(request.encode("ascii"))
    response = b""
    while b"\r\n\r\n" not in response:
        response += sock.recv(4096)
    if b" 101 " not in response.split(b"\r\n", 1)[0]:
        raise RuntimeError(response.decode("utf-8", "replace"))

    hello = recv_json(sock)
    if hello.get("op") != 0:
        raise RuntimeError(f"Expected OBS Hello, received: {hello}")

    identify = {"op": 1, "d": {"rpcVersion": 1}}
    auth = hello.get("d", {}).get("authentication")
    if auth:
        identify["d"]["authentication"] = obs_auth(password, auth["salt"], auth["challenge"])
    send_json(sock, identify)

    identified = recv_json(sock)
    if identified.get("op") != 2:
        raise RuntimeError(f"OBS did not identify the connection: {identified}")

    request_id = str(uuid.uuid4())
    send_json(sock, {
        "op": 6,
        "d": {
            "requestType": "SetCurrentProgramScene",
            "requestId": request_id,
            "requestData": {"sceneName": scene_name},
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
            raise RuntimeError(status)
        print(f"OBS scene switched to: {scene_name}")
        break
finally:
    try:
        sock.close()
    except Exception:
        pass
PY
status=$?
set -e

if [ "$status" -ne 0 ] && [ "${LC_OBS_SCENE_RETRY:-0}" != "1" ]; then
  echo "OBS scene switch failed. Restarting OBS once so WebSocket and scenes reload..."
  osascript -e 'tell application "OBS" to quit' >/dev/null 2>&1 || true
  sleep 3
  if pgrep -x OBS >/dev/null 2>&1; then
    pkill -x OBS >/dev/null 2>&1 || true
  fi
  open -a OBS >/dev/null 2>&1 || true
  sleep 8
  LC_OBS_SCENE_RETRY=1 "$0" "$SCENE_NAME"
  exit $?
fi

exit "$status"
