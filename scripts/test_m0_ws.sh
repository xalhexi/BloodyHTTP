#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
BIN="$ROOT/target/ws_proof"

python3 - <<'PY' "$BIN"
import base64, hashlib, socket, struct, subprocess, sys, threading

GUID = "258EAFA5-E914-47DA-95CA-C5AB0DC85B11"

def recv_exact(conn, n):
    buf = bytearray()
    while len(buf) < n:
        chunk = conn.recv(n - len(buf))
        if not chunk:
            return None
        buf.extend(chunk)
    return bytes(buf)

def read_frame(conn):
    hdr = recv_exact(conn, 2)
    if not hdr:
        return None
    b0, b1 = hdr[0], hdr[1]
    opcode = b0 & 0x0F
    masked = (b1 & 0x80) != 0
    length = b1 & 0x7F
    if length == 126:
        length = struct.unpack("!H", recv_exact(conn, 2))[0]
    elif length == 127:
        length = struct.unpack("!Q", recv_exact(conn, 8))[0]
    mask = recv_exact(conn, 4) if masked else b""
    payload = bytearray(recv_exact(conn, length) or b"")
    if masked:
        for i in range(len(payload)):
            payload[i] ^= mask[i % 4]
    return opcode, bytes(payload)

def send_frame(conn, opcode, payload=b""):
    hdr = bytearray([0x80 | opcode])
    n = len(payload)
    if n < 126:
        hdr.append(n)
    elif n < 65536:
        hdr.append(126)
        hdr.extend(struct.pack("!H", n))
    else:
        hdr.append(127)
        hdr.extend(struct.pack("!Q", n))
    conn.sendall(bytes(hdr) + payload)

def handle_client(conn):
    try:
        req = b""
        while b"\r\n\r\n" not in req:
            chunk = conn.recv(4096)
            if not chunk:
                return
            req += chunk
        lines = req.decode("latin1").split("\r\n")
        path = lines[0].split(" ")[1]
        key = ""
        for line in lines[1:]:
            if line.lower().startswith("sec-websocket-key:"):
                key = line.split(":", 1)[1].strip()
        accept = base64.b64encode(hashlib.sha1((key + GUID).encode()).digest()).decode()
        conn.sendall(
            f"HTTP/1.1 101 Switching Protocols\r\nUpgrade: websocket\r\nConnection: Upgrade\r\nSec-WebSocket-Accept: {accept}\r\n\r\n".encode()
        )
        if path == "/drop":
            conn.close()
            return
        while True:
            frm = read_frame(conn)
            if not frm:
                break
            op, payload = frm
            if op == 0x1:  # text echo
                send_frame(conn, 0x1, payload)
            elif op == 0x9:  # ping -> pong
                send_frame(conn, 0xA, payload)
            elif op == 0x8:  # close echo
                send_frame(conn, 0x8, payload[:2])
                break
    finally:
        try:
            conn.close()
        except Exception:
            pass

srv = socket.socket(socket.AF_INET, socket.SOCK_STREAM)
srv.setsockopt(socket.SOL_SOCKET, socket.SO_REUSEADDR, 1)
srv.bind(("127.0.0.1", 18081))
srv.listen(8)

stop = threading.Event()
def serve():
    srv.settimeout(0.2)
    while not stop.is_set():
        try:
            c, _ = srv.accept()
            threading.Thread(target=handle_client, args=(c,), daemon=True).start()
        except socket.timeout:
            continue

t = threading.Thread(target=serve, daemon=True)
t.start()
try:
    res = subprocess.run([sys.argv[1]], capture_output=True, text=True, timeout=15)
    print(res.stdout.strip())
    if res.stderr.strip():
        print("STDERR:", res.stderr.strip())
    assert res.returncode == 0, f"exit {res.returncode}"
    for expected in [
        "WS_OPENED=true",
        "WS_ECHO=true",
        "WS_PONG=true",
        "WS_CLOSED=true",
        "WS_RECONNECTED=true",
        "WS_DROP_DETECTED=true",
    ]:
        assert expected in res.stdout, f"missing {expected}"
    print("PASS: Prototype C WebSocket echo/ping/close/reconnect verified")
finally:
    stop.set()
    srv.close()
PY
