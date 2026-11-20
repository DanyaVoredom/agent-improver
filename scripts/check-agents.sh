#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
TMP="$(mktemp)"
trap 'rm -f "$TMP"' EXIT

{
  cat "$ROOT/contract.md"
  printf '\n'
  cat "$ROOT/capabilities.md"
} > "$TMP"

if ! diff -u "$TMP" "$ROOT/AGENTS.md"; then
  echo "AGENTS.md is out of date. Run scripts/merge-agents.sh" >&2
  exit 1
fi
