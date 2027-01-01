# Desktop GUI Host Verification Checklist (Ubuntu 24.04 / Zorin OS)

## Why Native Linking Is Blocked in the Build Container
In the container environment, `/data/.local/bin/clang` resolves C stddef headers from `/data/.local/clang-env/lib/clang/18/include/__stddef_max_align_t.h`. Blood `v0.0.29` rejects external C FFI `#include` paths outside the cached package root:
- `pkg/ui` (`linux/wayland_stubs.c` and 12 other C sources) fails native link with `clang exited 2`.
- `pkg/tls.awslc` fails native link for the same `/data/.local/clang-env/` header-path reason.

## Exact Steps to Run on a Standard Ubuntu / Zorin Host
1. **Prerequisites:** Install `clang`, `libwayland-dev`, `libx11-dev`, `libgl-dev`, `libvulkan-dev`, `dpkg-deb`, and `appimagetool`.
2. **Type-check & uncached tests:**
   ```bash
   ./scripts/bloodw check
   BLOOD_NO_VERDICT_CACHE=1 ./scripts/bloodw test
   ```
3. **Build & launch the real desktop window:**
   ```bash
   ./scripts/bloodw build bloodyhttp.ui.desktop --release
   ./bloodyhttp.ui
   ```
4. **Verify interactive end-to-end GUI flows:**
   - Main window (`1200x780`, title `BloodyHTTP`) renders and responds to clicks and keyboard input.
   - HTTP Studio: cycle method, enter `https://httpbin.org/get`, click **Send**, verify status/body/TTFB+Transfer timing and history persistence.
   - Strict policy check: enter `http://127.0.0.1:8080/test`, click **Send**, verify `Blocked: private or loopback host blocked by SecurityPolicy` appears.
   - Socket Lab: open `wss://echo.websocket.events`, send a message, verify frame log.
   - OpenAPI Import: paste an OpenAPI 3.x JSON spec, click **Import OpenAPI JSON**, verify imported/unsupported counts.
5. **Build & test `.deb` + `AppImage` installation:**
   ```bash
   ./scripts/package_desktop_linux.sh 1.0.0
   sudo dpkg -i dist/bloodyhttp_1.0.0_amd64.deb
   bloodyhttp-gui
   sudo dpkg -r bloodyhttp
   ```
6. **Measure desktop performance:**
   - Record cold startup time to first window paint, idle RSS (`ps -o rss= -p <pid>`), CPU%, large response handling, and long-running WS session stability in `BENCHMARKS.md`.
