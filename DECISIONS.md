# DECISIONS.md — Architecture & Toolchain Decisions

## ADR-001: Pin Blood v0.0.29 via Project Wrapper (`scripts/bloodw`)
- **Date:** 2027-01-01
- **Context:** Host container has `v0.0.26` as default for `Bloody-linux`, while BloodyHTTP targets `v0.0.29`.
- **Decision:** Install `v0.0.29` into `/data/.blood/toolchains/v0.0.29` and invoke it via `./scripts/bloodw`.
- **Consequences:** Zero risk of breaking `Bloody-linux`; reproducible compiler version for BloodyHTTP.

## ADR-002: Linux x86-64 First, No CI/CD Yet
- **Date:** 2027-01-01
- **Context:** Blood Windows support is experimental; owner explicitly requested no GitHub Actions or hosted CI at this stage.
- **Decision:** Build, test, and benchmark locally on Linux x86-64 until Milestone 0–7 stabilize.

## ADR-003: Mandatory TLS Security Gate
- **Date:** 2027-01-01
- **Context:** Blood `v0.0.29` `share/guide/packages.md` (line 94) explicitly states: *"Provide `crypto.awslc` and `tls.awslc` (`allow_ffi: true`, backed by AWS-LC + Argon2) for real apps, `tls.Disabled` for no TLS, or our in-progress pure-Blood `*.Unaudited` for tests."*
- **Decision:** Keep production release **BLOCKED** (PR-02 / PR-08) while `src/ui/desktop.blood` and `src/app/main.blood` provide `tls.Unaudited`. Migrate both entrypoints to `tls.awslc.Sys, tls.awslc.Live` and verify cert/hostname/expiry rejection on a standard Ubuntu 24.04 / Zorin OS 18 host where native C FFI linking works. Never ship `tls.Disabled` or disable cert verification.

## ADR-004: Decouple HTTP Execution from History Persistence
- **Date:** 2027-01-01
- **Context:** Previously, `run_observed_for_worker` and `AppEngine.execute_http` fell back to re-running `run_observed` if opening or writing SQLite `request_history` failed, risking duplicate non-idempotent requests (e.g., `POST`).
- **Decision:** Always execute `run_observed` exactly once first, then attempt redacted SQLite persistence only on `.Completed`, surfacing any persistence failure as a non-fatal warning.
