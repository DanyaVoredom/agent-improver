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
printf 'old content\n' > "$target"
chmod 600 "$target"

bash "$fixture/scripts/sync-agents.sh" "$target"
printf 'bad content\n' > "$target"

list_output="$(bash "$fixture/scripts/rollback-agents.sh" --list "$target" 2>&1)"
case "$list_output" in
  *"AGENTS.md.bak."*) pass ;;
  *) fail "rollback --list should show backups" ;;
esac

bash "$fixture/scripts/rollback-agents.sh" "$target"
assert_eq "old content" "$(cat "$target")" "rollback should restore latest backup"
assert_eq "600" "$(stat -c '%a' "$target")" "rollback should preserve mode"
assert_eq "2" "$(find "$target_dir" -maxdepth 1 -name 'AGENTS.md.bak.*' | wc -l | tr -d ' ')" "rollback should create a safety backup"

missing_dir="$fixture/missing"
mkdir -p "$missing_dir"
missing_target="$missing_dir/AGENTS.md"
printf 'no backups here\n' > "$missing_target"
assert_cmd_fail "rollback should fail without backups" bash "$fixture/scripts/rollback-agents.sh" "$missing_target"
assert_cmd_fail "rollback should fail without targets" bash "$fixture/scripts/rollback-agents.sh"

finish
