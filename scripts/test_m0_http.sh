#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
BIN="$ROOT/target/http_proof"

python3 - <<'PY' "$BIN"
import http.server, json, subprocess, sys, threading, time

class Handler(http.server.BaseHTTPRequestHandler):
    def log_message(self, fmt, *args):
        pass
    def do_GET(self):
        if self.path.startswith("/ping"):
            hdr = self.headers.get("X-BloodyHTTP", "")
            body = json.dumps({"path": self.path, "header": hdr}).encode()
            self.send_response(200)
            self.send_header("Content-Type", "application/json")
            self.send_header("X-Echo-Header", hdr)
            self.send_header("Content-Length", str(len(body)))
            self.end_headers()
            self.wfile.write(body)
        elif self.path.startswith("/slow"):
            time.sleep(0.8)
            self.send_response(200)
            self.end_headers()
        else:
            self.send_response(404)
            self.end_headers()
    def do_POST(self):
        n = int(self.headers.get("Content-Length", "0"))
        raw = self.rfile.read(n)
        self.send_response(201)
        self.send_header("Content-Type", "application/json")
        self.send_header("Content-Length", str(len(raw)))
        self.end_headers()
        self.wfile.write(raw)

srv = http.server.ThreadingHTTPServer(("127.0.0.1", 18080), Handler)
t = threading.Thread(target=srv.serve_forever, daemon=True)
t.start()
try:
    res = subprocess.run([sys.argv[1]], capture_output=True, text=True, timeout=15)
    print(res.stdout.strip())
    if res.stderr.strip():
        print("STDERR:", res.stderr.strip())
    assert res.returncode == 0, f"exit {res.returncode}"
    assert "GET status=200 hdr=m0-http-proof" in res.stdout
    assert "POST status=201" in res.stdout
    assert "TIMEOUT_CAUGHT=true" in res.stdout
    print("PASS: Prototype A HTTP local integration verified")
finally:
    srv.shutdown()
PY
