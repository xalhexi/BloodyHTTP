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
- **Context:** Blood `v0.0.29` marks `pkg/tls` and `pkg/tls.awslc` as pre-alpha/unaudited.
- **Decision:** Use `tls.awslc` (backed by AWS-LC) for Milestone 0 Prototype B, verify cert/hostname rejection against local test fixtures, and never ship an unverified TLS path or disable cert validation.
