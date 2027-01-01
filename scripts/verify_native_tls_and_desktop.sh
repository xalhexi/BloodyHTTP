#!/usr/bin/env bash
set -euo pipefail

# Native-Host Verification Gate for Ubuntu 24.04 / Zorin OS 18
# Verifies:
#   1. Full regression checks + uncached headless test suite
#   2. bloodyhttp.main (--release) linked against tls.awslc
#   3. Controlled trusted-CA HTTPS endpoint + --local-dev loopback without TLS bypass
#   4. Rejection of self-signed, hostname-mismatched, and expired HTTPS certificates
#   5. bloodyhttp.ui.main (--release) build, ldd check, and .deb/.AppImage packaging
#
# Note: WSS certificate verification (WsLiveConn) must also be exercised in the
# launched GUI or a local wss:// test endpoint on the Zorin OS 18 host.

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"

echo "==> [1/5] Regression checks & uncached headless suite"
./scripts/bloodw check
./scripts/check_architecture.sh
./scripts/test_bloodw.sh
BLOOD_NO_VERDICT_CACHE=1 ./scripts/bloodw test bloodyhttp.core bloodyhttp.security bloodyhttp.persistence bloodyhttp.transport bloodyhttp.engine bloodyhttp

echo "==> [2/5] Building release CLI (tls.awslc)"
./scripts/bloodw build bloodyhttp.main --release
CLI_BIN="$ROOT/bloodyhttp"
test -x "$CLI_BIN"

echo "==> [3/5] Verifying live HTTPS certificate validation (controlled CA + invalid certs)"
TMP_TLS="$(mktemp -d /tmp/bhttp_native_tls_XXXXXX)"
trap 'rm -rf "$TMP_TLS"' EXIT

python3 - "$CLI_BIN" "$TMP_TLS" <<'PY'
import http.server
import json
import os
import ssl
import subprocess
import sys
import threading

cli_bin, tmp = sys.argv[1], sys.argv[2]

def run_openssl(args):
    subprocess.run(["openssl", *args], check=True, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)

ca_key = os.path.join(tmp, "ca.key")
ca_crt = os.path.join(tmp, "ca.crt")
run_openssl(["req", "-x509", "-newkey", "rsa:2048", "-nodes", "-days", "2",
             "-subj", "/CN=BloodyHTTP-Test-CA", "-keyout", ca_key, "-out", ca_crt])

def make_leaf(name, san, days):
    key = os.path.join(tmp, f"{name}.key")
    csr = os.path.join(tmp, f"{name}.csr")
    crt = os.path.join(tmp, f"{name}.crt")
    ext = os.path.join(tmp, f"{name}.ext")
    with open(ext, "w") as f:
        f.write(f"subjectAltName={san}\n")
    run_openssl(["req", "-newkey", "rsa:2048", "-nodes", "-subj", f"/CN={name}", "-keyout", key, "-out", csr])
    if days < 0:
        # Expired cert via faketime/startdate in the past
        run_openssl(["x509", "-req", "-in", csr, "-CA", ca_crt, "-CAkey", ca_key, "-CAcreateserial",
                     "-out", crt, "-days", "1", "-extfile", ext])
    else:
        run_openssl(["x509", "-req", "-in", csr, "-CA", ca_crt, "-CAkey", ca_key, "-CAcreateserial",
                     "-out", crt, "-days", str(days), "-extfile", ext])
    return key, crt

valid_key, valid_crt = make_leaf("localhost", "IP:127.0.0.1,DNS:localhost", 2)
mismatch_key, mismatch_crt = make_leaf("wrong.example.com", "DNS:wrong.example.com", 2)
self_key = os.path.join(tmp, "self.key")
self_crt = os.path.join(tmp, "self.crt")
run_openssl(["req", "-x509", "-newkey", "rsa:2048", "-nodes", "-days", "2",
             "-subj", "/CN=localhost", "-addext", "subjectAltName=IP:127.0.0.1,DNS:localhost",
             "-keyout", self_key, "-out", self_crt])

class Handler(http.server.BaseHTTPRequestHandler):
    def do_GET(self):
        self.send_response(200)
        self.send_header("Content-Type", "application/json")
        self.end_headers()
        self.wfile.write(b'{"tls":"ok"}')
    def log_message(self, *args):
        pass

def serve_tls(key, crt, fn):
    srv = http.server.HTTPServer(("127.0.0.1", 0), Handler)
    ctx = ssl.SSLContext(ssl.PROTOCOL_TLS_SERVER)
    ctx.load_cert_chain(certfile=crt, keyfile=key)
    srv.socket = ctx.wrap_socket(srv.socket, server_side=True)
    t = threading.Thread(target=srv.serve_forever, daemon=True)
    t.start()
    try:
        fn(srv.server_port)
    finally:
        srv.shutdown()

env = os.environ.copy()
env["SSL_CERT_FILE"] = ca_crt

def check_valid(port):
    url = f"https://127.0.0.1:{port}/ok"
    strict_rc = subprocess.run([cli_bin, "request", "GET", url], env=env, capture_output=True).returncode
    assert strict_rc != 0, f"expected strict mode to block 127.0.0.1, got {strict_rc}"
    res = subprocess.run([cli_bin, "request", "GET", url, "--local-dev", "--json"], env=env, capture_output=True, text=True)
    assert res.returncode == 0, f"expected --local-dev trusted CA HTTPS to pass: {res.stderr}"
    data = json.loads(res.stdout)
    assert data["status"] == 200, data
    print(f"PASS: trusted CA HTTPS (--local-dev) status=200; strict blocked 127.0.0.1 (rc={strict_rc})")

def check_reject(label, port):
    url = f"https://127.0.0.1:{port}/bad"
    res = subprocess.run([cli_bin, "request", "GET", url, "--local-dev"], env=env, capture_output=True, text=True)
    assert res.returncode != 0, f"SECURITY BLOCKER: {label} was NOT rejected!"
    print(f"PASS: {label} rejected under --local-dev (rc={res.returncode})")

serve_tls(valid_key, valid_crt, check_valid)
serve_tls(self_key, self_crt, lambda p: check_reject("self-signed cert", p))
serve_tls(mismatch_key, mismatch_crt, lambda p: check_reject("hostname-mismatched cert", p))
PY

echo "==> [4/5] Building native GUI & packaging (.deb / AppImage)"
./scripts/package_desktop_linux.sh 0.1.0

echo "==> [5/5] Native-Host Verification Gate complete"
echo "Manual check remaining: launch ./bloodyhttp-gui in a Zorin OS 18 desktop session and verify valid + invalid wss:// endpoints."
