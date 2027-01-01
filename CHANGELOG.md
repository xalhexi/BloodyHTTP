# CHANGELOG.md

## Unreleased
- Architecture: added shared `ExecutionBroker`, typed `ExecutionPrincipal` / `ExecutionIntent` / `ExecutionPlan` / `ExecutionDecision` / `ExecutionPolicy` (PDP/PEP), unified CLI and Desktop execution path, and `scripts/check_architecture.sh` boundary check.
- Foundation: updated `src/ui/package.blood` and `scripts/package_desktop_linux.sh` to target `bloodyhttp.ui.main` -> `bloodyhttp-gui`, and made `scripts/bloodw` portable across `BLOOD_BIN`, `BLOOD_HOME`, `~/.blood`, and `PATH` (PR #4).
- Security: cross-origin redirects that would replay a body or write method are now blocked by default, and only allowlisted headers are forwarded across origins (PR #3).
- Redirects: 301/302 now rewrite only POST to GET, so PUT, PATCH, and DELETE keep their method and body; a rewrite to GET drops content headers; fragments are inherited (RFC 9110); `total_ms` bounds the whole redirect chain (PR #3).
- Fixed path-relative, query-only, and fragment-only HTTP redirects resolving against the origin instead of the current URL (PR01-06, PR #2).
- Redirect `Location` values with userinfo, whitespace or control bytes, or a non-HTTP scheme are now rejected.

## v1.0.0 (2027-01-01)

> **Release status:** implementation milestone only. This changelog entry does not indicate that a public production release has been approved or published. See [ROADMAP.md](ROADMAP.md); PR-08 remains blocked until all production gates are verified.

### Added
- **Shared Application Engine (`bloodyhttp.engine`):** Unified `AppEngine` coordinating workspace, collections, environments, HTTP execution, redacted SQLite history, and OpenAPI 3.x imports for both Desktop UI and Headless CLI.
- **Headless CLI (`bloodyhttp`):** `request`, `run`, and `openapi` workflows with nonzero exit codes and `--json` output.
- **Desktop GUI implementation (`bloodyhttp.ui`):** HTTP Studio, Response Inspector, Socket Lab, collections/environments, history, OpenAPI import, and asynchronous HTTP/WS workers. **Native linking, launch, and interactive verification remain pending** (PR-03).
- **Linux packaging scripts:** Headless tarball and desktop `.deb` / AppImage staging scripts. Desktop package installation and runtime verification remain pending (PR-07).

### Fixed
- Eliminated duplicate HTTP request execution when SQLite history persistence fails.
- Added collision-resistant storage stems for collection and environment files.
- Fixed URL fragment query insertion and nested/unclosed variable substitution edge cases.
- Fixed HTTP worker cancellation/queue races and mismatched cancellation handling.
- Added redirect credential-stripping regression assertions.

### Security
- Enforced redirect limits, per-hop URL policy checks, downgrade blocking, cross-origin credential stripping, request/response limits, and history redaction.
- **Production TLS remains blocked:** executable entrypoints still use the upstream unaudited TLS backend. See [SECURITY.md](SECURITY.md) and ADR-003 in [DECISIONS.md](DECISIONS.md).

### Verification boundary
- Headless test and CLI evidence is recorded in [WORKLOG.md](WORKLOG.md) and [BENCHMARKS.md](BENCHMARKS.md).
- The native desktop GUI, production TLS backend, desktop performance, and installers have not yet passed the final host verification gate.
