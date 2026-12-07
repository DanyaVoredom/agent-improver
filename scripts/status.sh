#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
VERSION_FILE="$ROOT/VERSION"
CONFIG_DIR="${OPENCODE_CONFIG_DIR:-/root/.config/opencode}"
CONFIG_FILE="$CONFIG_DIR/opencode.json"
TARGETS=()
STATUS=0

usage() {
  cat <<'EOF'
Usage: status.sh [TARGET...]
       AGENTS_TARGETS=path1:path2 status.sh

Checks the generated contract, optional sync targets, git repositories,
pre-commit hook, MCP servers and the memory graph. Missing targets are
reported but do not fail the check.
EOF
}

section() {
  printf '\n== %s ==\n' "$1"
}

resolve_target() {
  local target="$1"
  if [ -L "$target" ]; then
    readlink -f "$target" 2>/dev/null || printf '%s\n' "$target"
  else
    printf '%s\n' "$target"
  fi
}

while [ "$#" -gt 0 ]; do
  case "$1" in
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

section "Contract"

if [ -f "$VERSION_FILE" ]; then
  echo "version: $(cat "$VERSION_FILE")"
else
  echo "version: missing"
  STATUS=1
fi

if [ ! -f "$ROOT/AGENTS.generated.md" ]; then
  echo "generated: missing"
  STATUS=1
elif check_output="$(bash "$ROOT/scripts/check-agents.sh" 2>&1)"; then
  echo "generated: ok ($(sha256sum "$ROOT/AGENTS.generated.md" | cut -c1-12))"
else
  echo "generated: outdated"
  printf '%s\n' "$check_output" | sed -n '1,8p' | sed 's/^/  /'
  STATUS=1
fi

section "Targets"

if [ "${#TARGETS[@]}" -eq 0 ]; then
  echo "not specified: pass targets or set AGENTS_TARGETS"
else
  for target in "${TARGETS[@]}"; do
    [ -n "$target" ] || continue
    target_file="$(resolve_target "$target")"
    echo "target: $target"
    if [ ! -e "$target_file" ]; then
      echo "  missing"
      STATUS=1
      continue
    fi
    if cmp -s "$ROOT/AGENTS.generated.md" "$target_file"; then
      echo "  match"
    else
      echo "  outdated"
      STATUS=1
    fi
    echo "  mode: $(stat -c '%a' "$target_file"), backups: $(find "$(dirname "$target_file")" -maxdepth 1 -name "$(basename "$target_file").bak.*" | wc -l)"
  done
fi

section "cdn git"

if git -C "$ROOT" rev-parse --git-dir >/dev/null 2>&1; then
  echo "branch: $(git -C "$ROOT" branch --show-current)"
  echo "dirty: $(git -C "$ROOT" status --porcelain | wc -l)"
  echo "last: $(git -C "$ROOT" log -1 --format='%h %s')"
else
  echo "not a git repository"
fi

section "Pre-commit"

hook="$(git -C "$ROOT" rev-parse --git-path hooks/pre-commit 2>/dev/null || true)"
if [ -z "$hook" ]; then
  echo "missing: run scripts/install-hooks.sh"
else
  case "$hook" in
    /*) ;;
    *) hook="$ROOT/$hook" ;;
  esac
  if [ -x "$hook" ]; then
    echo "installed: $hook"
  else
    echo "missing: run scripts/install-hooks.sh"
  fi
fi

section "OpenCode config repo"

if git -C "$CONFIG_DIR" rev-parse --git-dir >/dev/null 2>&1; then
  echo "branch: $(git -C "$CONFIG_DIR" branch --show-current)"
  echo "dirty: $(git -C "$CONFIG_DIR" status --porcelain | wc -l)"
  if git -C "$CONFIG_DIR" ls-files --error-unmatch AGENTS.md >/dev/null 2>&1; then
    echo "AGENTS.md: tracked (should be ignored)"
    STATUS=1
  elif git -C "$CONFIG_DIR" check-ignore -q AGENTS.md; then
    echo "AGENTS.md: ignored"
  else
    echo "AGENTS.md: not tracked, not ignored"
  fi
else
  echo "not a git repository: $CONFIG_DIR"
fi

section "MCP"

if command -v jq >/dev/null 2>&1 && [ -f "$CONFIG_FILE" ]; then
  if jq -e '.mcp.servers' "$CONFIG_FILE" >/dev/null 2>&1; then
    jq -r '.mcp.servers | to_entries[] | "\(.key): \(if .value.disabled then "disabled" else "enabled" end)"' "$CONFIG_FILE" | sed 's/^/  /'
  else
    echo "mcp.servers: missing"
  fi
else
  echo "config not available: $CONFIG_FILE"
fi

section "Memory"

memory_file="${OPENCODE_MEMORY_FILE:-}"
if [ -z "$memory_file" ] && command -v jq >/dev/null 2>&1 && [ -f "$CONFIG_FILE" ]; then
  memory_file="$(jq -r '.mcp.servers.memory.environment.MEMORY_FILE_PATH // empty' "$CONFIG_FILE" 2>/dev/null || true)"
fi
if [ -z "$memory_file" ]; then
  memory_file="/root/.local/share/opencode/memory/memory.json"
fi

if [ -f "$memory_file" ] && command -v jq >/dev/null 2>&1; then
  if jq -e '.entities' "$memory_file" >/dev/null 2>&1; then
    entities="$(jq '.entities | length' "$memory_file")"
    relations="$(jq '.relations | length' "$memory_file")"
  else
    entities="$(jq -s 'map(select(.type == "entity")) | length' "$memory_file")"
    relations="$(jq -s 'map(select(.type == "relation")) | length' "$memory_file")"
  fi
  echo "file: $memory_file"
  echo "entities: $entities, relations: $relations"
else
  echo "file: missing ($memory_file)"
fi

printf '\n'
if [ "$STATUS" -eq 0 ]; then
  echo "status: ok"
else
  echo "status: attention"
fi
exit "$STATUS"
