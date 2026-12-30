#!/usr/bin/env bash
set -euo pipefail

if [ "$#" -lt 1 ]; then
	echo "usage: $0 <binary> [project-dir] [project-name] [extra analyzeHeadless args]" >&2
	exit 2
fi

BIN=$1
shift
PROJ=${1:-/tmp/opencode/ghidra-proj}
[ "$#" -gt 0 ] && shift
NAME=${1:-analysis}
[ "$#" -gt 0 ] && shift

mkdir -p "$PROJ"
exec /opt/ghidra_12.2_PUBLIC/support/analyzeHeadless "$PROJ" "$NAME" -import "$BIN" "$@"
