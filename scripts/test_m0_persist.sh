#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
BIN="$ROOT/target/persist_proof"
TMP="/tmp/bloodyhttp_m0_persist"

rm -rf "$TMP"
mkdir -p "$TMP"
trap 'rm -rf "$TMP"' EXIT

OUT=$("$BIN")
echo "$OUT"
echo "$OUT" | grep -q "SQLITE_ERR_RECOVERED=true"
echo "$OUT" | grep -q "SQLITE_PERSISTED=true"
echo "$OUT" | grep -q "TOML_PERSISTED=true"
echo "PASS: Prototype D SQLite + TOML persistence verified"
