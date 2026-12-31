# WORKLOG.md — BloodyHTTP

## Cycle 0 — 2027-01-01 07:06 PHT (Initial Setup & Audit)
- **Environment & Repo Audit:**
  - Confirmed `/data/OpenBot/Shared/BloodyHTTP` did not exist and `xalhexi/BloodyHTTP` had 0 branches.
  - Initialized `/data/OpenBot/Shared/BloodyHTTP` on `main` pointing to `https://github.com/xalhexi/BloodyHTTP.git`.
  - Installed `blood-0.0.29-linux-x86_64.tar.gz` into `/data/.blood/toolchains/v0.0.29` (`blood 0.0.29 #60aab0c7, store vintage #0a10e4f8`), keeping `/data/.blood/default` (`v0.0.26`) untouched for `Bloody-linux`.
  - Added project-local `./scripts/bloodw` pinned to `v0.0.29`.
- **Blood `v0.0.29` Package Audit:**
  - Inspected `pkg/README.md`, `pkg/http/README.md`, `pkg/bsqlite/README.md`, `pkg/tls/README.md` from `anomalyco/blood`.
  - Recorded findings in `docs/research/001-blood-v0.0.29-audit.md`.
- **Persistent Automation:**
  - Configured OpenBot 10-minute interval routine with `bloodyhttp_loop_guard.sh` lockfile guard to prevent overlapping runs.
- **Self-Rating (Baseline 0/100):**
  - Functional: 0/20 | Reliability: 0/15 | Security: 0/20 | Performance: 0/15 | UI/UX: 0/15 | Architecture: 2/10 | Docs: 3/5 → **5/100** (initial scaffolding only; Milestone 0 prototypes next).

## Cycle 1 — 2027-01-01 07:08 PHT (Milestone 0 Prototype A — HTTP)
- **Implemented:** `prototypes/http_proof/` (`package.blood`, `package.lock`, `main.blood`) + `scripts/test_m0_http.sh` (local Python HTTP test server).
- **Verified (`bloodw test` + release binary against local server):**
  - `bloodw check .` → `ok: check`
  - `bloodw test .` → `1 passed, 0 failed` (`http.Client.Stub`)
  - `bloodw build http_proof.main --release` → `GET status=200 hdr=m0-http-proof body={"path": "/ping?from=bloodyhttp", "header": "m0-http-proof"}`, `POST status=201 body={"hello":"bloodyhttp"}`, `TIMEOUT_CAUGHT=true`.
- **Self-Rating (Cycle 1):**
  - Functional: 4/20 | Reliability: 3/15 | Security: 2/20 | Performance: 0/15 | UI/UX: 0/15 | Architecture: 3/10 | Docs: 4/5 → **16/100** (HTTP client proof verified; HTTPS/TLS, WebSocket, persistence, and benchmarks next).

## Cycle 2 — 2027-01-01 07:16 PHT (Milestone 0 Prototype B — HTTPS & TLS)
- **Implemented:** `prototypes/tls_proof/` + `scripts/test_m0_tls.sh` (disposable ECDSA P-256 CA + leaf cert + local Python HTTPS server).
- **Verified (`tls.Unaudited`):** `bloodw check .` + release build + `test_m0_tls.sh` passed: `TLS_VALID=true`, `TLS_BAD_HOST_REJECTED=true`, `TLS_UNTRUSTED_CA_REJECTED=true`, `HTTPS_UNTRUSTED_REJECTED=true`.
- **Blocker Recorded (`tls.awslc`):** `tls.awslc` passed `bloodw pkg lock` and `bloodw check .`, but native link failed in this container because `clang` headers live in `/data/.local/clang-env/lib/clang/18/include/` (outside `/usr/lib/`). Documented in `docs/research/002-m0-tls-findings.md`.
- **Self-Rating (Cycle 2):**
  - Functional: 7/20 | Reliability: 5/15 | Security: 6/20 | Performance: 0/15 | UI/UX: 0/15 | Architecture: 3/10 | Docs: 4/5 → **25/100**.

## Cycle 3 — 2027-01-01 07:19 PHT (Milestone 0 Prototype C — WebSocket)
- **Implemented:** `prototypes/ws_proof/` (`package.blood`, `package.lock`, `main.blood`) + `scripts/test_m0_ws.sh` (local RFC 6455 WebSocket echo/ping/close/drop server).
- **Verified:** `bloodw check .` + release build + `test_m0_ws.sh` passed all 6 assertions: `WS_OPENED=true`, `WS_ECHO=true`, `WS_PONG=true`, `WS_CLOSED=true`, `WS_RECONNECTED=true`, `WS_DROP_DETECTED=true`.
- **Self-Rating (Cycle 3):**
  - Functional: 10/20 | Reliability: 7/15 | Security: 6/20 | Performance: 0/15 | UI/UX: 0/15 | Architecture: 4/10 | Docs: 4/5 → **31/100**.
