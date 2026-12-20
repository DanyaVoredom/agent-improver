#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
TMP="$(mktemp)"
trap 'rm -f "$TMP"' EXIT

{
  awk '
  /^<!-- commands:(start|end) -->$/ { pending = ""; next }
  /^<!-- description: .* -->$/ { sub(/\n$/, "", pending); next }
  /^$/ { pending = pending "\n"; next }
  { if (started) printf "%s", pending; pending = ""; print; started = 1 }
' "$ROOT/contract.md"
  printf '\n'
  cat "$ROOT/capabilities.md"
} > "$TMP"

if [ ! -f "$ROOT/AGENTS.generated.md" ]; then
  echo "missing file: $ROOT/AGENTS.generated.md. Run scripts/merge-agents.sh" >&2
  exit 1
fi

if ! diff -u "$TMP" "$ROOT/AGENTS.generated.md"; then
  echo "AGENTS.generated.md is out of date. Run scripts/merge-agents.sh" >&2
  exit 1
fi
