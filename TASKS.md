# TASKS.md — BloodyHTTP Task Board

Statuses: `NOT STARTED` | `IN PROGRESS` | `VERIFIED` | `BLOCKED` | `DEFERRED`

## Milestone 0 — Technical Proof
- [x] **M0-01** (`VERIFIED`): Audit repo, initialize `/data/OpenBot/Shared/BloodyHTTP`, pin Blood `v0.0.29` via `scripts/bloodw`.
- [x] **M0-02** (`VERIFIED`): Initialize persistent docs (`AGENT_WORKFLOW.md`, `ROADMAP.md`, `TASKS.md`, `WORKLOG.md`, `DECISIONS.md`, `BENCHMARKS.md`, `SECURITY.md`, `CHANGELOG.md`, `docs/research/`) and configure 10-minute OpenBot routine.
- [x] **M0-03** (`VERIFIED`): **Prototype A (HTTP)** — local test server + Blood `pkg/http` GET, POST, headers, query params, JSON body, timeout, error handling (`prototypes/http_proof`, `scripts/test_m0_http.sh`).
- [x] **M0-04** (`VERIFIED` with caveat): **Prototype B (HTTPS & TLS)** — `tls.Unaudited` TLS 1.3 handshake, SAN hostname mismatch rejection, untrusted CA rejection, and `http.Client` fail-closed verified (`prototypes/tls_proof`, `scripts/test_m0_tls.sh`). `tls.awslc` passed `bloodw check` but native link is `BLOCKED` in this container by `/data/.local/clang-env/` header path (see `docs/research/002-m0-tls-findings.md`).
- [ ] **M0-05** (`IN PROGRESS`): **Prototype C (WebSocket)** — local echo server + connect, send/recv, ping/pong, close, disconnect detection, reconnect.
- [ ] **M0-06** (`NOT STARTED`): **Prototype D (Persistence)** — `pkg/bsqlite` CRUD + `pkg/toml` read/write + restart persistence + error recovery.
- [ ] **M0-07** (`NOT STARTED`): Measure baseline cold/warm startup, RSS/PSS, binary size, and document Milestone 0 Go/No-Go + limitations.

## Backlog (Phase 1+)
- [ ] **P1-01** (`NOT STARTED`): Design `src/core/`, `src/transport/`, `src/persistence/`, `src/security/` module boundaries after Milestone 0.
