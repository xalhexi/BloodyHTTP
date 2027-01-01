#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
BLOODW="$ROOT/scripts/bloodw"
TMP_ROOT="$(mktemp -d)"
trap 'rm -rf "$TMP_ROOT"' EXIT

make_mock_blood() {
  local target="$1"
  local ver_line="$2"
  local exit_code="${3:-0}"
  mkdir -p "$(dirname "$target")"
  cat > "$target" <<EOF
#!/usr/bin/env bash
if [ "\${1:-}" = "--version" ]; then
  if [ "$exit_code" -ne 0 ]; then
    exit "$exit_code"
  fi
  printf '%s\n' "$ver_line"
  exit 0
fi
printf 'MOCK_EXEC:%s:%s\n' "$ver_line" "\$*"
EOF
  chmod 0755 "$target"
}

assert_fails() {
  local desc="$1"
  shift
  if "$@" >/dev/null 2>"$TMP_ROOT/err.log"; then
    echo "FAIL ($desc): expected non-zero exit" >&2
    exit 1
  fi
}

assert_ok_ver() {
  local desc="$1"
  local expected_prefix="$2"
  shift 2
  local out
  if ! out="$("$@" 2>"$TMP_ROOT/err.log")"; then
    echo "FAIL ($desc): unexpected failure: $(cat "$TMP_ROOT/err.log")" >&2
    exit 1
  fi
  case "$out" in
    "$expected_prefix"*) ;;
    *)
      echo "FAIL ($desc): expected '$expected_prefix*', got '$out'" >&2
      exit 1
      ;;
  esac
}

# 1. BLOOD_BIN: valid, directory, missing, wrong version, failing --version
GOOD_BIN="$TMP_ROOT/good/blood"
BAD_VER_BIN="$TMP_ROOT/badver/blood"
FAIL_VER_BIN="$TMP_ROOT/failver/blood"
EMPTY_VER_BIN="$TMP_ROOT/emptyver/blood"
make_mock_blood "$GOOD_BIN" "blood 0.0.29 (#mock)"
make_mock_blood "$BAD_VER_BIN" "blood 0.0.26 (#old)"
make_mock_blood "$FAIL_VER_BIN" "blood 0.0.29" 2
make_mock_blood "$EMPTY_VER_BIN" "" 0

assert_ok_ver "BLOOD_BIN valid" "blood 0.0.29" env BLOOD_BIN="$GOOD_BIN" "$BLOODW" --version
assert_fails "BLOOD_BIN directory" env BLOOD_BIN="$TMP_ROOT/good" "$BLOODW" --version
assert_fails "BLOOD_BIN missing" env BLOOD_BIN="$TMP_ROOT/does-not-exist" "$BLOODW" --version
assert_fails "BLOOD_BIN wrong version" env BLOOD_BIN="$BAD_VER_BIN" "$BLOODW" --version
assert_fails "BLOOD_BIN failing --version" env BLOOD_BIN="$FAIL_VER_BIN" "$BLOODW" --version
assert_fails "BLOOD_BIN empty --version" env BLOOD_BIN="$EMPTY_VER_BIN" "$BLOODW" --version

# 2. BLOOD_HOME: valid & wrong version disguised in v0.0.29 dir
BH_GOOD="$TMP_ROOT/bh_good"
BH_SPOOF="$TMP_ROOT/bh_spoof"
make_mock_blood "$BH_GOOD/toolchains/v0.0.29/blood" "blood 0.0.29 (#bh)"
make_mock_blood "$BH_SPOOF/toolchains/v0.0.29/blood" "blood 0.0.26 (#spoof)"

assert_ok_ver "BLOOD_HOME valid" "blood 0.0.29 (#bh)" env -u BLOOD_BIN HOME="$TMP_ROOT/nohome" XDG_DATA_HOME="$TMP_ROOT/noxdg" BLOOD_HOME="$BH_GOOD" "$BLOODW" --version
# Spoofed BLOOD_HOME must be rejected, not trusted by dir name (falls through or fails if no other valid source; with PATH restricted, must fail unless /data/.blood is used—test with BLOOD_BIN unset is tricky when /data/.blood exists, so verify spoofed BLOOD_HOME is NOT executed)
OUT_SPOOF="$(env -u BLOOD_BIN HOME="$TMP_ROOT/nohome" XDG_DATA_HOME="$TMP_ROOT/noxdg" BLOOD_HOME="$BH_SPOOF" "$BLOODW" --version 2>/dev/null || true)"
case "$OUT_SPOOF" in
  *"#spoof"*)
    echo "FAIL: spoofed BLOOD_HOME v0.0.29 directory was executed" >&2
    exit 1
    ;;
esac

# 3. HOME/.blood
H_GOOD="$TMP_ROOT/home_good"
make_mock_blood "$H_GOOD/.blood/toolchains/v0.0.29/blood" "blood 0.0.29 (#home)"
assert_ok_ver "HOME/.blood valid" "blood 0.0.29 (#home)" env -u BLOOD_BIN -u BLOOD_HOME HOME="$H_GOOD" XDG_DATA_HOME="$TMP_ROOT/noxdg" "$BLOODW" --version

# 4. XDG_DATA_HOME
XDG_GOOD="$TMP_ROOT/xdg_good"
make_mock_blood "$XDG_GOOD/blood/toolchains/v0.0.29/blood" "blood 0.0.29 (#xdg)"
assert_ok_ver "XDG_DATA_HOME valid" "blood 0.0.29 (#xdg)" env -u BLOOD_BIN -u BLOOD_HOME HOME="$TMP_ROOT/nohome" XDG_DATA_HOME="$XDG_GOOD" "$BLOODW" --version

# 5. PATH (simulated clean host without /data/.blood or /opt/blood)
CLEAN_BLOODW="$TMP_ROOT/bloodw_clean"
sed -e "s|/data/.blood|$TMP_ROOT/no_data_blood|g" -e "s|/opt/blood|$TMP_ROOT/no_opt_blood|g" "$BLOODW" > "$CLEAN_BLOODW"
chmod 0755 "$CLEAN_BLOODW"

PATH_GOOD_DIR="$TMP_ROOT/path_good"
PATH_BAD_DIR="$TMP_ROOT/path_bad"
make_mock_blood "$PATH_GOOD_DIR/blood" "blood 0.0.29 (#path)"
make_mock_blood "$PATH_BAD_DIR/blood" "blood 0.0.26 (#path-old)"

assert_ok_ver "PATH valid 0.0.29" "blood 0.0.29 (#path)" env -u BLOOD_BIN -u BLOOD_HOME HOME="$TMP_ROOT/nohome" XDG_DATA_HOME="$TMP_ROOT/noxdg" PATH="$PATH_GOOD_DIR:/bin:/usr/bin" "$CLEAN_BLOODW" --version
assert_fails "PATH wrong version 0.0.26" env -u BLOOD_BIN -u BLOOD_HOME HOME="$TMP_ROOT/nohome" XDG_DATA_HOME="$TMP_ROOT/noxdg" PATH="$PATH_BAD_DIR:/bin:/usr/bin" "$CLEAN_BLOODW" --version
assert_fails "no toolchain anywhere" env -u BLOOD_BIN -u BLOOD_HOME HOME="$TMP_ROOT/nohome" XDG_DATA_HOME="$TMP_ROOT/noxdg" PATH="/bin:/usr/bin" "$CLEAN_BLOODW" --version

# 6. /data/.blood (current host environment)
assert_ok_ver "default /data/.blood" "blood 0.0.29" env -u BLOOD_BIN -u BLOOD_HOME HOME="$TMP_ROOT/nohome" XDG_DATA_HOME="$TMP_ROOT/noxdg" PATH="/bin:/usr/bin" "$BLOODW" --version

echo "ok: all bloodw resolution and version-validation tests passed"
