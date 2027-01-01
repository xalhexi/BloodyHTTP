# CHANGELOG.md

## v1.0.0 (2027-01-01)

### Added
- **Shared Application Engine (`bloodyhttp.engine`):** Unified `AppEngine` coordinating workspace, collections, environments, HTTP execution, redacted SQLite history, and OpenAPI 3.x imports for both Desktop UI and Headless CLI.
- **Headless CLI (`bloodyhttp`):** Full `request`, `run`, and `openapi` subcommands with `--header`, `--body`, `--env`, `--local-dev`, `--stop-on-fail`, `--json`, and nonzero exit codes.
- **Desktop GUI (`bloodyhttp.ui`):** Complete `ui.app` interface with HTTP Studio (method, URL, params, headers, Bearer/Basic/API-Key auth, JSON/Text body + formatter, timeout, strict/local-dev policy toggle), Response Inspector (status, TTFB/transfer/total, Pretty/Raw/Headers/Timing), Socket Lab (live `WsLiveConn`), Collections & Environments, Searchable History, and OpenAPI Import.
- **Linux Packaging:** Added `packaging/linux/bloodyhttp.svg`, updated `bloodyhttp.desktop`, `scripts/package_desktop_linux.sh` (`.deb` + `AppImage` + SHA-256), and `scripts/package_linux.sh` (headless release tarball).

### Security
- Enforced `MAX_REDIRECTS = 5`, `MAX_REQUEST_BYTES = 16 MiB`, per-hop SSRF/scheme validation, and cross-origin credential stripping (including `X-API-Key` and `X-Auth-Token`) in `src/transport/http_driver.blood`.
- Hardened `is_private_or_loopback_host` against trailing-dot hosts (`localhost.`), CGNAT (`100.64.0.0/10`), and IPv4-mapped IPv6 (`::ffff:...`), plus `redact_url_userinfo` for history and exports.
- Preserved full request details (`params`, `headers`, `auth` kind, `body`, `timeout`) in collection TOML export/import while stripping secret values.
