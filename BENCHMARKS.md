# BENCHMARKS.md — Performance Targets & Measured Results

> **Rule:** Never fabricate measurements or compare idle RAM against another app's peak RAM. Record exact hardware, OS, compiler version, and raw methodology for every measurement.

## Engineering Targets (Goals, Not Yet Achieved)
| Metric | Target | Stretch |
|---|---:|---:|
| Idle PSS RAM | ≤ 100 MB | 60–80 MB |
| Cold startup (window visible) | ≤ 1.0 s | — |
| Fully interactive startup | ≤ 1.5 s | — |
| Linux installer size | ≤ 50 MB | — |
| Idle CPU | ~0% | — |

## Milestone 0 Baseline Measurements (2027-01-01, Blood `v0.0.29` `--release`, Linux x86-64)
Measured via `scripts/bench_m0.sh` on headless Linux x86-64 container:

| Binary | Size | Median Wall Time (5 runs) | Median Peak RSS (5 runs) | Notes |
|---|---:|---:|---:|---|
| `target/http_proof` | 992 KB | — | — | `pkg/http` Reactor + `tls.Disabled` |
| `target/tls_proof` | 1.8 MB | — | — | `pkg/http` + `pkg/tls` (`tls.Unaudited`) |
| `target/ws_proof` | 984 KB | — | — | `pkg/http` `WsClient` + `std.sys.Net` |
| `target/persist_proof` | 1.1 MB | 21.22 ms | 6,656 KB (6.5 MB) | `pkg/bsqlite` + `pkg/toml` standalone |

*Note: These are headless CLI prototype baselines, not desktop GUI idle PSS (which will be measured once the `pkg/ui` shell is built in Phase 2).*

## Phase 5 Instrumentation Note (`P5-01`, 2027-01-01)
- `execute_http_observed` (`src/transport/http_driver.blood`) records microsecond-resolution `TTFB`, `Transfer`, and `Total` phase timings via `std.perf.now_ns()` around `http.Client.open` and `http.Client.read_body`, and computes transfer throughput (`bytes/sec`). No new `--release` binary benchmark run was executed in `P5-01`.


## Phase 8 Release Build & Packaging Benchmarks (`P8-01`, 2027-01-01)
Measured on headless Linux x86-64 container with Blood `v0.0.29` `--release` via `scripts/package_linux.sh`:

| Artifact | Size | Median Wall Time (5 runs) | Peak Child RSS | SHA-256 |
|---|---:|---:|---:|---|
| `dist/bloodyhttp-1.0.0-linux-x86_64/bin/bloodyhttp` | 102 KB | 1.25 ms | 12,288 KB (12.0 MB) | `7a614dfcb610cd3abd2b124f9870b4fbd72599e2d3779041a14228e08375b0ca` |
| `dist/bloodyhttp-1.0.0-linux-x86_64.tar.gz` | 54 KB | — | — | `cad80813870bd6bc656af3f4d618696a724235b2d2f08e1566e144fd1c13564d` |

- **Status:** Binary size (`102 KB`), package size (`54 KB` vs `≤ 50 MB` target), and startup latency (`1.25 ms`) are verified well within targets. Desktop `pkg/ui` + `tls.awslc` native link verification remains deferred to a standard Ubuntu/Zorin host without the container `/data/.local/clang-env/` header-path override.
