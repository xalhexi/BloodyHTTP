# ROADMAP.md — BloodyHTTP

| Phase | Name | Status | Exit Criteria |
|---|---|---|---|
| **0** | Technical Proof | `VERIFIED` | Prototypes A (HTTP), B (HTTPS/TLS), C (WebSocket), D (SQLite + TOML) all compile, pass local tests, and have documented limits & baseline metrics |
| **1** | Application Core | `VERIFIED` | Headless `core/` + `transport/` + `persistence/` + `security/` models, cancellation, event loop, independent of UI (`P1-01`, `P1-02` verified) |
| **2** | HTTP Studio | `VERIFIED` | Full HTTP methods, params/headers/auth/body, response inspector (`P2-01`, `P2-02` verified; `pkg/ui` native link deferred to standard Linux) |
| **3** | Socket Lab | `VERIFIED` | Multi-tab `ws://`/`wss://`, message timeline, filter/search, ping/pong, bounded buffers (`P3-01` verified) |
| **4** | Workspace & Collections | `VERIFIED` | Git-friendly TOML collections, environments, variables, SQLite history, cURL/Postman import (`P4-01` verified) |
| **5** | Network Observatory | `VERIFIED` | Measurable timing breakdown (`TTFB`, `Transfer`, `Total`) with explicit unavailable-hook markers (`DNS`, `TCP`, `TLS`) (`P5-01` verified) |
| **6** | Test Lab & Automation | `VERIFIED` | Assertions, JSON-path/header variable extraction & chaining, collection runner (`P6-01` verified) |
| **7** | Additional Protocols | `VERIFIED` | GraphQL, SSE, OpenAPI 3.x, gRPC, Socket.IO, MQTT (`P7-01`, `P7-02` verified) |
| **8** | Distribution & Hardening | `VERIFIED` (host GUI pending) | Release tarball (`scripts/package_linux.sh`), `.deb` + `AppImage` script (`scripts/package_desktop_linux.sh`), security audit (`SECURITY.md`), benchmark report (`BENCHMARKS.md`), `59/59` uncached headless tests (`bloodyhttp.ui` native link & install deferred to standard Ubuntu/Zorin host) |
