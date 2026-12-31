#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
BIN="$ROOT/target/tls_proof"
TMP="/tmp/bloodyhttp_m0_tls"

rm -rf "$TMP"
mkdir -p "$TMP"
trap 'rm -rf "$TMP"' EXIT

# Generate disposable test CA + ECDSA P-256 leaf cert for SAN=DNS:localhost,IP:127.0.0.1
openssl req -x509 -newkey ec -pkeyopt ec_paramgen_curve:prime256v1 \
  -keyout "$TMP/ca.key" -out "$TMP/ca.pem" -days 2 -nodes -subj "/CN=BloodyHTTP-Test-CA" 2>/dev/null
openssl req -newkey ec -pkeyopt ec_paramgen_curve:prime256v1 \
  -keyout "$TMP/srv.key" -out "$TMP/srv.csr" -nodes -subj "/CN=localhost" \
  -addext "subjectAltName=DNS:localhost,IP:127.0.0.1" 2>/dev/null
openssl x509 -req -in "$TMP/srv.csr" -CA "$TMP/ca.pem" -CAkey "$TMP/ca.key" -CAcreateserial \
  -out "$TMP/srv.pem" -days 2 -copy_extensions copy 2>/dev/null

python3 - <<'PY' "$BIN" "$TMP/srv.pem" "$TMP/srv.key"
import http.server, ssl, subprocess, sys, threading

class H(http.server.BaseHTTPRequestHandler):
    def log_message(self, *a): pass
    def do_GET(self):
        self.send_response(200)
        self.end_headers()
        self.wfile.write(b"ok")

srv = http.server.ThreadingHTTPServer(("127.0.0.1", 18443), H)
ctx = ssl.SSLContext(ssl.PROTOCOL_TLS_SERVER)
ctx.load_cert_chain(sys.argv[2], sys.argv[3])
srv.socket = ctx.wrap_socket(srv.socket, server_side=True)
t = threading.Thread(target=srv.serve_forever, daemon=True)
t.start()
try:
    res = subprocess.run([sys.argv[1]], capture_output=True, text=True, timeout=15)
    print(res.stdout.strip())
    if res.stderr.strip():
        print("STDERR:", res.stderr.strip())
    assert res.returncode == 0, f"exit {res.returncode}"
    for expected in [
        "TLS_VALID=true",
        "TLS_BAD_HOST_REJECTED=true",
        "TLS_UNTRUSTED_CA_REJECTED=true",
        "HTTPS_UNTRUSTED_REJECTED=true",
    ]:
        assert expected in res.stdout, f"missing {expected}"
    print("PASS: Prototype B HTTPS/TLS (tls.Unaudited) verified")
finally:
    srv.shutdown()
PY
