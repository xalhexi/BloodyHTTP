# CHANGELOG.md

## Unreleased
- Completed Phase 8 Distribution & Hardening (`P8-01`): added `scripts/package_linux.sh` (`102 KB` release binary, `54 KB` `.tar.gz` + SHA-256), updated `BENCHMARKS.md` (`1.25 ms` median wall time), and passed Phase 8 security & hardening audit (`43/43` unit tests passing).
- Completed Phase 7 Additional Protocols (`P7-02`): OpenAPI 3.x JSON collection importer (`import_openapi_json`) and gRPC/Socket.IO/MQTT protocol descriptors & frame codecs (`43/43` unit tests passing).
- Implemented Phase 7 Protocols (`P7-01`): `GraphqlPayload` builder/validator (`to_json_body`, `to_request_spec`) and incremental `SseStreamState` parser with bounded eviction (`41/41` unit tests passing).
- Completed Phase 6 Test Lab & Automation (`P6-01`): `AssertionRule`/`evaluate_assertions`, recursive `std.json.Cursor` `extract_json_path`, `apply_extractions` + `resolve_request_vars` variable chaining, and `run_collection_tests` collection runner (`39/39` unit tests passing).
- Completed Phase 5 Network Observatory (`P5-01`): `TimingBreakdown` & bounded `ObservatoryLog` models, `execute_http_observed` TTFB/Transfer phase measurement (with explicit unavailable markers for unexposed `http.Client` DNS/TCP/TLS hooks), and `StudioSession` observatory integration (`34/34` unit tests passing).
- Completed Phase 4 Workspace & Collections (`P4-01`): cURL/Postman importers, `WorkspaceManager` TOML collection/environment persistence, and SQLite history search/filter (`30/30` unit tests passing).
- Completed Phase 3 Socket Lab (`P3-01`): `WsLabManager` multi-tab `ws://`/`wss://` session manager, bounded message timeline, ping/pong RTT tracking, and direction/query filtering (`25/25` unit tests passing).
- Completed Phase 2 HTTP Studio (`P2-02`): `StudioSession` controller wiring draft builder, variable substitution, redacted SQLite history, and `ResponseInspector` (`21/21` unit tests passing), plus `pkg/ui` typecheck proof (`prototypes/ui_proof`).
- Implemented Phase 2 HTTP Studio core models (`P2-01`): `HttpStudioDraft` request/auth/body builder and `ResponseInspector` JSON formatter + case-insensitive line search (`19/19` unit tests passing).
- Completed Phase 1 Application Core (`P1-02`): TOML environment/collection persistence with secret stripping, SQLite history redaction integration, and headless event-loop cancellation/error handling (`16/16` unit tests passing).
- Implemented Phase 1 Application Core (`P1-01`): `workspace.blood`, `src/core/`, `src/security/`, `src/persistence/`, `src/transport/`, and `src/app/` with 11 passing unit tests.
- Initialized BloodyHTTP repository, pinned Blood `v0.0.29`, and set up Milestone 0 documentation & autonomous workflow.
