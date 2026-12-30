#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
SOURCE="$ROOT/AGENTS.generated.md"
MODE="sync"
TARGETS=()
TMP_FILES=()

cleanup() {
  local file
  for file in "${TMP_FILES[@]}"; do
    rm -f -- "$file"
  done
}
trap cleanup EXIT

usage() {
  cat <<'EOF'
Usage: sync-agents.sh [--check|--dry-run] TARGET...
       AGENTS_TARGETS=path1:path2 sync-agents.sh [--check|--dry-run]

Modes:
  default     rebuild AGENTS.generated.md, back up and update targets
  --check     verify generated file and targets are current; no writes
  --dry-run   show what would change; no writes

Targets are required. Pass paths as arguments or set AGENTS_TARGETS.
EOF
}

set_mode() {
  local mode="$1"
  if [ "$MODE" != "sync" ]; then
    echo "choose only one mode: --check or --dry-run" >&2
    exit 1
  fi
  MODE="$mode"
}

while [ "$#" -gt 0 ]; do
  case "$1" in
    --check)
      set_mode "check"
      shift
      ;;
    --dry-run)
      set_mode "dry-run"
      shift
      ;;
    -h|--help)
      usage
      exit 0
      ;;
    --)
      shift
      while [ "$#" -gt 0 ]; do
        TARGETS+=("$1")
        shift
      done
      ;;
    -*)
      echo "unknown option: $1" >&2
      usage >&2
      exit 1
      ;;
    *)
      TARGETS+=("$1")
      shift
      ;;
  esac
done

if [ "${#TARGETS[@]}" -eq 0 ] && [ -n "${AGENTS_TARGETS:-}" ]; then
  IFS=':' read -r -a TARGETS <<< "$AGENTS_TARGETS"
fi

if [ "${#TARGETS[@]}" -eq 0 ]; then
  echo "no targets: pass paths or set AGENTS_TARGETS" >&2
  usage >&2
  exit 1
fi

if [ "$MODE" = "sync" ]; then
  "$ROOT/scripts/merge-agents.sh"
else
  "$ROOT/scripts/check-agents.sh"
fi

resolve_target() {
  local target="$1"
  if [ -L "$target" ]; then
    readlink -f "$target" 2>/dev/null || printf '%s\n' "$target"
  else
    printf '%s\n' "$target"
  fi
}

inspect_target() {
  local target="$1"
  local target_file
  local dir
  target_file="$(resolve_target "$target")"
  dir="$(dirname "$target_file")"

  if [ ! -d "$dir" ]; then
    echo "missing directory: $target" >&2
    return 1
  fi

  if [ ! -e "$target_file" ]; then
    if [ "$MODE" = "check" ]; then
      echo "missing: $target" >&2
      return 1
    fi
    echo "would create: $target"
    return 0
  fi

  if cmp -s "$SOURCE" "$target_file"; then
    echo "match: $target"
    return 0
  fi

  if [ "$MODE" = "check" ]; then
    echo "outdated: $target" >&2
    return 1
  fi
  echo "would update: $target"
  return 0
}

sync_target() {
  local target="$1"
  local target_file
  local dir
  local backup
  local tmp
  target_file="$(resolve_target "$target")"
  dir="$(dirname "$target_file")"

  if [ ! -d "$dir" ]; then
    echo "skip: $target (directory not found)" >&2
    return 1
  fi

  if [ -f "$target_file" ]; then
    backup="$(mktemp "$target_file.bak.XXXXXXXX")"
    if ! cp -p "$target_file" "$backup"; then
      rm -f -- "$backup"
      return 1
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
  TMP_FILES+=("$tmp")
  if ! cp -p "$SOURCE" "$tmp"; then
    return 1
  fi
  if [ -f "$target_file" ]; then
    chmod --reference="$target_file" "$tmp"
  fi
  if ! mv -f "$tmp" "$target_file"; then
    return 1
  fi
  if ! cmp -s "$SOURCE" "$target_file"; then
    echo "verify failed: $target" >&2
    return 1
  fi

  echo "updated: $target"
  return 0
}

failed=0
processed=0
updated=0

for target in "${TARGETS[@]}"; do
  [ -n "$target" ] || continue
  processed=$((processed + 1))

  if [ "$MODE" = "sync" ]; then
    if ! sync_target "$target"; then
      failed=1
      break
    fi
    updated=1
  else
    if ! inspect_target "$target"; then
      failed=1
    fi
  fi
done

if [ "$processed" -eq 0 ]; then
  echo "no targets: pass paths or set AGENTS_TARGETS" >&2
  exit 1
fi

if [ "$MODE" = "check" ] || [ "$MODE" = "dry-run" ]; then
  [ "$failed" -eq 0 ] || exit 1
  exit 0
fi

if [ "$failed" -ne 0 ]; then
  exit 1
fi

if [ "$updated" -eq 0 ]; then
  echo "no targets updated" >&2
  exit 1
fi
