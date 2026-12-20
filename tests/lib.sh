#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
PASS=0
FAIL=0
TMP_DIRS=()

cleanup() {
  local dir
  if [ "${#TMP_DIRS[@]}" -gt 0 ]; then
    for dir in "${TMP_DIRS[@]}"; do
      rm -rf -- "$dir"
    done
  fi
}
trap cleanup EXIT

new_tmp() {
  local dir
  dir="$(mktemp -d /tmp/opencode/agent-improver-test.XXXXXX)"
  TMP_DIRS+=("$dir")
  printf '%s\n' "$dir"
}

pass() {
  PASS=$((PASS + 1))
}

fail() {
  FAIL=$((FAIL + 1))
  echo "FAIL: $*" >&2
}

assert_eq() {
  local expected="$1"
  local actual="$2"
  local message="$3"
  if [ "$expected" = "$actual" ]; then
    pass
  else
    fail "$message: expected '$expected', got '$actual'"
  fi
}

assert_file_exists() {
  if [ -f "$1" ]; then
    pass
  else
    fail "missing file: $1"
  fi
}

assert_file_contains() {
  if grep -q -- "$2" "$1"; then
    pass
  else
    fail "file $1 does not contain: $2"
  fi
}

assert_cmd_ok() {
  local message="$1"
  shift
  if "$@" >/dev/null 2>&1; then
    pass
  else
    fail "$message"
  fi
}

assert_cmd_fail() {
  local message="$1"
  shift
  if "$@" >/dev/null 2>&1; then
    fail "$message"
  else
    pass
  fi
}

make_fixture() {
  local dir="$1"
  mkdir -p "$dir/scripts"
  cp "$ROOT/contract.md" "$dir/contract.md"
  cp "$ROOT/capabilities.md" "$dir/capabilities.md"
  cp "$ROOT/scripts/merge-agents.sh" "$dir/scripts/"
  cp "$ROOT/scripts/check-agents.sh" "$dir/scripts/"
  cp "$ROOT/scripts/render-commands.sh" "$dir/scripts/"
  cp "$ROOT/scripts/sync-agents.sh" "$dir/scripts/"
  cp "$ROOT/scripts/rollback-agents.sh" "$dir/scripts/"
  chmod +x "$dir/scripts/"*.sh
}

finish() {
  echo "  $PASS passed, $FAIL failed"
  [ "$FAIL" -eq 0 ]
}
