# BloodyHTTP

**Every API. Every connection. One workspace.**

A native, local-first API client, WebSocket lab, and headless collection runner powered by [Blood](https://github.com/anomalyco/blood) (`v0.0.29`).

## Architecture

One shared engine (`bloodyhttp.engine`) powers two frontends:

- **Desktop UI (`bloodyhttp.ui`):** Native `ui.app` application (`src/ui/desktop.blood`) with async `std.tasks` HTTP/WS workers (`http_worker_loop` + `ws_worker_loop`), real request cancellation (`Task.cancel` + `scope_token()`), HTTP Studio, Response Inspector, Socket Lab, persistent Collections/Environments, Redacted History, and OpenAPI 3.x Import.
- **Headless CLI (`bloodyhttp`):** Non-interactive CLI (`src/app/main.blood`) for `request`, `run`, and `openapi` workflows with nonzero exit codes and `--json` output.

## Protocol Support Matrix

| Protocol | Status | Details |
|---|---|---|
| **HTTP / HTTPS** | **Supported (Live)** | `http.Client.Reactor` + `open`/`read_body` TTFB/transfer timing, redirect security, cancellation, size caps. |
| **WebSocket (`ws://` / `wss://`)** | **Supported (Live)** | `http.WsConn` RFC 6455 client (`WsLiveConn`), `SecurityPolicy` URL validation, payload bounds, frame log. |
| **OpenAPI 3.x (JSON)** | **Supported** | Local `#/...` `$ref` resolution (external refs rejected), param merging, path params, auth mapping, schema templates, import report. |
| **GraphQL** | **Codec / Builder** | Query/variables/operationName payload builder (`src/core/protocols.blood`); executes over HTTP Studio/CLI. |
| **SSE** | **Parser** | Incremental `text/event-stream` parser (`src/core/protocols.blood`); no live streaming UI tab yet. |
| **gRPC / Socket.IO / MQTT** | **Codec / Experimental** | Wire frame encoders/decoders with strict bounds & malformed-input rejection (`src/core/protocols_extra.blood`); no live transport client. |

## Headless CLI Usage

```bash
./scripts/bloodw build bloodyhttp.main --release
./bloodyhttp --help
./bloodyhttp request GET https://api.example.com/health --json
./bloodyhttp request GET http://127.0.0.1:8080/health --local-dev
./bloodyhttp openapi spec.json --out collection.toml
./bloodyhttp run collection.toml --env dev.env.toml --stop-on-fail --json
```

## Build & Verification

- **Check workspace:** `./scripts/bloodw check`
- **Uncached headless tests:** `BLOOD_NO_VERDICT_CACHE=1 ./scripts/bloodw test bloodyhttp.core bloodyhttp.security bloodyhttp.persistence bloodyhttp.transport bloodyhttp.engine bloodyhttp`
- **Desktop GUI & `.deb` / `AppImage` (Ubuntu 24.04 / Zorin OS 18):** See [docs/DESKTOP_HOST_VERIFICATION.md](docs/DESKTOP_HOST_VERIFICATION.md) and `./scripts/package_desktop_linux.sh 1.0.0`.
- **Headless release tarball:** `./scripts/package_linux.sh 1.0.0`
