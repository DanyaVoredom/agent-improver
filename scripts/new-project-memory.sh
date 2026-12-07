#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
TEMPLATE="$ROOT/templates/project-AGENTS.md"
TARGET_DIR="${1:-$PWD}"

usage() {
  cat <<'EOF'
Usage: new-project-memory.sh [DIR]

Creates DIR/AGENTS.md from templates/project-AGENTS.md.
The target directory is created when missing. Existing AGENTS.md is never overwritten.
EOF
}

case "${1:-}" in
  -h|--help)
    usage
    exit 0
    ;;
esac

if [ ! -f "$TEMPLATE" ]; then
  echo "missing template: $TEMPLATE" >&2
  exit 1
fi

mkdir -p "$TARGET_DIR"
TARGET_DIR="$(cd "$TARGET_DIR" && pwd)"
TARGET="$TARGET_DIR/AGENTS.md"

if [ -e "$TARGET" ]; then
  echo "already exists: $TARGET" >&2
  exit 1
fi

project_name="$(basename "$TARGET_DIR")"
date_value="$(date +%F)"
content="$(cat "$TEMPLATE")"
content="${content//'{{PROJECT_NAME}}'/$project_name}"
content="${content//'{{DATE}}'/$date_value}"

printf '%s\n' "$content" > "$TARGET"
echo "created: $TARGET"
