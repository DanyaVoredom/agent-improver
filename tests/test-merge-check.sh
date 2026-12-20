#!/usr/bin/env bash
set -euo pipefail

# shellcheck disable=SC1091
source "$(dirname "${BASH_SOURCE[0]}")/lib.sh"

fixture="$(new_tmp)"
make_fixture "$fixture"

bash "$fixture/scripts/merge-agents.sh"
assert_file_exists "$fixture/AGENTS.generated.md"
assert_file_contains "$fixture/AGENTS.generated.md" "Глобальные команды OpenCode"
assert_file_contains "$fixture/AGENTS.generated.md" "Проверь всё возможное"
assert_cmd_fail "generated file should omit command description metadata" grep -q "<!-- description:" "$fixture/AGENTS.generated.md"
assert_cmd_ok "check should pass after merge" bash "$fixture/scripts/check-agents.sh"

printf '\n- temporary rule\n' >> "$fixture/contract.md"
assert_cmd_fail "check should catch stale generated file" bash "$fixture/scripts/check-agents.sh"

rm -f "$fixture/AGENTS.generated.md"
assert_cmd_fail "check should catch missing generated file" bash "$fixture/scripts/check-agents.sh"

finish
