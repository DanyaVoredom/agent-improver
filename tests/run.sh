#!/usr/bin/env bash
set -uo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
FAILED=0

for test in "$ROOT"/tests/test-*.sh; do
  [ -f "$test" ] || continue
  echo "== $(basename "$test") =="
  if ! bash "$test"; then
    FAILED=1
  fi
done

if [ "$FAILED" -eq 0 ]; then
  echo "all tests passed"
else
  echo "some tests failed" >&2
fi

exit "$FAILED"
