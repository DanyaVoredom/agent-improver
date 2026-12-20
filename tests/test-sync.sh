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
printf 'old\n' > "$target"
chmod 600 "$target"

bash "$fixture/scripts/sync-agents.sh" "$target"
assert_cmd_ok "sync should write generated content" cmp -s "$fixture/AGENTS.generated.md" "$target"
assert_eq "600" "$(stat -c '%a' "$target")" "sync should preserve mode"
assert_eq "1" "$(find "$target_dir" -maxdepth 1 -name 'AGENTS.md.bak.*' | wc -l | tr -d ' ')" "sync should create one backup"
assert_file_exists "$target_dir/commands/check.md"
assert_file_exists "$target_dir/commands/push.md"
assert_file_contains "$target_dir/commands/check.md" "description: Проверить проект или область на проблемы"
assert_file_contains "$target_dir/commands/check.md" "Проверь всё возможное"
assert_file_contains "$target_dir/commands/push.md" "Создай коммит"

assert_cmd_ok "check should pass for matching target" bash "$fixture/scripts/sync-agents.sh" --check "$target"

printf 'old command\n' > "$target_dir/commands/check.md"
command_before="$(sha256sum "$target_dir/commands/check.md" | cut -d' ' -f1)"
assert_cmd_fail "check should fail for outdated command" bash "$fixture/scripts/sync-agents.sh" --check "$target"
assert_cmd_ok "dry-run should succeed with outdated command" bash "$fixture/scripts/sync-agents.sh" --dry-run "$target"
command_after="$(sha256sum "$target_dir/commands/check.md" | cut -d' ' -f1)"
assert_eq "$command_before" "$command_after" "dry-run should not modify commands"
bash "$fixture/scripts/sync-agents.sh" "$target"
assert_file_contains "$target_dir/commands/check.md" "Проверь всё возможное"
assert_cmd_ok "check should pass after command sync" bash "$fixture/scripts/sync-agents.sh" --check "$target"
printf 'changed\n' >> "$target"
assert_cmd_fail "check should fail for outdated target" bash "$fixture/scripts/sync-agents.sh" --check "$target"

before="$(sha256sum "$target" | cut -d' ' -f1)"
assert_cmd_ok "dry-run should succeed" bash "$fixture/scripts/sync-agents.sh" --dry-run "$target"
after="$(sha256sum "$target" | cut -d' ' -f1)"
assert_eq "$before" "$after" "dry-run should not modify target"

assert_cmd_fail "sync should fail without targets" bash "$fixture/scripts/sync-agents.sh"
assert_cmd_fail "sync should fail for missing directory" bash "$fixture/scripts/sync-agents.sh" "$fixture/missing/AGENTS.md"

real_dir="$fixture/real"
mkdir -p "$real_dir"
real="$real_dir/AGENTS.md"
printf 'real old\n' > "$real"
chmod 640 "$real"
link="$fixture/link.md"
ln -s "$real" "$link"
bash "$fixture/scripts/sync-agents.sh" "$link"
assert_cmd_ok "sync should preserve symlink" test -L "$link"
assert_cmd_ok "sync should update symlink target" cmp -s "$fixture/AGENTS.generated.md" "$real"
assert_eq "640" "$(stat -c '%a' "$real")" "sync should preserve symlink target mode"

retention_dir="$fixture/retention"
mkdir -p "$retention_dir"
retention_target="$retention_dir/AGENTS.md"
printf 'base\n' > "$retention_target"
for index in 1 2 3 4 5 6 7; do
  printf 'backup %s\n' "$index" > "$retention_dir/AGENTS.md.bak.0000000$index"
done
bash "$fixture/scripts/sync-agents.sh" "$retention_target"
assert_eq "5" "$(find "$retention_dir" -maxdepth 1 -name 'AGENTS.md.bak.*' | wc -l | tr -d ' ')" "sync should keep five backups"

finish
