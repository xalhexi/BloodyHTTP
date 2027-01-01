#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
VERSION="${1:-1.0.0}"
OUT_DIR="$ROOT/dist"
DEB_ROOT="$OUT_DIR/deb-pkg"
APPDIR="$OUT_DIR/BloodyHTTP.AppDir"

mkdir -p "$OUT_DIR"

echo "==> Building bloodyhttp.ui (--release) on native Linux host"
"$ROOT/scripts/bloodw" build bloodyhttp.ui.desktop --release

if [ ! -x "$ROOT/bloodyhttp.ui" ] && [ ! -x "$ROOT/bloodyhttp" ]; then
  echo "error: expected built GUI binary in $ROOT" >&2
  exit 1
fi
GUI_BIN="$ROOT/bloodyhttp.ui"
[ -x "$GUI_BIN" ] || GUI_BIN="$ROOT/bloodyhttp"

echo "==> Staging .deb package ($VERSION)"
rm -rf "$DEB_ROOT"
mkdir -p "$DEB_ROOT/DEBIAN" "$DEB_ROOT/usr/bin" "$DEB_ROOT/usr/share/applications"
cp "$GUI_BIN" "$DEB_ROOT/usr/bin/bloodyhttp-gui"
chmod 0755 "$DEB_ROOT/usr/bin/bloodyhttp-gui"
cp "$ROOT/packaging/linux/bloodyhttp.desktop" "$DEB_ROOT/usr/share/applications/bloodyhttp.desktop"
cat > "$DEB_ROOT/DEBIAN/control" <<EOF
Package: bloodyhttp
Version: $VERSION
Section: devel
Priority: optional
Architecture: amd64
Depends: libwayland-client0, libx11-6, libgl1
Maintainer: BloodyHTTP <maintainers@bloodyhttp.local>
Description: Native Blood API Client, WebSocket Lab, and Network Observatory
EOF

if command -v dpkg-deb >/dev/null 2>&1; then
  dpkg-deb --build "$DEB_ROOT" "$OUT_DIR/bloodyhttp_${VERSION}_amd64.deb"
  (cd "$OUT_DIR" && sha256sum "bloodyhttp_${VERSION}_amd64.deb" > "bloodyhttp_${VERSION}_amd64.deb.sha256")
  echo "Built $OUT_DIR/bloodyhttp_${VERSION}_amd64.deb"
else
  echo "warn: dpkg-deb not installed; staged .deb tree at $DEB_ROOT"
fi

echo "==> Staging AppDir ($VERSION)"
rm -rf "$APPDIR"
mkdir -p "$APPDIR/usr/bin"
cp "$GUI_BIN" "$APPDIR/usr/bin/bloodyhttp-gui"
cp "$ROOT/packaging/linux/bloodyhttp.desktop" "$APPDIR/bloodyhttp.desktop"
cat > "$APPDIR/AppRun" <<'EOF'
#!/usr/bin/env bash
HERE="$(dirname "$(readlink -f "$0")")"
exec "$HERE/usr/bin/bloodyhttp-gui" "$@"
EOF
chmod 0755 "$APPDIR/AppRun" "$APPDIR/usr/bin/bloodyhttp-gui"

if command -v appimagetool >/dev/null 2>&1; then
  ARCH=x86_64 appimagetool "$APPDIR" "$OUT_DIR/BloodyHTTP-${VERSION}-x86_64.AppImage"
  (cd "$OUT_DIR" && sha256sum "BloodyHTTP-${VERSION}-x86_64.AppImage" > "BloodyHTTP-${VERSION}-x86_64.AppImage.sha256")
  echo "Built $OUT_DIR/BloodyHTTP-${VERSION}-x86_64.AppImage"
else
  echo "warn: appimagetool not installed; staged AppDir at $APPDIR"
fi
