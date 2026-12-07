#!/usr/bin/env bash
set -euo pipefail

# shellcheck disable=SC1091
source "$(dirname "${BASH_SOURCE[0]}")/lib.sh"

fixture="$(new_tmp)"
make_fixture "$fixture"
bash "$fixture/scripts/merge-agents.sh"

target_dir="$fixture/target"
mkdir -p "$target_dir"
target="$target_dir/AGENTS.md"
cp "$fixture/AGENTS.generated.md" "$target"

config_dir="$fixture/config"
mkdir -p "$config_dir"
memory_file="$fixture/memory.json"
printf '{"entities":[],"relations":[]}\n' > "$memory_file"

if status_output="$(OPENCODE_CONFIG_DIR="$config_dir" OPENCODE_MEMORY_FILE="$memory_file" bash "$ROOT/scripts/status.sh" "$target" 2>&1)"; then
  pass
else
  fail "status should pass for matching target"
fi
case "$status_output" in
  *"status: ok"*) pass ;;
  *) fail "status should report ok" ;;
esac

printf 'changed\n' >> "$target"
if status_output="$(OPENCODE_CONFIG_DIR="$config_dir" OPENCODE_MEMORY_FILE="$memory_file" bash "$ROOT/scripts/status.sh" "$target" 2>&1)"; then
  fail "status should fail for outdated target"
else
  pass
fi
case "$status_output" in
  *"outdated"*) pass ;;
  *) fail "status should report outdated target" ;;
esac

finish
