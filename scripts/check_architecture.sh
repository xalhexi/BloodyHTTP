#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"

FORBIDDEN_REGEX='bloodyhttp\.transport\.execute_http|http\.Client\.(open|open_tls|execute|execute_all|get|post|put|patch|delete|head)|http\.(HttpStream|H2Conn|H2Socket|h3)\.'
FRONTEND_DIRS=("src/app" "src/ui")

if grep -rnE "$FORBIDDEN_REGEX" "${FRONTEND_DIRS[@]}" --include='*.blood'; then
  echo "error: unauthorized direct HTTP transport/client usage found in frontend adapters" >&2
  exit 1
fi

echo "ok: frontend adapters route HTTP execution through bloodyhttp.engine (ExecutionBroker)"
