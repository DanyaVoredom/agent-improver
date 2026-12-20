#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
FAIL=0

fail() {
  echo "lint: $*" >&2
  FAIL=1
}

for file in contract.md capabilities.md AGENTS.generated.md AGENTS.md README.md VERSION CHANGELOG.md; do
  [ -f "$ROOT/$file" ] || fail "missing file: $file"
done

if [ -f "$ROOT/AGENTS.generated.md" ]; then
  if ! bash "$ROOT/scripts/check-agents.sh" >/dev/null 2>&1; then
    fail "AGENTS.generated.md is out of date"
  fi
fi

for file in contract.md capabilities.md AGENTS.md; do
  [ -f "$ROOT/$file" ] || continue
  if grep -nP '[\x{2013}\x{2014}\x{201C}\x{201D}\x{2026}]' "$ROOT/$file"; then
    fail "forbidden typography in $file"
  fi
done

if grep -nE '\b(Gradle|IDA|Ghidra)\b|\bdev\b|\bprod\b' "$ROOT/contract.md" "$ROOT/capabilities.md"; then
  fail "project-specific rules found in global contract"
fi

if ! grep -q '^<!-- commands:start -->$' "$ROOT/contract.md" || ! grep -q '^<!-- commands:end -->$' "$ROOT/contract.md"; then
  fail "contract.md is missing commands markers"
fi

duplicates="$(grep -h '^- ' "$ROOT/contract.md" "$ROOT/capabilities.md" | sort | uniq -d)"
if [ -n "$duplicates" ]; then
  printf '%s\n' "$duplicates" | sed 's/^/lint: duplicate rule: /' >&2
  FAIL=1
fi

if grep -RInE 'sk-[A-Za-z0-9_-]{16,}|ghp_[A-Za-z0-9]{20,}|AIza[0-9A-Za-z_-]{20,}|BEGIN [A-Z ]*PRIVATE KEY' \
  "$ROOT/contract.md" "$ROOT/capabilities.md" "$ROOT/AGENTS.md" "$ROOT/README.md" \
  "$ROOT/scripts" "$ROOT/tests" "$ROOT/docs" "$ROOT/templates" 2>/dev/null; then
  fail "secret-like values found in repository files"
fi

if [ -f "$ROOT/VERSION" ]; then
  if ! grep -Eq '^[0-9]+\.[0-9]+\.[0-9]+$' "$ROOT/VERSION"; then
    fail "VERSION must be semver"
  fi
fi

if git -C "$ROOT" rev-parse --git-dir >/dev/null 2>&1; then
  if ! git -C "$ROOT" ls-files --error-unmatch AGENTS.generated.md >/dev/null 2>&1; then
    fail "AGENTS.generated.md is not tracked"
  fi
  if git -C "$ROOT" check-ignore -q AGENTS.generated.md; then
    fail "AGENTS.generated.md is ignored by git"
  fi
fi

if [ "$FAIL" -eq 0 ]; then
  echo "contract lint: ok"
fi

exit "$FAIL"
