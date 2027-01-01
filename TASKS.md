# TASKS.md — BloodyHTTP Task Board

Statuses: `NOT STARTED` | `IN PROGRESS` | `VERIFIED` | `BLOCKED` | `DEFERRED`

## Milestone 0 — Technical Proof
- [x] **M0-01** (`VERIFIED`): Audit repo, initialize `/data/OpenBot/Shared/BloodyHTTP`, pin Blood `v0.0.29` via `scripts/bloodw`.
- [x] **M0-02** (`VERIFIED`): Initialize persistent docs (`AGENT_WORKFLOW.md`, `ROADMAP.md`, `TASKS.md`, `WORKLOG.md`, `DECISIONS.md`, `BENCHMARKS.md`, `SECURITY.md`, `CHANGELOG.md`, `docs/research/`) and configure 10-minute OpenBot routine.
- [x] **M0-03** (`VERIFIED`): **Prototype A (HTTP)** — local test server + Blood `pkg/http` GET, POST, headers, query params, JSON body, timeout, error handling (`prototypes/http_proof`, `scripts/test_m0_http.sh`).
- [x] **M0-04** (`VERIFIED` with caveat): **Prototype B (HTTPS & TLS)** — `tls.Unaudited` TLS 1.3 handshake, SAN hostname mismatch rejection, untrusted CA rejection, and `http.Client` fail-closed verified (`prototypes/tls_proof`, `scripts/test_m0_tls.sh`). `tls.awslc` passed `bloodw check` but native link is `BLOCKED` in this container by `/data/.local/clang-env/` header path (see `docs/research/002-m0-tls-findings.md`).
- [x] **M0-05** (`VERIFIED`): **Prototype C (WebSocket)** — local echo server + `http.WsClient` over `std.sys.Net` TCP: connect, text echo, ping/pong, graceful close, reconnect, and abrupt disconnect detection (`prototypes/ws_proof`, `scripts/test_m0_ws.sh`).
- [x] **M0-06** (`VERIFIED`): **Prototype D (Persistence)** — `pkg/bsqlite` CRUD + restart persistence + SQL error recovery + `pkg/toml` comment-preserving edit & disk roundtrip (`prototypes/persist_proof`, `scripts/test_m0_persist.sh`).
- [x] **M0-07** (`VERIFIED`): **Milestone 0 Baseline & Go/No-Go** — measured release binary sizes (984 KB–1.8 MB) and `persist_proof` median wall (`21.22 ms`) / peak RSS (`6,656 KB`) via `scripts/bench_m0.sh`. **Decision: GO for Phase 1.**

## Phase 1 — Application Core
- [x] **P1-01** (`VERIFIED`): Design and implement `workspace.blood` + `src/core/`, `src/security/`, `src/persistence/`, `src/transport/`, `src/app/` module boundaries with 11 passing unit tests (`bloodw check`, `bloodw test`, `bloodw build bloodyhttp.main`).
- [x] **P1-02** (`VERIFIED`): Implement workspace collection/environment TOML persistence (secret stripping), SQLite request/response history redaction integration, and headless event-loop cancellation/error tests (`16/16` passing unit tests).

## Phase 2 — HTTP Studio
- [x] **P2-01** (`VERIFIED`): Implement HTTP Studio request builder state (`HttpStudioDraft`), auth/body editors, and response inspector (`ResponseInspector`, JSON pretty-printer, case-insensitive search, byte-size/status helpers) in `src/core/studio.blood` + `src/core/studio_tests.blood` (`19/19` tests passing).
- [x] **P2-02** (`VERIFIED` with caveat): Implement `StudioSession` controller (`src/app/studio_controller.blood` + `studio_controller_tests.blood`, `21/21` tests passing) wiring `HttpStudioDraft` + `run_headless_and_record` + `ResponseInspector` + SQLite redaction; verified `prototypes/ui_proof` (`pkg/ui` + `pkg/ui.app`) passes `bloodw check` while native link is `BLOCKED` in this container by `/data/.local/clang-env/` header path (see `docs/research/003-p2-ui-findings.md`).

## Phase 3 — Socket Lab
- [x] **P3-01** (`VERIFIED`): Implement Socket Lab WebSocket session manager (`WsLabManager`, `WsTabState`, `ws://`/`wss://` scheme validation, `WsTimelineFilter` direction/search, `WsPingStats` ping/pong RTT tracking, and bounded buffers) in `src/core/socket_lab.blood` + `src/core/socket_lab_tests.blood` (`25/25` tests passing).

## Phase 4 — Workspace & Collections
- [x] **P4-01** (`VERIFIED`): Implement cURL/Postman import parser (`src/core/importers.blood`), workspace collection/environment manager (`src/persistence/workspace_mgr.blood`), and SQLite history search/filter (`src/persistence/store.blood`) with `30/30` passing unit tests.

## Phase 5 — Network Observatory
- [x] **P5-01** (`VERIFIED`): Implement Network Observatory timing breakdown models (`src/core/observatory.blood`), `execute_http_observed` phase collector (`src/transport/http_driver.blood`), and `StudioSession` observatory integration (`34/34` passing unit tests).

## Phase 6 — Test Lab & Automation
- [x] **P6-01** (`VERIFIED`): Implement Test Lab assertion engine (`src/core/test_lab.blood`), variable extraction/chaining, and collection runner (`src/app/test_runner.blood`) with `39/39` passing unit tests.

## Phase 7 — Additional Protocols
- [x] **P7-01** (`VERIFIED`): Implement GraphQL query/variables builder and Server-Sent Events (SSE) stream parser/state (`src/core/protocols.blood` + `protocols_tests.blood`) with `41/41` passing unit tests.
- [x] **P7-02** (`VERIFIED`): Implement OpenAPI 3.x JSON collection importer (`src/core/openapi.blood`) and gRPC/Socket.IO/MQTT protocol descriptor & frame models (`src/core/protocols_extra.blood`) with `43/43` passing unit tests.

## Phase 8 — Distribution & Hardening
- [x] **P8-01** (`VERIFIED`): Release build (`scripts/package_linux.sh`), security & hardening audit (`SECURITY.md`), and benchmark report (`BENCHMARKS.md`) verified (`59/59` uncached headless unit tests, `6.5 MB` binary, `3.3 MB` tarball).
- [x] **P9-01** (`VERIFIED` headless / `DEFERRED` native GUI host): Moved Desktop HTTP/WS execution off the UI thread (`http_worker_loop` + `ws_worker_loop`), wired real `Task.cancel` + `scope_token()` cancellation, removed unconditional `allow_private_ips: true` Reactor config, enforced `ws://` strict policy (`allow_insecure: policy.allow_private_ips || policy.allow_https_downgrade`), added startup workspace loading + path-traversal sanitization (`sanitize_filename`) + UI persistence error surfacing, and verified `59/59` uncached headless tests + deterministic CLI e2e. Native GUI link, window launch, and `.deb`/`AppImage` install remain for the Zorin/Ubuntu host per `docs/DESKTOP_HOST_VERIFICATION.md`.
