# Research 002 — Milestone 0 TLS Findings (`tls.awslc` vs `tls.Unaudited`)

- **Date checked:** 2027-01-01
- **Blood version:** `v0.0.29` (`#60aab0c7`)

## What Was Verified
1. **`pkg/tls` + `pkg/http` (`tls.Unaudited`):**
   - Compiled and passed all 4 local checks (`prototypes/tls_proof`, `scripts/test_m0_tls.sh`):
     - `TLS_VALID=true` (TLS 1.3 handshake + encrypted record roundtrip with explicit CA `TrustStore` and matching SAN `localhost`)
     - `TLS_BAD_HOST_REJECTED=true` (rejected `wrong.example.test`)
     - `TLS_UNTRUSTED_CA_REJECTED=true` (rejected empty `TrustStore`)
     - `HTTPS_UNTRUSTED_REJECTED=true` (`http.Client.Reactor` failed closed on untrusted local HTTPS server)
2. **`pkg/tls.awslc` (`allow_ffi: true`):**
   - `bloodw pkg lock` and `bloodw check .` **passed** (`6 verified dependencies`, `tls.awslc: ffi (1 c_source, 6 libs)`).
   - **Host container linker blocker:** `bloodw build` refused `tls.awslc`'s `tls_shim.c` because this headless container's `clang` headers live in `/data/.local/clang-env/lib/clang/18/include/__stdarg___gnuc_va_list.h`, which is outside `/usr/lib/` / `/usr/include/`.

## Implications & Decision
- `tls.Unaudited` is **not** cleared for production (explicitly unaudited in Blood `v0.0.29`).
- `tls.awslc` is the production target on standard Linux (Zorin/Ubuntu/Debian where system `clang` headers live in `/usr/lib/clang/`), and must be link-tested on a standard Linux host before release.
