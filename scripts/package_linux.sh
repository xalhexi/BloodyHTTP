#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
VERSION="${BLOODYHTTP_VERSION:-1.0.0}"
ARCH="linux-x86_64"
PKG_NAME="bloodyhttp-${VERSION}-${ARCH}"
STAGE_DIR="${ROOT_DIR}/dist/${PKG_NAME}"
TAR_PATH="${ROOT_DIR}/dist/${PKG_NAME}.tar.gz"

cd "${ROOT_DIR}"

echo "[1/4] Checking workspace and testing headless packages (uncached)..."
./scripts/bloodw check
BLOOD_NO_VERDICT_CACHE=1 ./scripts/bloodw test bloodyhttp.core bloodyhttp.security bloodyhttp.persistence bloodyhttp.transport bloodyhttp.engine bloodyhttp

echo "[2/4] Building release binary..."
./scripts/bloodw build bloodyhttp.main --release

rm -rf "${STAGE_DIR}"
mkdir -p "${STAGE_DIR}/bin" "${STAGE_DIR}/share/applications"

cp "${ROOT_DIR}/bloodyhttp" "${STAGE_DIR}/bin/bloodyhttp"
chmod 755 "${STAGE_DIR}/bin/bloodyhttp"

cat > "${STAGE_DIR}/share/applications/bloodyhttp.desktop" <<'EOF'
[Desktop Entry]
Name=BloodyHTTP
Comment=Native HTTP, WebSocket, and API Testing Workbench
Exec=bloodyhttp
Terminal=false
Type=Application
Categories=Development;Network;
EOF

cp "${ROOT_DIR}/SECURITY.md" "${STAGE_DIR}/SECURITY.md"
cp "${ROOT_DIR}/CHANGELOG.md" "${STAGE_DIR}/CHANGELOG.md"

echo "[3/4] Creating release tarball..."
tar -czf "${TAR_PATH}" -C "${ROOT_DIR}/dist" "${PKG_NAME}"
sha256sum "${STAGE_DIR}/bin/bloodyhttp" "${TAR_PATH}" > "${ROOT_DIR}/dist/${PKG_NAME}.sha256"

echo "[4/4] Package summary:"
ls -lh "${STAGE_DIR}/bin/bloodyhttp" "${TAR_PATH}"
cat "${ROOT_DIR}/dist/${PKG_NAME}.sha256"
