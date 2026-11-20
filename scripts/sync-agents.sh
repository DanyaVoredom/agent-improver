#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
"$ROOT/scripts/merge-agents.sh"

if [ "$#" -gt 0 ]; then
  TARGETS=("$@")
elif [ -n "${AGENTS_TARGETS:-}" ]; then
  IFS=':' read -r -a TARGETS <<< "$AGENTS_TARGETS"
else
  TARGETS=(
    "/root/.config/opencode/AGENTS.md"
    "/home/danypc/.config/opencode/AGENTS.md"
  )
fi

updated=0
for target in "${TARGETS[@]}"; do
  [ -n "$target" ] || continue
  dir="$(dirname "$target")"
  if [ ! -d "$dir" ]; then
    echo "skip: $target (directory not found)" >&2
    continue
  fi
  if [ -f "$target" ]; then
    backup="$(mktemp "$target.bak.XXXXXXXX")"
    if ! cp -p "$target" "$backup"; then
      rm -f "$backup"
      exit 1
    fi
  fi
  cp "$ROOT/AGENTS.md" "$target"
  echo "updated: $target"
  updated=1
done

if [ "$updated" -eq 0 ]; then
  echo "no targets updated" >&2
  exit 1
fi
