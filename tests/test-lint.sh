#!/usr/bin/env bash
set -euo pipefail

# shellcheck disable=SC1091
source "$(dirname "${BASH_SOURCE[0]}")/lib.sh"

assert_cmd_ok "lint should pass for the real repository" bash "$ROOT/scripts/lint-contract.sh"

fixture="$(new_tmp)"
mkdir -p "$fixture/scripts"
cp "$ROOT/contract.md" "$fixture/contract.md"
cp "$ROOT/capabilities.md" "$fixture/capabilities.md"
cp "$ROOT/AGENTS.md" "$fixture/AGENTS.md"
cp "$ROOT/README.md" "$fixture/README.md"
cp "$ROOT/VERSION" "$fixture/VERSION"
cp "$ROOT/CHANGELOG.md" "$fixture/CHANGELOG.md"
cp "$ROOT/scripts/merge-agents.sh" "$fixture/scripts/"
cp "$ROOT/scripts/check-agents.sh" "$fixture/scripts/"
cp "$ROOT/scripts/lint-contract.sh" "$fixture/scripts/"
chmod +x "$fixture/scripts/"*.sh

bash "$fixture/scripts/merge-agents.sh"
printf '\n- Gradle rule must not be global\n' >> "$fixture/contract.md"
bash "$fixture/scripts/merge-agents.sh"

if lint_output="$(bash "$fixture/scripts/lint-contract.sh" 2>&1)"; then
  fail "lint should reject project-specific rules"
else
  pass
fi
case "$lint_output" in
  *"project-specific rules"*) pass ;;
  *) fail "lint should mention project-specific rules" ;;
esac

printf '\n- bad \xe2\x80\x94 dash\n' >> "$fixture/contract.md"
bash "$fixture/scripts/merge-agents.sh"
if lint_output="$(bash "$fixture/scripts/lint-contract.sh" 2>&1)"; then
  fail "lint should reject forbidden typography"
else
  pass
fi
case "$lint_output" in
  *"forbidden typography"*) pass ;;
  *) fail "lint should mention forbidden typography" ;;
esac

finish
