#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
SOURCE="$ROOT/AGENTS.generated.md"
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
  target_file="$target"
  if [ -L "$target" ]; then
    target_file="$(readlink -f "$target")"
  fi
  dir="$(dirname "$target_file")"
  if [ ! -d "$dir" ]; then
    echo "skip: $target (directory not found)" >&2
    continue
  fi

  if [ -f "$target_file" ]; then
    backup="$(mktemp "$target_file.bak.XXXXXXXX")"
    if ! cp -p "$target_file" "$backup"; then
      rm -f "$backup"
      exit 1
    fi
    while IFS= read -r old; do
      rm -f -- "$old"
    done < <(
      find "$dir" -maxdepth 1 -name "$(basename "$target_file").bak.*" -printf '%T@ %p\n' \
        | sort -rn \
        | tail -n +6 \
        | cut -d' ' -f2-
    )
  fi

  tmp="$(mktemp "$dir/.AGENTS.XXXXXXXX")"
  if ! cp -p "$SOURCE" "$tmp"; then
    rm -f "$tmp"
    exit 1
  fi
  if [ -f "$target_file" ]; then
    chmod --reference="$target_file" "$tmp"
  fi
  if ! mv -f "$tmp" "$target_file"; then
    rm -f "$tmp"
    exit 1
  fi
  if ! cmp -s "$SOURCE" "$target_file"; then
    echo "verify failed: $target" >&2
    exit 1
  fi

  echo "updated: $target"
  updated=1
done

if [ "$updated" -eq 0 ]; then
  echo "no targets updated" >&2
  exit 1
fi
