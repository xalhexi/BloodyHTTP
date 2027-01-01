#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
VERSION="${1:-1.0.0}"
OUT_DIR="$ROOT/dist"
DEB_ROOT="$OUT_DIR/deb-pkg"
APPDIR="$OUT_DIR/BloodyHTTP.AppDir"
DESKTOP_SOURCE="$ROOT/packaging/linux/bloodyhttp.desktop"
ICON_SOURCE="$ROOT/packaging/linux/bloodyhttp.svg"

mkdir -p "$OUT_DIR"

for source in "$DESKTOP_SOURCE" "$ICON_SOURCE"; do
  if [ ! -s "$source" ]; then
    echo "error: required packaging asset missing or empty: $source" >&2
    exit 1
  fi
done

echo "==> Building bloodyhttp.main (--release)"
"$ROOT/scripts/bloodw" build bloodyhttp.main --release
CLI_BIN="$ROOT/bloodyhttp"
if [ ! -x "$CLI_BIN" ]; then
  echo "error: expected built CLI binary at $CLI_BIN" >&2
  exit 1
fi

echo "==> Building bloodyhttp.ui.desktop (--release)"
"$ROOT/scripts/bloodw" build bloodyhttp.ui.desktop --release
GUI_BIN="$ROOT/bloodyhttp.ui"
[ -x "$GUI_BIN" ] || GUI_BIN="$ROOT/bloodyhttp.ui.desktop"
if [ ! -x "$GUI_BIN" ]; then
  echo "error: expected built GUI binary in $ROOT" >&2
  exit 1
fi

echo "==> Inspecting dynamic dependencies"
ldd "$GUI_BIN" || true

echo "==> Staging .deb package ($VERSION)"
rm -rf "$DEB_ROOT"
mkdir -p \
  "$DEB_ROOT/DEBIAN" \
  "$DEB_ROOT/usr/bin" \
  "$DEB_ROOT/usr/share/applications" \
  "$DEB_ROOT/usr/share/icons/hicolor/scalable/apps"

install -m 0755 "$CLI_BIN" "$DEB_ROOT/usr/bin/bloodyhttp"
install -m 0755 "$GUI_BIN" "$DEB_ROOT/usr/bin/bloodyhttp-gui"
install -m 0644 "$DESKTOP_SOURCE" "$DEB_ROOT/usr/share/applications/bloodyhttp.desktop"
install -m 0644 "$ICON_SOURCE" "$DEB_ROOT/usr/share/icons/hicolor/scalable/apps/bloodyhttp.svg"

cat > "$DEB_ROOT/DEBIAN/control" <<EOF
Package: bloodyhttp
Version: $VERSION
Section: devel
Priority: optional
Architecture: amd64
Depends: libc6, libwayland-client0, libx11-6, libxkbcommon0, libgl1, libegl1, libsqlite3-0, ca-certificates
Maintainer: BloodyHTTP <maintainers@bloodyhttp.local>
Description: Native Blood API Client, WebSocket Lab, and Headless Runner
EOF

if ! command -v dpkg-deb >/dev/null 2>&1; then
  echo "error: dpkg-deb is required to build .deb package" >&2
  exit 1
fi
dpkg-deb --build "$DEB_ROOT" "$OUT_DIR/bloodyhttp_${VERSION}_amd64.deb"
(cd "$OUT_DIR" && sha256sum "bloodyhttp_${VERSION}_amd64.deb" > "bloodyhttp_${VERSION}_amd64.deb.sha256")
echo "Built $OUT_DIR/bloodyhttp_${VERSION}_amd64.deb"

echo "==> Staging AppDir ($VERSION)"
rm -rf "$APPDIR"
mkdir -p "$APPDIR/usr/bin" "$APPDIR/usr/share/icons/hicolor/scalable/apps"
install -m 0755 "$CLI_BIN" "$APPDIR/usr/bin/bloodyhttp"
install -m 0755 "$GUI_BIN" "$APPDIR/usr/bin/bloodyhttp-gui"
install -m 0644 "$DESKTOP_SOURCE" "$APPDIR/bloodyhttp.desktop"
install -m 0644 "$ICON_SOURCE" "$APPDIR/bloodyhttp.svg"
install -m 0644 "$ICON_SOURCE" "$APPDIR/.DirIcon"
install -m 0644 "$ICON_SOURCE" "$APPDIR/usr/share/icons/hicolor/scalable/apps/bloodyhttp.svg"

cat > "$APPDIR/AppRun" <<'EOF'
#!/usr/bin/env bash
set -euo pipefail
HERE="$(cd "$(dirname "$0")" && pwd)"
exec "$HERE/usr/bin/bloodyhttp-gui" "$@"
EOF
chmod 0755 "$APPDIR/AppRun"

if ! command -v appimagetool >/dev/null 2>&1; then
  echo "error: appimagetool is required to build AppImage (staged AppDir at $APPDIR)" >&2
  exit 1
fi
ARCH=x86_64 appimagetool "$APPDIR" "$OUT_DIR/BloodyHTTP-${VERSION}-x86_64.AppImage"
(cd "$OUT_DIR" && sha256sum "BloodyHTTP-${VERSION}-x86_64.AppImage" > "BloodyHTTP-${VERSION}-x86_64.AppImage.sha256")
echo "Built $OUT_DIR/BloodyHTTP-${VERSION}-x86_64.AppImage"
