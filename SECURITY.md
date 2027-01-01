# SECURITY.md — Security Policy & Enforcement

## Transport & Network Security (Enforced in Code)

1. **Fail-Closed Default (`SecurityPolicy.strict()`):**
   - Blocks `localhost`, `localhost.`, `*.localhost`, `127.0.0.0/8`, `10.0.0.0/8`, `172.16.0.0/12`, `192.168.0.0/16`, `169.254.0.0/16`, `100.64.0.0/10` (CGNAT), `0.0.0.0/8`, `224.0.0.0/4` / `240.0.0.0/4` (multicast/broadcast), `[::1]`, `[::]`, `0:0:0:0:0:0:0:1`, IPv4-mapped IPv6 (`::ffff:...`), IPv6 zone IDs (`%eth0`), and ULA/link-local IPv6 (`fc00::/7`, `fe80::/10`).
   - Desktop UI and CLI both enforce the selected `Strict` or `Local Dev` policy per request in `http.Client.Reactor(reactor_config_for_policy(policy))` and `WsLiveConn.connect` (`allow_insecure: policy.allow_private_ips || policy.allow_https_downgrade`).
   - Strict policy blocks plaintext `ws://` (requires `wss://` unless `Local Dev` is enabled).
   - Private/loopback access requires explicit opt-in (`--local-dev` in CLI or `Policy: Local Dev` toggle in Desktop UI).
   - Non-HTTP(S) schemes (`file://`, etc.) and control characters (`\r`, `\n`, NUL) are rejected.
2. **Redirect Enforcement (`src/transport/http_driver.blood`):**
   - Maximum `5` redirect hops (`MAX_REDIRECTS`).
   - Method: 303 turns every method except `HEAD` into `GET`; 301/302 turn only `POST` into `GET`; 307/308 keep the method. A rewrite to `GET` drops the body and content headers.
   - Cross-origin replay is blocked (`allow_cross_origin_body_replay: false` in both `Strict` and `Local Dev`): if a redirect to another origin would keep a request body, or a method other than `GET`, `HEAD`, or `OPTIONS`, the request fails with `SecurityBlocked` before anything is sent there. An origin is scheme, host, and port, so `http` to `https` on the same host also counts.
   - Opting in (`allow_cross_origin_body_replay = true`, in code only; no CLI flag or UI toggle) resends the method and body. Credential and unlisted headers are still dropped (the body's own `Content-Type` is set from the body type, not copied from the caller's headers). The opt-in does not relax private-IP or HTTPS-downgrade blocking.
   - Same-origin redirects keep the method, body, headers, and auth (subject to the method rules above).
   - `total_ms` bounds the whole redirect chain.
   - Every redirect `Location` is re-validated against `SecurityPolicy` (blocks SSRF redirects to private/loopback targets).
   - HTTPS -> HTTP downgrade redirects are blocked (`allow_https_downgrade: false`).
   - Cross-origin redirects drop configured auth and forward only these caller headers: `Accept`, `Accept-Encoding`, `Accept-Language`, `User-Agent` (`strip_sensitive_cross_origin: true`). All other headers, including `Content-Type`, `Content-Encoding`, `Content-Language` and custom ones, are removed and stay removed for later hops. Secrets placed by the caller in an allowlisted header or in a URL are not detected.
3. **Size Limits & Resource Cleanup:**
   - Request and response bodies are bounded to `16 MiB` (`16,777,216` bytes).
   - `http.BodyHandle.close_quiet` and `WsLiveConn.close` release sockets on completion, error, and cancellation.
4. **TLS Status (`BLOCKED` for public production release):**
   - Certificate verification is enabled by default via system trust roots (`std.sys.TlsRoots`).
   - Currently wired with `tls.Unaudited` in `src/ui/desktop.blood:1624` and `src/app/main.blood:490`; no `tls.Disabled` or `verify_cert: false` bypass exists anywhere in `src/`.
   - Blood `v0.0.29` `share/guide/packages.md` (line 94) explicitly documents `tls.Unaudited` as intended for **tests** and `tls.awslc` (`allow_ffi: true`) for **real apps**. Production release remains `BLOCKED` until `tls.awslc` is linked and verified on a standard Ubuntu 24.04 / Zorin OS 18 host.

## Credentials, History & Exports

- `Authorization`, `Cookie`, `Set-Cookie`, `Proxy-Authorization`, `X-API-Key`, and `X-Auth-Token` are redacted to `[REDACTED]` before writing to SQLite `request_history`.
- Embedded URL `user:pass@` credentials are redacted via `redact_url_userinfo` before persisting to history or exporting collections.
- Collection TOML exports (`export_collection_toml_str`) and Environment TOML exports (`save_environment_toml`) strip secret values (`bearer_token`, `basic_pass`, `api_key_value`, `secret = true` env vars) so secrets are never written to plaintext exports.
- **Path Traversal Prevention:** `sanitize_filename` in `src/persistence/workspace_mgr.blood` sanitizes collection and environment names before building `.col.toml` / `.env.toml` filesystem paths.

## Known Remaining Risks

- **DNS Rebinding:** `http.Client.Reactor` enforces `allow_private_ips` at dial time, but synchronous `http.DnsLookup` does not pin resolved IPs across separate requests.
- **Unaudited TLS (`tls.Unaudited`):** Upstream Blood `v0.0.29` marks `pkg/tls` unaudited; `pkg/tls.awslc` should be evaluated on native Linux hosts with full C toolchain headers.
