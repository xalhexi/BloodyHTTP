# BENCHMARKS.md — Measured Performance

All measurements below are from actual execution of the compiled `--release` binary (`./bloodyhttp`, Blood `v0.0.29`) on Linux x86-64.

## Headless CLI (`bloodyhttp.main --release`)

| Metric | Measured Value | Conditions |
|---|---|---|
| Release binary size (`bloodyhttp`) | `6.5 MB` (`6,500 KB` class) | Stripped/unpacked ELF from `--release` |
| Release tarball (`bloodyhttp-1.0.0-linux-x86_64.tar.gz`) | `3.3 MB` | Compressed tarball with docs & `.desktop` |
| Dynamic dependencies (`ldd`) | `libc.so.6`, `libm.so.6`, `ld-linux-x86-64.so.2` | No external runtime shared libraries |
| End-to-end CLI startup + HTTP GET + SQLite history write | `28.75 ms` | Local deterministic Python HTTP server (`127.0.0.1`), `--local-dev --json` |
| HTTP request TTFB (`ttfb_us`) | `2,516 us` (`2.52 ms`) | Same localhost run |
| HTTP total phase (`total_us`) | `2,528 us` (`2.53 ms`) | Same localhost run |

## Desktop GUI (`bloodyhttp.ui.desktop --release`)

| Metric | Status | Notes |
|---|---|---|
| Cold startup to first visible window | **NOT VERIFIED** | Requires native Ubuntu 24.04 / Zorin OS 18 host (container lacks `/usr/include` + Wayland/GL dev headers) |
| Idle memory / CPU | **NOT VERIFIED** | Requires native host launch |
| Large response UI preview cap | `64 KiB` (`65,536 B`) | Truncated in `src/ui/desktop.blood` to prevent UI freeze |
