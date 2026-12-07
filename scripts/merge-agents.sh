#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
CONTRACT="$ROOT/contract.md"
CAPABILITIES="$ROOT/capabilities.md"
OUTPUT="$ROOT/AGENTS.generated.md"

for file in "$CONTRACT" "$CAPABILITIES"; do
  if [ ! -f "$file" ]; then
    echo "missing file: $file" >&2
    exit 1
  fi
done

{
  cat "$CONTRACT"
  printf '\n'
  cat "$CAPABILITIES"
} > "$OUTPUT"
