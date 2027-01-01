# ROADMAP.md — BloodyHTTP Final Production Readiness Roadmap

Statuses: `NOT STARTED` | `IN PROGRESS` | `BLOCKED` | `VERIFIED` | `DEFERRED`

| Milestone | Name | Priority | Status | Acceptance Criteria & Evidence |
|---|---|---|---|---|
| **PR-01** | Critical Defect Elimination | CRITICAL | `IN PROGRESS` | Eliminated duplicate HTTP execution when SQLite history persistence fails (`run_observed_for_worker`, `AppEngine.execute_http`), collision-resistant storage stems (`safe_storage_stem`), URL fragment query-insertion bug, nested `{{` variable substitution bug, and `http_worker_loop` cancel/queue races (commit `32d315c`). `64/64` uncached headless tests pass. |
| **PR-02** | Production Transport and TLS | CRITICAL | `BLOCKED` (native `tls.awslc` link) | Redirect security (SSRF, downgrade, max hops, cross-origin `Authorization` / `X-API-Key` stripping verified in `80a997d`), WS strict policy (`ws://` blocked under Strict), and `BodyHandle.close_quiet` verified (`9/9` uncached transport tests). **Production release blocked** until `tls.awslc` is linked & tested on a standard Ubuntu 24.04 / Zorin OS 18 host (container lacks `/usr/include` + external clang header path; Blood `v0.0.29` `packages.md:94` explicitly reserves `tls.Unaudited` for tests). |
| **PR-03** | Desktop GUI Completion | CRITICAL | `BLOCKED` (native GUI host) | `bloodyhttp.ui` passes `./scripts/bloodw check` (`ok: check`) with off-thread `http_worker_loop`/`ws_worker_loop`, real `Task.cancel`, per-request policy, and startup persistence loading. Native link, window launch, and interactive GUI tests require Ubuntu 24.04 / Zorin OS 18 (`docs/DESKTOP_HOST_VERIFICATION.md`). |
| **PR-04** | Data Integrity and Workspace Reliability | HIGH | `VERIFIED` | Collection/environment TOML roundtrips preserve all fields while stripping secrets; history redacts headers & URL userinfo; `sanitize_filename` + `safe_storage_stem` prevent traversal & collisions; SQLite errors never abort or repeat HTTP execution. Verified in `bloodyhttp.persistence` and `bloodyhttp.engine` tests. |
| **PR-05** | Protocol Interoperability | HIGH | `VERIFIED` | Live clients: HTTP/HTTPS (`http.Client`), WebSocket (`http.WsConn`). Importer: OpenAPI 3.x (`$ref`, path/op params, securitySchemes, requestBody, multiple servers, unsupported report). Codec/Parser only: GraphQL, SSE, gRPC, Socket.IO, MQTT. Accurately documented in `README.md`. |
| **PR-06** | Performance and Stability | HIGH | `BLOCKED` (native GUI host) | Headless CLI startup + localhost HTTP `GET` + SQLite write measured (`BENCHMARKS.md`: `28.75 ms` wall, `2,516 us` TTFB). Desktop cold startup, idle RSS/CPU, large-response UI responsiveness, and long-running WS stability require native GUI host. |
| **PR-07** | Distribution and Installation | HIGH | `BLOCKED` (native GUI host) | Headless tarball built and checksummed (`scripts/package_linux.sh`, `dist/bloodyhttp-1.0.0-linux-x86_64.tar.gz`). `.deb` and `AppImage` packaging script (`scripts/package_desktop_linux.sh`) passes `bash -n`, but build/install/launch/uninstall require Ubuntu 24.04 / Zorin OS 18. |
| **PR-08** | Release Candidate & Verification | FINAL GATE | `BLOCKED` | Blocked on PR-02 (`tls.awslc` production TLS), PR-03 (native GUI launch & verification), PR-06 (desktop benchmarks), and PR-07 (`.deb` / `AppImage` install test) on the target Ubuntu 24.04 / Zorin OS 18 host. |


### Newly identified follow-up

- **PR01-06 — Relative redirect resolution (`VERIFIED`):** `resolve_redirect_target` delegates to Blood `http.resolve_location` (RFC 9110 section 10.2.2). Origin comparison uses the same canonical spelling. Covered by `src/transport/redirect_tests.blood`.
