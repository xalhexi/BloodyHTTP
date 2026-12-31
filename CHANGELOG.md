# CHANGELOG.md

## Unreleased
- Implemented Phase 2 HTTP Studio core models (`P2-01`): `HttpStudioDraft` request/auth/body builder and `ResponseInspector` JSON formatter + case-insensitive line search (`19/19` unit tests passing).
- Completed Phase 1 Application Core (`P1-02`): TOML environment/collection persistence with secret stripping, SQLite history redaction integration, and headless event-loop cancellation/error handling (`16/16` unit tests passing).
- Implemented Phase 1 Application Core (`P1-01`): `workspace.blood`, `src/core/`, `src/security/`, `src/persistence/`, `src/transport/`, and `src/app/` with 11 passing unit tests.
- Initialized BloodyHTTP repository, pinned Blood `v0.0.29`, and set up Milestone 0 documentation & autonomous workflow.
