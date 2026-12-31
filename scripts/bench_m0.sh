#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

echo "=== Binary Sizes (Blood v0.0.29 --release) ==="
ls -lh "$ROOT/target/http_proof" "$ROOT/target/tls_proof" "$ROOT/target/ws_proof" "$ROOT/target/persist_proof"

python3 - <<'PY' "$ROOT/target/persist_proof"
import statistics, subprocess, sys, time, resource

bin_path = sys.argv[1]
times_ms = []
max_rss_kb = []
for _ in range(5):
    t0 = time.perf_counter()
    res = subprocess.run([bin_path], capture_output=True, text=True, timeout=10)
    dt = (time.perf_counter() - t0) * 1000.0
    assert res.returncode == 0
    times_ms.append(dt)

# Measure peak RSS via /usr/bin/time if available, else Python wait4 ru_maxrss
for _ in range(5):
    p = subprocess.Popen([bin_path], stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
    _, status, rusage = __import__("os").wait4(p.pid, 0)
    assert status == 0
    max_rss_kb.append(rusage.ru_maxrss)

print(f"persist_proof (5 runs): median_wall={statistics.median(times_ms):.2f} ms, median_peak_rss={statistics.median(max_rss_kb):.0f} KB")
PY
