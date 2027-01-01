# SECURITY.md — Security Policy & Enforcement

## Transport & Network Security (Enforced in Code)

1. **Fail-Closed Default (`SecurityPolicy.strict()`):**
   - Blocks `localhost`, `localhost.`, `*.localhost`, `127.0.0.0/8`, `10.0.0.0/8`, `172.16.0.0/12`, `192.168.0.0/16`, `169.254.0.0/16`, `100.64.0.0/10` (CGNAT), `0.0.0.0/8`, `[::1]`, `[::]`, IPv4-mapped IPv6 (`::ffff:...`), and ULA/link-local IPv6 (`fc00::/7`, `fe80::/10`).
   - Private/loopback access requires explicit opt-in (`--local-dev` in CLI or `Policy: Local Dev` toggle in Desktop UI).
   - Non-HTTP(S) schemes (`file://`, etc.) and control characters (`\r`, `\n`, NUL) are rejected.
2. **Redirect Enforcement (`src/transport/http_driver.blood`):**
   - Maximum `5` redirect hops (`MAX_REDIRECTS`).
   - Every redirect `Location` is re-validated against `SecurityPolicy` (blocks SSRF redirects to private/loopback targets).
   - HTTPS -> HTTP downgrade redirects are blocked (`allow_https_downgrade: false`).
   - Cross-origin redirects strip `Authorization`, `Cookie`, `Set-Cookie`, `Proxy-Authorization`, `X-API-Key`, and `X-Auth-Token` (`strip_sensitive_cross_origin: true`).
3. **Size Limits & Resource Cleanup:**
   - Request and response bodies are bounded to `16 MiB` (`16,777,216` bytes).
   - `http.BodyHandle.close_quiet` and `WsLiveConn.close` release sockets on completion, error, and cancellation.
4. **TLS Status:**
   - Certificate verification is enabled by default via system trust roots (`std.sys.TlsRoots`).
   - Currently wired with `tls.Unaudited` (pure-Blood TLS 1.3); no `tls.Disabled` or `verify_cert: false` bypass exists anywhere in `src/`.

## Credentials, History & Exports

- `Authorization`, `Cookie`, `Set-Cookie`, `Proxy-Authorization`, `X-API-Key`, and `X-Auth-Token` are redacted to `[REDACTED]` before writing to SQLite `request_history`.
- Embedded URL `user:pass@` credentials are redacted via `redact_url_userinfo` before persisting to history or exporting collections.
- Collection TOML exports (`export_collection_toml_str`) and Environment TOML exports (`save_environment_toml`) strip secret values (`bearer_token`, `basic_pass`, `api_key_value`, `secret = true` env vars) so secrets are never written to plaintext exports.
- Auth tokens entered in Desktop UI remain session-only in memory.

## Known Remaining Risks

- **DNS Rebinding:** `http.Client.Reactor` enforces `allow_private_ips` at dial time, but synchronous `http.DnsLookup` does not pin resolved IPs across separate requests.
- **Unaudited TLS (`tls.Unaudited`):** Upstream Blood `v0.0.29` marks `pkg/tls` unaudited; `pkg/tls.awslc` should be evaluated on native Linux hosts with full C toolchain headers.
