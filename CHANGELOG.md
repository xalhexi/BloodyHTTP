# CHANGELOG.md

## v1.0.0 (2027-01-01)

### Added
- **Shared Application Engine (`bloodyhttp.engine`):** Unified `AppEngine` coordinating workspace, collections, environments, HTTP execution, redacted SQLite history, and OpenAPI 3.x imports for both Desktop UI and Headless CLI.
- **Headless CLI (`bloodyhttp`):** Full `request`, `run`, and `openapi` subcommands with `--header`, `--body`, `--env`, `--local-dev`, `--stop-on-fail`, `--json`, and nonzero exit codes.
- **Desktop GUI (`bloodyhttp.ui`):** Complete `ui.app` interface with off-thread `std.tasks` HTTP/WS workers (`http_worker_loop` + `ws_worker_loop`), real request cancellation (`Task.cancel` + `scope_token()`), HTTP Studio, Response Inspector, Socket Lab (`WsLiveConn`), startup-loaded & error-surfaced Collections/Environments, Searchable History, and OpenAPI Import.
- **Linux Packaging:** Added `packaging/linux/bloodyhttp.svg`, updated `bloodyhttp.desktop`, `scripts/package_desktop_linux.sh` (`.deb` + `AppImage` + SHA-256), and `scripts/package_linux.sh` (headless release tarball).

### Fixed (Production Readiness PR-01 / PR-02)
- Eliminated duplicate HTTP request execution when SQLite history persistence fails in `AppEngine.execute_http` and `run_observed_for_worker` (`32d315c`).
- Added collision-resistant `safe_storage_stem` (`sanitize_filename` + FNV-1a 32-bit hex tag) for `.col.toml` and `.env.toml` files (`32d315c`).
- Fixed `build_url_with_params` to insert query parameters before `#fragment` and `substitute_vars` to handle unclosed `{{` before valid placeholders (`32d315c`).
- Fixed `http_worker_loop` capture/move rules, removed `Task.join_ok` after consuming `Task.cancel`, and prevented wrong-id `.Cancel` commands from cancelling the active request (`32d315c`).
- Added regression assertion verifying cross-origin redirects strip `Authorization` and `X-API-Key` headers from outgoing requests (`80a997d`).

### Security
- Enforced `MAX_REDIRECTS = 5`, `MAX_REQUEST_BYTES = 16 MiB`, per-hop SSRF/scheme validation, and cross-origin credential stripping (including `X-API-Key` and `X-Auth-Token`) in `src/transport/http_driver.blood`.
- Hardened `is_private_or_loopback_host` against trailing-dot hosts (`localhost.`), CGNAT (`100.64.0.0/10`), and IPv4-mapped IPv6 (`::ffff:...`), plus `redact_url_userinfo` for history and exports.
- Preserved full request details (`params`, `headers`, `auth` kind, `body`, `timeout`) in collection TOML export/import while stripping secret values.
