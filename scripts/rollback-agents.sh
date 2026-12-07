#!/usr/bin/env bash
set -euo pipefail

LIST=0
TARGETS=()
TMP_FILES=()
trap 'rm -f -- "${TMP_FILES[@]}"' EXIT

usage() {
  cat <<'EOF'
Usage: rollback-agents.sh [--list] TARGET...
       AGENTS_TARGETS=path1:path2 rollback-agents.sh [--list]

Options:
  --list      show available backups, do not restore
  -h, --help  show this help

Targets are required. Pass paths as arguments or set AGENTS_TARGETS.
EOF
}

while [ "$#" -gt 0 ]; do
  case "$1" in
    --list)
      LIST=1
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

resolve_target() {
  local target="$1"
  if [ -L "$target" ]; then
    readlink -f "$target" 2>/dev/null || printf '%s\n' "$target"
  else
    printf '%s\n' "$target"
  fi
}

prune_backups() {
  local target_file="$1"
  local dir="$2"
  while IFS= read -r old; do
    rm -f -- "$old"
  done < <(
    find "$dir" -maxdepth 1 -name "$(basename "$target_file").bak.*" -printf '%T@ %p\n' \
      | sort -rn \
      | tail -n +6 \
      | cut -d' ' -f2-
  )
}

failed=0
processed=0

for target in "${TARGETS[@]}"; do
  [ -n "$target" ] || continue
  processed=$((processed + 1))

  target_file="$(resolve_target "$target")"
  dir="$(dirname "$target_file")"

  if [ ! -d "$dir" ]; then
    echo "missing directory: $target" >&2
    failed=1
    continue
  fi

  mapfile -t backups < <(
    find "$dir" -maxdepth 1 -name "$(basename "$target_file").bak.*" -printf '%T@ %p\n' \
      | sort -rn \
      | cut -d' ' -f2-
  )

  if [ "${#backups[@]}" -eq 0 ]; then
    echo "no backups: $target" >&2
    failed=1
    continue
  fi

  if [ "$LIST" -eq 1 ]; then
    echo "backups for $target:"
    for backup in "${backups[@]}"; do
      printf '  %s\n' "$backup"
    done
    continue
  fi

  latest="${backups[0]}"

  if [ -f "$target_file" ]; then
    safety="$(mktemp "$target_file.bak.XXXXXXXX")"
    if ! cp -p "$target_file" "$safety"; then
      rm -f -- "$safety"
      failed=1
      continue
    fi
  fi

  tmp="$(mktemp "$dir/.AGENTS.restore.XXXXXXXX")"
  TMP_FILES+=("$tmp")
  if ! cp -p "$latest" "$tmp"; then
    failed=1
    continue
  fi
  if [ -f "$target_file" ]; then
    chmod --reference="$target_file" "$tmp"
  fi
  if ! mv -f "$tmp" "$target_file"; then
    failed=1
    continue
  fi
  if ! cmp -s "$latest" "$target_file"; then
    echo "verify failed: $target" >&2
    failed=1
    continue
  fi

  prune_backups "$target_file" "$dir"
  echo "restored: $target from $latest"
done

if [ "$processed" -eq 0 ]; then
  echo "no targets: pass paths or set AGENTS_TARGETS" >&2
  exit 1
fi

exit "$failed"
