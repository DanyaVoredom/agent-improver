#!/usr/bin/env bash
set -euo pipefail

usage() {
	echo "usage: $0 <binary> [outdir] [name-filter] [limit]" >&2
	exit 2
}

[ "$#" -ge 1 ] || usage
BIN=$1
[ -f "$BIN" ] || {
	echo "not found: $BIN" >&2
	exit 2
}

OUTDIR=${2:-/tmp/opencode/decompiled}
FILTER=${3:-}
LIMIT=${4:-0}
HASH=$(sha256sum "$BIN" | awk '{print $1}')
PROJ=${GHIDRA_PROJECT_DIR:-/tmp/opencode/ghidra/$HASH}
SCRIPT_DIR=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)

mkdir -p "$PROJ" "$OUTDIR"
OUTFILE="$OUTDIR/decompiled.c"
LOG="$OUTDIR/ghidra.log"

/opt/ghidra_12.2_PUBLIC/support/analyzeHeadless "$PROJ" proj \
	-import "$BIN" -overwrite \
	-scriptPath "$SCRIPT_DIR" \
	-postScript Decompile.java "$OUTFILE" "$FILTER" "$LIMIT" \
	>"$LOG" 2>&1 || {
	tail -30 "$LOG" >&2
	exit 1
}

echo "target: $BIN"
echo "sha256: $HASH"
echo "project: $PROJ"
echo "output: $OUTFILE"
echo "functions: $(grep -c '^// ' "$OUTFILE" 2>/dev/null || echo 0)"
echo "log: $LOG"
