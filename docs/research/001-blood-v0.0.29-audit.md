# Research 001 — Blood v0.0.29 Package & Capability Audit

- **Date checked:** 2027-01-01
- **Sources:**
  - `https://github.com/anomalyco/blood/releases/tag/v0.0.29`
  - `https://github.com/anomalyco/blood/blob/dev/pkg/README.md`
  - `https://github.com/anomalyco/blood/blob/dev/pkg/http/README.md`
  - `https://github.com/anomalyco/blood/blob/dev/pkg/bsqlite/README.md`
  - `https://github.com/anomalyco/blood/blob/dev/pkg/tls/README.md`

## Findings
1. **`pkg/http`:** Provides HTTP/1.1 & HTTP/2 clients/servers, `http.Client.Reactor(cfg)` (keep-alive pooling, streaming, per-phase timeouts `connect_ms`/`headers_ms`/`idle_ms`/`total_ms`, cancellation, redirect policy), `ClientFetch` (one-shot), SSE, and WebSockets.
2. **`pkg/tls` & `pkg/tls.awslc`:** `tls.awslc.Sys, tls.awslc.Live` provides AWS-LC-backed TLS 1.3 (`allow_ffi: true`, tagged `early`). `pkg/tls` itself is pure Blood and explicitly unaudited.
3. **`pkg/bsqlite`:** Pure-Blood SQLite 3 reader/writer/WAL engine. Note: clock defaults to stopped `2026-12-15 16:00:00 UTC` unless `db.set_clock_wall_ns(...)` is called; random defaults to unseeded unless `db.seed_random()?` is called.
4. **`pkg/ui` & `pkg/ui.app`:** Native GPU-rendered UI (`wgpu-native` + Vulkan/Wayland/X11 on Linux, proven on Zorin OS via `Bloodynotes`). `pkg/ui.desktop` only supports macOS and Windows, so Linux desktop integration (dialogs, clipboard, URLs, keyring) requires a small POSIX shim.
5. **Timing hooks (open question for M0):** `http.Client` enforces `connect_ms`, `headers_ms`, `idle_ms`, `total_ms` timeouts, but we must inspect `pkg/http` source in Milestone 0 to see whether per-phase durations (DNS, TCP, TLS, TTFB) are exposed to callers.
