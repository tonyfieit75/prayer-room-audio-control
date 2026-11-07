#!/usr/bin/env bash
set -euo pipefail

ACTION="${1:-status}"
case "$ACTION" in
  start|stop|start-stream|stop-stream|start-vcam|stop-vcam|status) ;;
  *)
    echo "Usage: Invoke-OBS-WebSocket-Recording.command start|stop|start-stream|stop-stream|start-vcam|stop-vcam|status"
    exit 1
    ;;
esac

open -b com.obsproject.obs-studio >/dev/null 2>&1 || open -a /Applications/OBS.app >/dev/null 2>&1 || true

python3 - "$ACTION" <<'PY'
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

action = sys.argv[1]
config_file = Path.home() / "Library/Application Support/obs-studio/plugin_config/obs-websocket/config.json"
try:
    config = json.loads(config_file.read_text(encoding="utf-8"))
except Exception as exc:
    raise SystemExit(f"Could not read OBS WebSocket config: {exc}")

host = "127.0.0.1"
port = int(config.get("server_port", 4455))
password = str(config.get("server_password", ""))

def read_exact(sock, count):
    chunks = []
    while count:
        chunk = sock.recv(count)
        if not chunk:
            raise RuntimeError("OBS WebSocket closed the connection")
        chunks.append(chunk)
        count -= len(chunk)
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

def wait_for_port(timeout=30):
    deadline = time.time() + timeout
    last_error = None
    while time.time() < deadline:
        try:
            return socket.create_connection((host, port), timeout=3)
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

def request(sock, request_type, request_data=None):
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
            raise RuntimeError(f"{request_type} failed: {status}")
        return data.get("responseData", {})

sock = connect()
try:
    status = request(sock, "GetRecordStatus")
    active = bool(status.get("outputActive"))
    if action == "status":
        try:
            stream_status = request(sock, "GetStreamStatus")
            stream_active = bool(stream_status.get("outputActive"))
        except Exception:
            stream_active = False
        try:
            vcam_status = request(sock, "GetVirtualCamStatus")
            vcam_active = bool(vcam_status.get("outputActive"))
        except Exception:
            vcam_active = False
        print("OBS recording status: running" if active else "OBS recording status: stopped")
        print("OBS streaming status: running" if stream_active else "OBS streaming status: stopped")
        print("OBS Virtual Camera status: running" if vcam_active else "OBS Virtual Camera status: stopped")
    elif action == "start":
        if active:
            print("OBS is already recording.")
        else:
            request(sock, "StartRecord")
            print("Started OBS recording.")
    elif action == "stop":
        if not active:
            print("OBS recording is already stopped.")
        else:
            result = request(sock, "StopRecord")
            output_path = result.get("outputPath")
            print("Stopped OBS recording.")
            if output_path:
                print(output_path)
    elif action == "start-stream":
        status = request(sock, "GetStreamStatus")
        if bool(status.get("outputActive")):
            print("OBS is already streaming.")
        else:
            request(sock, "StartStream")
            print("Started OBS streaming.")
    elif action == "stop-stream":
        status = request(sock, "GetStreamStatus")
        if not bool(status.get("outputActive")):
            print("OBS streaming is already stopped.")
        else:
            request(sock, "StopStream")
            print("Stopped OBS streaming.")
    elif action == "start-vcam":
        status = request(sock, "GetVirtualCamStatus")
        if bool(status.get("outputActive")):
            print("OBS Virtual Camera is already running.")
        else:
            request(sock, "StartVirtualCam")
            print("Started OBS Virtual Camera.")
    elif action == "stop-vcam":
        status = request(sock, "GetVirtualCamStatus")
        if not bool(status.get("outputActive")):
            print("OBS Virtual Camera is already stopped.")
        else:
            request(sock, "StopVirtualCam")
            print("Stopped OBS Virtual Camera.")
finally:
    sock.close()
PY
