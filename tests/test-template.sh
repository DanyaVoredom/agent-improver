#!/usr/bin/env bash
set -euo pipefail

# shellcheck disable=SC1091
source "$(dirname "${BASH_SOURCE[0]}")/lib.sh"

fixture="$(new_tmp)"
assert_cmd_ok "new project memory should be created" bash "$ROOT/scripts/new-project-memory.sh" "$fixture"
assert_file_exists "$fixture/AGENTS.md"
assert_file_contains "$fixture/AGENTS.md" "$(basename "$fixture")"

if grep -q '{{' "$fixture/AGENTS.md"; then
  fail "template placeholders should be replaced"
else
  pass
fi

assert_cmd_fail "new project memory should not overwrite existing file" bash "$ROOT/scripts/new-project-memory.sh" "$fixture"

finish
