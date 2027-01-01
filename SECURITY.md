# SECURITY.md — Security Policy & Audit Status

## Blood `v0.0.29` TLS & Crypto Status
- Upstream Blood `v0.0.29` release notes state: *"Crypto and TLS (`std.crypto`, `pkg/crypto`, `pkg/bls`, `pkg/jwt`, `pkg/kzg`, `pkg/merkle`, `pkg/secp256k1`, `pkg/tls`) and their bindings are unaudited; do not use in production."*
- `pkg/tls.awslc` wraps AWS-LC (`allow_ffi: true`) and is tagged `(early)` in `pkg/README.md`.
- **Policy:** Milestone 0 Prototype B will explicitly test valid cert acceptance, invalid/self-signed rejection, expired cert rejection, and hostname mismatch rejection before any release decision.

## Credential & Data Rules
- Never commit `.env`, API keys, tokens, or private keys.
- Redact `Authorization`, `Cookie`, and `Set-Cookie` in logs and crash dumps.
- Strip sensitive headers on cross-origin redirects (`http.Client` `strip_sensitive_cross_origin: true`).
- Reject HTTPS→HTTP downgrades by default (`allow_https_downgrade: false`).

## Audit Status
- **Phase 3 (`P3-01`, `d14907d`):** `PASS` — `ws://`/`wss://` scheme validation enforced, no disabled TLS/cert flags in `src/`, no hardcoded secrets or credentials, `25/25` unit tests passing.
- **Phase 5 (`P5-01`):** `PASS` — `http.Client.open` + `read_body` streaming with `BodyHandle.close_quiet` leak-safe cleanup, `max_response_bytes` enforcement, no disabled TLS/cert flags in `src/`, no secrets, `34/34` unit tests passing.

- **Phase 8 (`P8-01`, v1.0.0 readiness):** `PASS` — automated scan across `src/` found zero `tls.Disabled`, `allow_https_downgrade: true`, `verify_cert: false`, or hardcoded secrets/keys; `git diff --check` clean; zero tracked binaries; `43/43` unit tests and `--release` packaging (`scripts/package_linux.sh`) verified.
