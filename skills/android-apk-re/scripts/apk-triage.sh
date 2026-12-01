#!/usr/bin/env bash
set -euo pipefail

if [ "$#" -lt 1 ]; then
	echo "usage: $0 <apk|aab> [outdir]" >&2
	exit 2
fi

APK=$1
[ -f "$APK" ] || {
	echo "not found: $APK" >&2
	exit 2
}

HASH=$(sha256sum "$APK" | awk '{print $1}')
OUT=${2:-"/tmp/opencode/re/$HASH"}
mkdir -p "$OUT"
REPORT="$OUT/triage.md"

AAPT2=$(command -v aapt2 || true)
if [ -z "$AAPT2" ]; then
	AAPT2=$(find /home/danypc/Android/Sdk/build-tools -maxdepth 2 -name aapt2 2>/dev/null | sort -V | tail -1)
fi
APKSIGNER=$(command -v apksigner || true)
if [ -z "$APKSIGNER" ]; then
	APKSIGNER=$(find /home/danypc/Android/Sdk/build-tools -maxdepth 2 -name apksigner 2>/dev/null | sort -V | tail -1)
fi

{
	echo "# APK triage"
	echo
	echo "- file: $APK"
	echo "- sha256: $HASH"
	echo "- size: $(stat -c %s "$APK")"
	echo
	echo "## file"
	file "$APK" || true
	echo
	echo "## badging"
	if [ -n "$AAPT2" ]; then "$AAPT2" dump badging "$APK" 2>&1 || true; else echo "aapt2 not found"; fi
	echo
	echo "## certificate"
	if [ -n "$APKSIGNER" ]; then "$APKSIGNER" verify --print-certs "$APK" 2>&1 || true; else echo "apksigner not found"; fi
	echo
	echo "## archive"
	unzip -l "$APK" 2>/dev/null | head -120 || true
} >"$REPORT"

EX="$OUT/extracted"
mkdir -p "$EX"
unzip -q "$APK" 'lib/*' -d "$EX" 2>/dev/null || true

{
	echo
	echo "## native libraries"
	find "$EX/lib" -type f -name '*.so' -print0 2>/dev/null | while IFS= read -r -d '' so; do
		echo
		echo "### $so"
		if command -v rabin2 >/dev/null; then
			rabin2 -I "$so" 2>&1 | head -25 || true
			rabin2 -zz "$so" 2>&1 | head -20 || true
		else
			echo "rabin2 not found"
		fi
	done
} >>"$REPORT"

echo "report: $REPORT"
