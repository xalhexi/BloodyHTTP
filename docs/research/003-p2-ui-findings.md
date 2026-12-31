# Research 003 — Phase 2 `pkg/ui` & `pkg/ui.app` Container Build Findings

- **Date checked:** 2027-01-01
- **Blood version:** `v0.0.29` (`#60aab0c7`)

## What Was Verified
1. **`prototypes/ui_proof` (`pkg/ui` + `pkg/ui.app`):**
   - `bloodw pkg lock` and `bloodw check` **passed** (`11 verified dependencies`, `ui: ffi (13 c_sources, 20 libs)`, `ok: check`).
   - **Host container linker blocker:** `bloodw build ui_proof.main` failed compiling `linux/wayland_stubs.c` because this headless container's `clang` headers live in `/data/.local/clang-env/lib/clang/18/include/__stddef_max_align_t.h` (outside `/usr/lib/` / `/usr/include/`), identical to the `tls.awslc` blocker recorded in `002-m0-tls-findings.md`.

## Decision
- Keep `bloodyhttp` (`workspace.blood`: `core`, `security`, `persistence`, `transport`, `app`) 100% pure Blood so `bloodw check`, `bloodw test`, and `bloodw build bloodyhttp.main` remain green in CI/headless environments.
- Keep `prototypes/ui_proof` as the `pkg/ui` typecheck target in this container; native GUI binary linking will be verified on standard Linux (Zorin/Ubuntu/Debian with `/usr/lib/clang/`).
