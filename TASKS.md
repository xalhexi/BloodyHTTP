# TASKS.md — BloodyHTTP Production Readiness Task Board

Statuses: `NOT STARTED` | `IN PROGRESS` | `BLOCKED` | `VERIFIED` | `DEFERRED`

## PR-01 — Critical Defect Elimination (`IN PROGRESS`)
- [x] **PR01-01** (`VERIFIED`): Decouple HTTP execution from SQLite history writing in `AppEngine.execute_http` and `run_observed_for_worker` so failed history writes never repeat HTTP requests. Regression tests added in `src/engine/engine_tests.blood`.
- [x] **PR01-02** (`VERIFIED`): Add collision-resistant `safe_storage_stem` (`sanitize_filename` + FNV-1a 32-bit hex tag) in `src/persistence/workspace_mgr.blood` and wire into `AppEngine`. Regression test added in `src/persistence/persistence_tests.blood`.
- [x] **PR01-03** (`VERIFIED`): Fix `build_url_with_params` to insert query parameters before `#fragment` and fix `substitute_vars` to handle unclosed `{{` before valid placeholders. Regression tests added in `src/core/core_tests.blood`.
- [x] **PR01-04** (`VERIFIED`): Fix `http_worker_loop` capture/move rules (`one_ch` transfer + `next_ch` queue), remove `Task.join_ok` after consuming `Task.cancel`, and ensure wrong-id `.Cancel` does not abort the active request (`src/ui/desktop.blood`).
- [x] **PR01-05** (`VERIFIED`): Commit `32d315c` passes `./scripts/bloodw check` and `64/64` uncached headless tests.

## PR-02 — Production Transport and TLS (`BLOCKED` — native `tls.awslc` link)
- [x] **PR02-01** (`VERIFIED`): Audit `src/transport/http_driver.blood`, `src/transport/ws_driver.blood`, and `src/security/policy.blood`. Confirm `MAX_REDIRECTS = 5`, `MAX_REQUEST_BYTES = 16 MiB`, per-hop SSRF/downgrade blocking, WS strict `wss://` policy, and `BodyHandle.close_quiet` cleanup.
- [x] **PR02-02** (`VERIFIED`): Strengthen cross-origin redirect test (`80a997d`) to assert `http.ClientStubCtrl.requests()` for `/final` strips `Authorization` and `X-API-Key`.
- [ ] **PR02-03** (`BLOCKED`): Migrate production entrypoints (`src/ui/desktop.blood`, `src/app/main.blood`) from `tls.Unaudited` to `tls.awslc` (`tls.awslc.Sys, tls.awslc.Live`) and run live untrusted/expired/hostname-mismatch HTTPS & WSS tests. Blocked in container by `/data/.local/clang-env/` header path outside package root.

## PR-03 — Desktop GUI Completion (`BLOCKED` — native GUI host)
- [x] **PR03-01** (`VERIFIED`): `bloodyhttp.ui` passes `./scripts/bloodw check` with off-thread workers, real cancellation, per-request policy, and startup persistence loading.
- [ ] **PR03-02** (`BLOCKED`): Build `./scripts/bloodw build bloodyhttp.ui.desktop --release`, launch window, and verify every HTTP Studio, Response Inspector, Socket Lab, Workspace, and keyboard/accessibility flow on Ubuntu 24.04 / Zorin OS 18.

## PR-04 — Data Integrity and Workspace Reliability (`VERIFIED`)
- [x] **PR04-01** (`VERIFIED`): Verify collection/environment TOML roundtrips, secret stripping, URL userinfo & header redaction, traversal-safe + collision-resistant filenames, and non-fatal SQLite error handling (`bloodyhttp.persistence` + `bloodyhttp.engine`).

## PR-05 — Protocol Interoperability (`VERIFIED`)
- [x] **PR05-01** (`VERIFIED`): Audit HTTP/HTTPS, WebSocket, OpenAPI 3.x (`$ref`, params, securitySchemes, requestBody, multiple servers, unsupported report), GraphQL, SSE, gRPC, Socket.IO, and MQTT. Ensure docs clearly separate live clients from codecs/parsers.

## PR-06 — Performance and Stability (`BLOCKED` — native GUI host)
- [x] **PR06-01** (`VERIFIED`): Headless CLI release binary benchmark recorded in `BENCHMARKS.md`.
- [ ] **PR06-02** (`BLOCKED`): Desktop cold startup, idle RSS/CPU, large-response UI responsiveness, concurrent requests, and long-running WS session stability on Ubuntu 24.04 / Zorin OS 18.

## PR-07 — Distribution and Installation (`BLOCKED` — native GUI host)
- [x] **PR07-01** (`VERIFIED`): Headless tarball (`dist/bloodyhttp-1.0.0-linux-x86_64.tar.gz`) built and SHA-256 checksummed; `scripts/package_desktop_linux.sh` and `scripts/package_linux.sh` pass `bash -n`.
- [ ] **PR07-02** (`BLOCKED`): Build `.deb` and `AppImage`, verify fresh install, launch, desktop entry, upgrade, and uninstall on Ubuntu 24.04 / Zorin OS 18.

## PR-08 — Release Candidate & Independent Verification (`BLOCKED`)
- [ ] **PR08-01** (`BLOCKED`): Final release gate waits for PR-02, PR-03, PR-06, and PR-07 verification on Ubuntu 24.04 / Zorin OS 18.

- [x] **PR01-06** (`VERIFIED`): Redirect `Location` values (path-relative, query-only, fragment-only, origin-relative, network-path, absolute) resolve with `http.resolve_location`. Regression tests in `src/transport/redirect_tests.blood` (merged in PR #2).
- [x] **PR01-07** (`VERIFIED`): RFC 9110 redirect method/body/fragment/total-timeout rules and cross-origin replay/header-allowlist protections (merged in PR #3).
- [x] **ARCH-02** (`VERIFIED`): Shared `ExecutionBroker`, typed `ExecutionPrincipal` / `ExecutionIntent` / `ExecutionPlan` / `ExecutionDecision` / `ExecutionPolicy` (PDP/PEP), common CLI/Desktop execution path, and architectural boundary checks (`scripts/check_architecture.sh`, `src/engine/broker_tests.blood`).
