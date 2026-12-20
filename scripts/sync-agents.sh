#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
SOURCE="$ROOT/AGENTS.generated.md"
MODE="sync"
TARGETS=()
TMP_FILES=()
TMP_DIRS=()

cleanup() {
  local file
  local dir
  for file in "${TMP_FILES[@]}"; do
    rm -f -- "$file"
  done
  for dir in "${TMP_DIRS[@]}"; do
    rm -rf -- "$dir"
  done
}
trap cleanup EXIT

usage() {
  cat <<'EOF'
Usage: sync-agents.sh [--check|--dry-run] TARGET...
       AGENTS_TARGETS=path1:path2 sync-agents.sh [--check|--dry-run]

Modes:
  default     rebuild AGENTS.generated.md, back up and update targets and commands/
  --check     verify generated file, targets and commands are current; no writes
  --dry-run   show what would change; no writes

Targets are required. Pass paths as arguments or set AGENTS_TARGETS.
For AGENTS.md targets, command templates from contract.md are synced to
commands/ next to the target.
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

COMMANDS_TMP="$(mktemp -d)"
TMP_DIRS+=("$COMMANDS_TMP")
bash "$ROOT/scripts/render-commands.sh" "$COMMANDS_TMP"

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

commands_dir_for() {
  local target_file="$1"
  if [ "$(basename "$target_file")" != "AGENTS.md" ]; then
    return 1
  fi
  printf '%s/commands\n' "$(dirname "$target_file")"
}

inspect_commands() {
  local commands_dir="$1"
  local command
  local name
  local target
  local failed=0
  for command in "$COMMANDS_TMP"/*.md; do
    [ -f "$command" ] || continue
    name="$(basename "$command")"
    target="$commands_dir/$name"
    if [ ! -f "$target" ]; then
      if [ "$MODE" = "check" ]; then
        echo "missing command: $target" >&2
        failed=1
      else
        echo "would create command: $target"
      fi
    elif ! cmp -s "$command" "$target"; then
      if [ "$MODE" = "check" ]; then
        echo "outdated command: $target" >&2
        failed=1
      else
        echo "would update command: $target"
      fi
    fi
  done
  return "$failed"
}

sync_command() {
  local source="$1"
  local target="$2"
  local dir
  local base
  local backup
  local old
  local tmp
  dir="$(dirname "$target")"
  base="$(basename "$target")"

  if [ -f "$target" ]; then
    if cmp -s "$source" "$target"; then
      return 0
    fi
    backup="$(mktemp "$target.bak.XXXXXXXX")"
    if ! cp -p "$target" "$backup"; then
      rm -f -- "$backup"
      return 1
    fi
    while IFS= read -r old; do
      rm -f -- "$old"
    done < <(
      find "$dir" -maxdepth 1 -name "$base.bak.*" -printf '%T@ %p\n' \
        | sort -rn \
        | tail -n +6 \
        | cut -d' ' -f2-
    )
  fi

  tmp="$(mktemp "$dir/.$base.XXXXXXXX")"
  TMP_FILES+=("$tmp")
  if ! cp -p "$source" "$tmp"; then
    return 1
  fi
  if [ -f "$target" ]; then
    chmod --reference="$target" "$tmp"
  fi
  if ! mv -f "$tmp" "$target"; then
    return 1
  fi
  if ! cmp -s "$source" "$target"; then
    echo "verify failed: $target" >&2
    return 1
  fi
  echo "updated command: $target"
  return 0
}

sync_commands() {
  local commands_dir="$1"
  local command
  local target
  mkdir -p "$commands_dir"
  for command in "$COMMANDS_TMP"/*.md; do
    [ -f "$command" ] || continue
    target="$commands_dir/$(basename "$command")"
    if ! sync_command "$command" "$target"; then
      return 1
    fi
  done
  return 0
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
    if commands_dir="$(commands_dir_for "$(resolve_target "$target")")"; then
      if ! sync_commands "$commands_dir"; then
        failed=1
        break
      fi
    fi
    updated=1
  else
    if ! inspect_target "$target"; then
      failed=1
    fi
    if commands_dir="$(commands_dir_for "$(resolve_target "$target")")"; then
      if ! inspect_commands "$commands_dir"; then
        failed=1
      fi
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
